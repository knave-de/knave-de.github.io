#!/usr/bin/env bash
# Knave Desktop Environment installer.
#
#   curl -fsSL https://knave-de.github.io/install.sh | bash
#   curl -fsSL https://knave-de.github.io/install.sh | bash -s -- --help
#
# Installs one published Knave release set: the exact component versions named
# in https://knave-de.github.io/releases/<version>.toml. Every tarball is
# downloaded and verified, and all components must have been built against the
# same knave core tag, before anything is installed.

# Everything runs from main() so a truncated download never executes partially.
set -euo pipefail

SITE_URL=${KNAVE_SITE_URL:-https://knave-de.github.io}
# {repo} {tag} {asset} are substituted per download. Kept out of ${..:-..},
# whose first '}' would end the expansion.
DEFAULT_DOWNLOAD_URL='https://github.com/knave-de/{repo}/releases/download/{tag}/{asset}'
DOWNLOAD_URL=${KNAVE_DOWNLOAD_URL:-$DEFAULT_DOWNLOAD_URL}
OS_RELEASE=${KNAVE_OS_RELEASE:-/etc/os-release}
ARCH_TRIPLE=linux-x86_64
# Components that other components need running first; the rest keep manifest order.
INSTALL_FIRST=(knave xdg-desktop-portal-knave)

usage() {
    cat <<'USAGE'
Usage: install.sh [options]

Options:
  --release VERSION   Install this Knave release instead of the current stable one.
  --user              Install into ~/.local (default).
  --system            Install into /usr/local (uses sudo when needed).
  --no-session        Do not register the Knave login session
                      (user installs only; registering needs sudo for one file).
  --uninstall         Remove the Knave release installed by this script.
  --dry-run           Download and verify everything, then stop before installing.
  -h, --help          Show this help.
USAGE
}

say() { printf '==> %s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }
die() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

need() {
    local tool
    for tool in "$@"; do
        command -v "$tool" >/dev/null 2>&1 || die "'$tool' is required but was not found."
    done
}

# Reads `key = "value"` from one [section] of a minimal TOML file.
# The release manifests deliberately use only this subset.
toml_section() {
    local file=$1 section=$2
    awk -v want="[$section]" '
        /^[[:space:]]*(#|$)/ { next }
        /^[[:space:]]*\[/ { gsub(/[[:space:]]/, ""); in_section = ($0 == want); next }
        in_section {
            line = $0
            sub(/[[:space:]]*#.*$/, "", line)
            if (match(line, /^[[:space:]]*[A-Za-z0-9_.-]+[[:space:]]*=[[:space:]]*"[^"]*"[[:space:]]*$/) == 0) {
                printf "malformed manifest line: %s\n", $0 > "/dev/stderr"; exit 3
            }
            key = line; sub(/[[:space:]]*=.*/, "", key); gsub(/^[[:space:]]+/, "", key)
            value = line; sub(/^[^"]*"/, "", value); sub(/"[[:space:]]*$/, "", value)
            print key "\t" value
        }
    ' "$file"
}

buildinfo_get() {
    local file=$1 key=$2
    sed -n "s/^${key}=//p" "$file" | head -n 1
}

os_release_get() {
    sed -n "s/^$1=//p" "$OS_RELEASE" | head -n 1 | tr -d "\"'"
}

detect_distro() {
    [[ -r $OS_RELEASE ]] || die "cannot read $OS_RELEASE to detect the Linux distribution."
    local id like candidate
    # Parsed, not sourced: os-release is data.
    id=$(os_release_get ID)
    like=$(os_release_get ID_LIKE)
    for candidate in $id $like; do
        case $candidate in
            arch | fedora | debian)
                printf '%s' "$candidate"
                return
                ;;
        esac
    done
    die "unsupported distribution '${id:-unknown}'. Knave publishes builds for Arch, Fedora and Debian (and their derivatives)."
}

fetch() {
    local url=$1 dest=$2
    curl --proto '=https,file' --tlsv1.2 -fsSL --retry 3 -o "$dest" "$url" ||
        die "download failed: $url"
}

download_url() {
    local repo=$1 tag=$2 asset=$3 url=$DOWNLOAD_URL
    url=${url//\{repo\}/$repo}
    url=${url//\{tag\}/$tag}
    url=${url//\{asset\}/$asset}
    printf '%s' "$url"
}

state_dir_for() {
    if [[ $1 == system ]]; then
        printf '%s' "${PREFIX:-/usr/local}/share/knave/install"
    else
        printf '%s' "${XDG_DATA_HOME:-$HOME/.local/share}/knave/install"
    fi
}

# Runs a command as root only when the target directory is not writable.
as_owner_of() {
    local dir=$1
    shift
    local probe=$dir
    while [[ ! -e $probe ]]; do probe=$(dirname -- "$probe"); done
    if [[ -w $probe ]]; then
        "$@"
    else
        need sudo
        sudo "$@"
    fi
}

component_flags() {
    local name=$1 mode=$2 session=$3
    printf -- '--%s' "$mode"
    if [[ $name == knave && $mode == user && $session == yes ]]; then
        printf ' --register-session'
    fi
}

install_release() {
    local release=$1 mode=$2 session=$3 dry_run=$4

    need curl tar sha256sum awk sed
    [[ $(uname -s) == Linux ]] || die "Knave only runs on Linux."
    [[ $(uname -m) == x86_64 ]] || die "Knave release builds are x86_64 only (this machine is $(uname -m))."
    if [[ $mode == user && $(id -u) -eq 0 ]]; then
        die "refusing a per-user install as root; run as your user, or pass --system."
    fi

    local distro work
    distro=$(detect_distro)
    work=$(mktemp -d "${TMPDIR:-/tmp}/knave-install.XXXXXX")
    # shellcheck disable=SC2064 # expand now: $work is local
    trap "rm -rf -- '$work'" EXIT

    if [[ -z $release ]]; then
        fetch "$SITE_URL/releases/stable" "$work/stable"
        release=$(tr -d '[:space:]' <"$work/stable")
    fi
    [[ $release =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "invalid release version '$release'."

    say "Knave $release for $distro ($mode install)"
    fetch "$SITE_URL/releases/$release.toml" "$work/manifest.toml"

    local -A versions=()
    local -a order=()
    local name version
    while IFS=$'\t' read -r name version; do
        [[ $name =~ ^[a-z0-9-]+$ ]] || die "invalid component name '$name' in manifest."
        [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "invalid version '$version' for $name in manifest."
        versions[$name]=$version
        order+=("$name")
    done < <(toml_section "$work/manifest.toml" components)
    [[ -n ${versions[knave]:-} ]] || die "manifest for $release does not name a knave version."
    local manifest_release
    manifest_release=$(toml_section "$work/manifest.toml" release | awk -F'\t' '$1 == "version" { print $2 }')
    [[ $manifest_release == "$release" ]] || die "manifest version '$manifest_release' does not match requested release $release."

    local -a install_order=()
    for name in "${INSTALL_FIRST[@]}"; do
        [[ -n ${versions[$name]:-} ]] && install_order+=("$name")
    done
    for name in "${order[@]}"; do
        [[ " ${INSTALL_FIRST[*]} " == *" $name "* ]] || install_order+=("$name")
    done

    local core_tag="v${versions[knave]}"
    local -A bundle=()
    local tag sums asset expected dir info core
    for name in "${install_order[@]}"; do
        version=${versions[$name]}
        tag="v$version"
        sums="$work/$name.sums"
        fetch "$(download_url "$name" "$tag" SHA256SUMS.txt)" "$sums"
        asset=""
        for candidate in "$name-$tag-$ARCH_TRIPLE-$distro.tar.gz" "$name-$tag-$ARCH_TRIPLE.tar.gz"; do
            if awk -v a="$candidate" '$2 == a || $2 == "*" a { found = 1 } END { exit !found }' "$sums"; then
                asset=$candidate
                break
            fi
        done
        [[ -n $asset ]] || die "$name $tag has no $distro or generic $ARCH_TRIPLE build."
        expected=$(awk -v a="$asset" '$2 == a || $2 == "*" a { print $1; exit }' "$sums")

        say "Downloading $asset"
        fetch "$(download_url "$name" "$tag" "$asset")" "$work/$asset"
        printf '%s  %s\n' "$expected" "$work/$asset" | sha256sum --quiet -c - ||
            die "checksum mismatch for $asset."

        mkdir "$work/$name"
        tar -xzf "$work/$asset" -C "$work/$name" --no-same-owner
        dir=$(find "$work/$name" -mindepth 1 -maxdepth 1 -type d | head -n 1)
        [[ -n $dir && -x $dir/install.sh ]] || die "$asset does not contain an install.sh."
        info="$dir/BUILDINFO"
        [[ -f $info ]] || die "$asset has no BUILDINFO; it predates the release contract and cannot be verified."

        [[ $(buildinfo_get "$info" name) == "$name" ]] || die "$asset BUILDINFO names '$(buildinfo_get "$info" name)', expected $name."
        [[ $(buildinfo_get "$info" version) == "$version" ]] || die "$asset BUILDINFO version does not match the manifest ($version)."
        core=$(buildinfo_get "$info" knave_core)
        if [[ $core != none && $core != "$core_tag" ]]; then
            die "$name $version was built against knave '$core', but release $release ships knave $core_tag. Refusing an incompatible set."
        fi
        bundle[$name]=$dir
    done

    say "All ${#install_order[@]} components verified against knave $core_tag."
    if [[ $dry_run == yes ]]; then
        say "Dry run: nothing installed."
        return
    fi

    local state
    state=$(state_dir_for "$mode")
    if [[ -f $state/installed ]]; then
        local previous
        previous=$(sed -n 's/^release=//p' "$state/installed")
        say "Replacing installed Knave ${previous:-release}."
    fi

    local -a flags
    for name in "${install_order[@]}"; do
        say "Installing $name ${versions[$name]}"
        read -r -a flags <<<"$(component_flags "$name" "$mode" "$session")"
        (cd "${bundle[$name]}" && ./install.sh "${flags[@]}") || die "installing $name failed."
    done

    # Keep each component's installer and BUILDINFO so --uninstall works offline.
    local record="$work/installed"
    {
        printf 'release=%s\nmode=%s\ndistro=%s\nsession=%s\n' "$release" "$mode" "$distro" "$session"
        printf 'components=%s\n' "${install_order[*]}"
    } >"$record"
    as_owner_of "$state" rm -rf -- "$state"
    as_owner_of "$state" mkdir -p -- "$state"
    for name in "${install_order[@]}"; do
        as_owner_of "$state" install -Dm755 "${bundle[$name]}/install.sh" "$state/$name/install.sh"
        as_owner_of "$state" install -Dm644 "${bundle[$name]}/BUILDINFO" "$state/$name/BUILDINFO"
    done
    as_owner_of "$state" install -Dm644 "$record" "$state/installed"

    say "Knave $release installed."
    if [[ $mode == user && $session == no ]]; then
        say "The login session was not registered; rerun without --no-session to add it."
    fi
    say "Log out and choose \"Knave\" in your display manager to start it."
}

uninstall_release() {
    local mode=$1 session=$2
    local state
    state=$(state_dir_for "$mode")
    [[ -f $state/installed ]] || die "no Knave release installed by this script was found in $state."

    local recorded_session components
    recorded_session=$(sed -n 's/^session=//p' "$state/installed")
    components=$(sed -n 's/^components=//p' "$state/installed")
    local -a names flags
    read -r -a names <<<"$components"

    local i name
    for ((i = ${#names[@]} - 1; i >= 0; i--)); do
        name=${names[i]}
        [[ -x $state/$name/install.sh ]] || die "missing saved installer for $name in $state."
        say "Removing $name"
        read -r -a flags <<<"$(component_flags "$name" "$mode" "${recorded_session:-$session}")"
        (cd "$state/$name" && ./install.sh "${flags[@]}" --uninstall) || die "removing $name failed."
    done
    as_owner_of "$state" rm -rf -- "$state"
    say "Knave removed."
}

main() {
    local release="" mode=user session=yes action=install dry_run=no
    while (($# > 0)); do
        case $1 in
            --release)
                (($# >= 2)) || die "--release needs a version."
                release=$2
                shift
                ;;
            --release=*) release=${1#--release=} ;;
            --user) mode=user ;;
            --system) mode=system ;;
            --no-session) session=no ;;
            --uninstall) action=uninstall ;;
            --dry-run) dry_run=yes ;;
            -h | --help)
                usage
                return 0
                ;;
            *)
                usage >&2
                exit 2
                ;;
        esac
        shift
    done

    if [[ $action == uninstall ]]; then
        uninstall_release "$mode" "$session"
    else
        install_release "$release" "$mode" "$session" "$dry_run"
    fi
}

main "$@"
