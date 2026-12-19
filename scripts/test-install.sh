#!/usr/bin/env bash
# Offline tests for public/install.sh using fake release tarballs over file://.
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
installer="$root/public/install.sh"
work=$(mktemp -d "${TMPDIR:-/tmp}/knave-install-test.XXXXXX")
trap 'rm -rf -- "$work"' EXIT

pass=0
ok() {
    pass=$((pass + 1))
    printf 'ok %d - %s\n' "$pass" "$*"
}
fail() {
    printf 'not ok - %s\n' "$*" >&2
    exit 1
}

# make_component NAME VERSION KNAVE_CORE [DISTRO]
# Builds a release dir with a tarball whose install.sh records its flags.
make_component() {
    local name=$1 version=$2 core=$3 distro=${4:-}
    local tag="v$version" suffix="" dir
    [[ -n $distro ]] && suffix="-$distro"
    local base="$name-$tag-linux-x86_64$suffix"
    dir="$work/stage/$base"
    rm -rf "$dir"
    mkdir -p "$dir" "$work/dl/$name/$tag"
    cat >"$dir/install.sh" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
name=$(sed -n 's/^name=//p' "$here/BUILDINFO")
data=${XDG_DATA_HOME:?}
printf '%s %s\n' "$name" "$*" >>"$data/calls.log"
case " $* " in
    *" --uninstall "*) rm -f "$data/fake/$name" ;;
    *) mkdir -p "$data/fake" && printf '%s\n' "$*" >"$data/fake/$name" ;;
esac
SH
    chmod 755 "$dir/install.sh"
    printf 'name=%s\nversion=%s\ntag=%s\ncommit=%040d\nknave_core=%s\nknave_ui=0.0.3\ntarget=x86_64-unknown-linux-gnu\ndistro=%s\ndistro_version=any\n' \
        "$name" "$version" "$tag" 0 "$core" "${distro:-any}" >"$dir/BUILDINFO"
    tar -C "$work/stage" -czf "$work/dl/$name/$tag/$base.tar.gz" "$base"
    (cd "$work/dl/$name/$tag" && sha256sum ./*.tar.gz | sed 's#  \./#  #' >SHA256SUMS.txt)
}

write_site() {
    mkdir -p "$work/site/releases"
    printf '%s\n' "$1" >"$work/site/releases/stable"
    cat >"$work/site/releases/$1.toml"
}

reset_home() {
    rm -rf "${work:?}/home"
    mkdir -p "$work/home/data"
}

run() {
    HOME="$work/home" XDG_DATA_HOME="$work/home/data" \
        KNAVE_SITE_URL="file://$work/site" \
        KNAVE_DOWNLOAD_URL="file://$work/dl/{repo}/{tag}/{asset}" \
        KNAVE_OS_RELEASE="$work/os-release" \
        bash "$installer" "$@"
}

printf 'ID=arch\n' >"$work/os-release"

# A consistent set: knave has per-distro builds, the rest are generic.
make_component knave 0.0.1 v0.0.1 arch
make_component knave 0.0.1 v0.0.1 fedora
make_component xdg-desktop-portal-knave 0.0.1 v0.0.1
make_component knave-settings 0.0.2 v0.0.1
make_component knave-files 0.0.1 none
write_site 0.0.1 <<'TOML'
# Knave release set
[release]
version = "0.0.1"

[components]
knave-settings = "0.0.2"
knave-files = "0.0.1"
xdg-desktop-portal-knave = "0.0.1"
knave = "0.0.1"

[built-with]
knave-ui = "0.0.3"
TOML

bash -n "$installer" && ok "installer parses"
grep -q -- '--release VERSION' <<<"$(run --help)" && ok "--help prints usage"

reset_home
run --dry-run >"$work/out" 2>&1 || fail "dry run: $(cat "$work/out")"
grep -q 'All 4 components verified against knave v0.0.1' "$work/out" && ok "dry run verifies the set"
[[ ! -e $work/home/data/calls.log ]] && ok "dry run installs nothing"

reset_home
run >"$work/out" 2>&1 || fail "install: $(cat "$work/out")"
order=$(awk '{print $1}' "$work/home/data/calls.log" | paste -sd' ')
[[ $order == "knave xdg-desktop-portal-knave knave-settings knave-files" ]] && ok "installs core, portal, then apps ($order)"
grep -qx 'knave --user --register-session' "$work/home/data/calls.log" && ok "knave registers the session in user mode"
grep -qx 'knave-files --user' "$work/home/data/calls.log" && ok "apps get --user only"
state="$work/home/data/knave/install"
grep -qx 'release=0.0.1' "$state/installed" && [[ -x $state/knave/install.sh && -f $state/knave/BUILDINFO ]] &&
    ok "records the release and keeps installers"
grep -qx 'distro=arch' "$state/knave/BUILDINFO" && ok "picks the arch build of knave"

# Uninstall works offline from the saved installers, in reverse order.
: >"$work/home/data/calls.log"
mv "$work/dl" "$work/dl.offline"
run --uninstall >"$work/out" 2>&1 || fail "uninstall: $(cat "$work/out")"
mv "$work/dl.offline" "$work/dl"
order=$(awk '{print $1}' "$work/home/data/calls.log" | paste -sd' ')
[[ $order == "knave-files knave-settings xdg-desktop-portal-knave knave" ]] && ok "uninstalls offline in reverse order"
grep -qx 'knave --user --register-session --uninstall' "$work/home/data/calls.log" && ok "uninstall passes the recorded flags"
[[ -z $(ls -A "$work/home/data/fake") && ! -e $state ]] && ok "uninstall removes components and state"

reset_home
run --no-session >/dev/null 2>&1
grep -qx 'knave --user' "$work/home/data/calls.log" && ok "--no-session skips session registration"

# Derivatives resolve through ID_LIKE.
printf 'ID=nobara\nID_LIKE="fedora"\n' >"$work/os-release"
reset_home
run --dry-run >/dev/null 2>&1 && ok "fedora derivative accepted"
printf 'ID=gentoo\n' >"$work/os-release"
run --dry-run >"$work/out" 2>&1 && fail "gentoo should be rejected"
grep -q 'unsupported distribution' "$work/out" && ok "unsupported distro rejected"

# No build for this distro and no generic fallback.
printf 'ID=debian\n' >"$work/os-release"
run --dry-run >"$work/out" 2>&1 && fail "missing debian build should fail"
grep -q 'knave v0.0.1 has no debian or generic' "$work/out" && ok "missing distro build rejected"
printf 'ID=arch\n' >"$work/os-release"

# The compatibility rule: a component built against another knave tag.
make_component xdg-desktop-portal-knave 0.0.1 v0.0.0
reset_home
run >"$work/out" 2>&1 && fail "mixed knave_core should fail"
grep -q "built against knave 'v0.0.0'" "$work/out" && [[ ! -e $work/home/data/calls.log ]] &&
    ok "incompatible set rejected before installing anything"
make_component xdg-desktop-portal-knave 0.0.1 v0.0.1

# Tampered tarball.
cp "$work/dl/knave-files/v0.0.1/SHA256SUMS.txt" "$work/sums.bak"
sed -i 's/^./0/' "$work/dl/knave-files/v0.0.1/SHA256SUMS.txt"
run --dry-run >"$work/out" 2>&1 && fail "checksum mismatch should fail"
grep -q 'checksum mismatch' "$work/out" && ok "checksum mismatch rejected"
cp "$work/sums.bak" "$work/dl/knave-files/v0.0.1/SHA256SUMS.txt"

# Manifest version drift.
make_component knave-settings 0.0.3 v0.0.1
cp "$work/dl/knave-settings/v0.0.3/"* "$work/dl/knave-settings/v0.0.2/" 2>/dev/null || true
mv "$work/dl/knave-settings/v0.0.2/knave-settings-v0.0.3-linux-x86_64.tar.gz" \
    "$work/dl/knave-settings/v0.0.2/knave-settings-v0.0.2-linux-x86_64.tar.gz"
(cd "$work/dl/knave-settings/v0.0.2" && sha256sum knave-settings-v0.0.2-linux-x86_64.tar.gz >SHA256SUMS.txt)
run --dry-run >"$work/out" 2>&1 && fail "BUILDINFO version drift should fail"
grep -q 'BUILDINFO version does not match' "$work/out" && ok "BUILDINFO version must match the manifest"
make_component knave-settings 0.0.2 v0.0.1

# Missing BUILDINFO (releases from before the contract).
stage="$work/stage/knave-files-v0.0.1-linux-x86_64"
rm "$stage/BUILDINFO"
tar -C "$work/stage" -czf "$work/dl/knave-files/v0.0.1/knave-files-v0.0.1-linux-x86_64.tar.gz" knave-files-v0.0.1-linux-x86_64
(cd "$work/dl/knave-files/v0.0.1" && sha256sum ./*.tar.gz | sed 's#  \./#  #' >SHA256SUMS.txt)
run --dry-run >"$work/out" 2>&1 && fail "missing BUILDINFO should fail"
grep -q 'has no BUILDINFO' "$work/out" && ok "tarball without BUILDINFO rejected"
make_component knave-files 0.0.1 none

# Malformed manifests and bad arguments.
printf '[components]\nknave = 0.0.1\n' >"$work/site/releases/0.0.9.toml"
run --release 0.0.9 --dry-run >"$work/out" 2>&1 && fail "malformed manifest should fail"
grep -q 'malformed manifest line' "$work/out" && ok "malformed manifest rejected"
run --release ../x --dry-run >"$work/out" 2>&1 && fail "bad version should fail"
grep -q "invalid release version" "$work/out" && ok "release version validated"
set +e
run --bogus >/dev/null 2>&1
status=$?
set -e
[[ $status -eq 2 ]] && ok "unknown flag exits 2"

reset_home
run --uninstall >"$work/out" 2>&1 && fail "uninstall without install should fail"
grep -q 'no Knave release installed' "$work/out" && ok "uninstall without an install is an error"

printf 'All %d installer tests passed.\n' "$pass"
