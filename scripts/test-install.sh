#!/usr/bin/env bash
# Offline tests for public/install.sh using fake release tarballs over file://.
set -euo pipefail
# Byte-order sorting keeps the expected package lists locale independent.
export LC_ALL=C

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

# make_nightly RELEASE_TAG NAME VERSION KNAVE_CORE [DISTRO]
# Moves a fake build into knave/<RELEASE_TAG> with one SHA256SUMS.
make_nightly() {
    local release_tag=$1
    shift
    local name=$1 version=$2 distro=${4:-}
    make_component "$@"
    local tag="v$version" suffix=""
    [[ -n $distro ]] && suffix="-$distro"
    mkdir -p "$work/dl/knave/$release_tag"
    if [[ "$name/$tag" != "knave/$release_tag" ]]; then
        mv "$work/dl/$name/$tag/$name-$tag-linux-x86_64$suffix.tar.gz" "$work/dl/knave/$release_tag/"
    fi
    (cd "$work/dl/knave/$release_tag" && sha256sum ./*.tar.gz | sed 's#  \./#  #' >SHA256SUMS.txt)
}

write_site() {
    mkdir -p "$work/site/releases"
    printf '%s\n' "$1" >"$work/site/releases/stable"
    cat >"$work/site/releases/$1.toml"
}

# System installs use $PREFIX (never the real /usr/local); user installs use $HOME.
reset_home() {
    rm -rf "${work:?}/home" "${work:?}/prefix"
    mkdir -p "$work/home/data" "$work/prefix"
}

# The installer runs with PATH limited to $work/bin: symlinks to the plain tools
# it needs plus fake package managers, sudo and systemctl. No test can reach a
# real pacman, dnf, apt-get, sudo or systemctl. The stubs read and write
# $work/state: package lists (pkgs-installed, pkgs-missing; `*` = all), unit
# lists (units-enabled, units-active; user units are prefixed `user:`), and
# calls.log, which records every package-manager, sudo and systemctl call.
TEST_TTY=$work/no-tty # a path that cannot be read: no terminal
TEST_SYSTEMD_DIR=$work/systemd
real_bash=$(command -v bash)

run() {
    HOME="$work/home" XDG_DATA_HOME="$work/home/data" \
        KNAVE_SITE_URL="file://$work/site" \
        KNAVE_DOWNLOAD_URL="file://$work/dl/{repo}/{tag}/{asset}" \
        KNAVE_OS_RELEASE="$work/os-release" \
        KNAVE_SYSTEMD_DIR="$TEST_SYSTEMD_DIR" KNAVE_TTY="$TEST_TTY" KNAVE_DRM_DIR="$work/drm" \
        KNAVE_TEST_STATE="$work/state" PATH="$work/bin" PREFIX="$work/prefix" \
        "$real_bash" "$installer" "$@"
}

install_stubs() {
    mkdir -p "$work/bin" "$work/systemd"
    local tool
    for tool in awk sed grep head tail tr find tar sha256sum mktemp rm mkdir dirname basename install \
        id uname curl cat cp mv ls env sort cut wc chmod sleep gzip bash; do
        ln -sf "$(command -v "$tool")" "$work/bin/$tool"
    done
    cat >"$work/bin/lib.sh" <<'SH'
state=${KNAVE_TEST_STATE:?}
log() { printf '%s\n' "$*" >>"$state/calls.log"; }
listed() { [[ -f $1 ]] && grep -qxF -- "$2" "$1"; }
pkg_installed() {
    listed "$state/pkgs-missing" "$1" && return 1
    listed "$state/pkgs-installed" '*' || listed "$state/pkgs-installed" "$1"
}
pkgs_installed_now() {
    local p
    for p in "$@"; do
        printf '%s\n' "$p" >>"$state/pkgs-installed"
        sed -i "/^$p\$/d" "$state/pkgs-missing"
    done
}
SH
    # Package managers: pacman -Q / rpm -q / dpkg-query -W answer from the state
    # lists; the install commands record themselves and mark the packages present.
    cat >"$work/bin/pacman" <<'SH'
#!/usr/bin/env bash
. "$(dirname -- "$0")/lib.sh"
log "pacman $*"
case $1 in
    -Q) pkg_installed "$2" ;;
    -S) shift; while [[ $1 == -* ]]; do shift; done; pkgs_installed_now "$@" ;;
esac
SH
    cat >"$work/bin/rpm" <<'SH'
#!/usr/bin/env bash
. "$(dirname -- "$0")/lib.sh"
log "rpm $*"
pkg_installed "$2"
SH
    cat >"$work/bin/dpkg-query" <<'SH'
#!/usr/bin/env bash
. "$(dirname -- "$0")/lib.sh"
log "dpkg-query $*"
pkg_installed "${@: -1}" && printf 'install ok installed'
SH
    cat >"$work/bin/dnf" <<'SH'
#!/usr/bin/env bash
. "$(dirname -- "$0")/lib.sh"
log "dnf $*"
shift; while [[ $1 == -* ]]; do shift; done; pkgs_installed_now "$@"
SH
    cat >"$work/bin/apt-get" <<'SH'
#!/usr/bin/env bash
. "$(dirname -- "$0")/lib.sh"
log "apt-get $*"
[[ $1 == install ]] || exit 0
shift; while [[ $1 == -* ]]; do shift; done; pkgs_installed_now "$@"
SH
    cat >"$work/bin/sudo" <<'SH'
#!/usr/bin/env bash
. "$(dirname -- "$0")/lib.sh"
log "sudo $*"
exec "$@"
SH
    cat >"$work/bin/systemctl" <<'SH'
#!/usr/bin/env bash
. "$(dirname -- "$0")/lib.sh"
all="$*"
scope=system
if [[ ${1:-} == --user ]]; then scope=user; shift; fi
cmd=${1:-}; shift || true
unit=""
for arg in "$@"; do [[ $arg == -* ]] || unit=$arg; done
key=$unit
[[ $scope == user ]] && key="user:$unit"
case $cmd in
    show-environment) [[ ! -e $state/no-user-manager ]] ;;
    is-enabled) listed "$state/units-enabled" "$key" ;;
    is-active) listed "$state/units-active" "$key" ;;
    enable)
        log "systemctl $all"
        printf '%s\n' "$key" >>"$state/units-enabled"
        printf '%s\n' "$key" >>"$state/units-active"
        ;;
esac
SH
    chmod 755 "$work/bin/"{pacman,rpm,dpkg-query,dnf,apt-get,sudo,systemctl}
}

# Everything installed, enabled and running, except tuned-ppd (an alternative).
reset_state() {
    rm -rf "${work:?}/state"
    mkdir -p "$work/state"
    printf '*\n' >"$work/state/pkgs-installed"
    printf 'tuned-ppd\n' >"$work/state/pkgs-missing"
    printf '%s\n' bluetooth.service NetworkManager.service power-profiles-daemon.service \
        user:pipewire.socket user:pipewire-pulse.socket user:wireplumber.service |
        tee "$work/state/units-enabled" >"$work/state/units-active"
}
install_stubs
reset_state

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
grep -q -- 'Install into /usr/local and register the Knave login session' <<<"$(run --help)" &&
    grep -q -- '(default;' <<<"$(run --help)" && ok "--help marks --system as the default"
help_text=$(run --help)
for flag in --yes --no-deps --no-recommended --no-services; do
    grep -q -- "$flag" <<<"$help_text" || fail "--help does not mention $flag"
done
ok "--help documents the package and service flags"

reset_home
run --dry-run >"$work/out" 2>&1 || fail "dry run: $(cat "$work/out")"
grep -q 'All 4 components verified against knave v0.0.1' "$work/out" && ok "dry run verifies the set"
[[ ! -e $work/home/data/calls.log ]] && ok "dry run installs nothing"

reset_home
run >"$work/out" 2>&1 || fail "install: $(cat "$work/out")"
order=$(awk '{print $1}' "$work/home/data/calls.log" | paste -sd' ')
[[ $order == "knave xdg-desktop-portal-knave knave-settings knave-files" ]] && ok "installs core, portal, then apps ($order)"
grep -qx 'knave --system' "$work/home/data/calls.log" && ok "the default is a system install; knave's installer registers the session itself"
grep -qx 'knave-files --system' "$work/home/data/calls.log" && ok "apps get --system"
! grep -q -- '--user\|--register-session' "$work/home/data/calls.log" && ok "a system install passes no user-mode flags"
state="$work/prefix/share/knave/install"
grep -qx 'release=0.0.1' "$state/installed" && grep -qx 'channel=stable' "$state/installed" && [[ -x $state/knave/install.sh && -f $state/knave/BUILDINFO ]] &&
    ok "records the release and keeps installers"
grep -qx 'distro=arch' "$state/knave/BUILDINFO" && ok "picks the arch build of knave"
! grep -q 'overrides the installed portal config' "$work/out" && ok "no portal-config warning without stale configs"
mkdir -p "$work/home/data/xdg-desktop-portal"
printf '[preferred]\ndefault=gtk\n' >"$work/home/data/xdg-desktop-portal/villain-portals.conf"
run --no-deps >"$work/out" 2>&1 || fail "reinstall: $(cat "$work/out")"
grep -q "home/data/xdg-desktop-portal/villain-portals.conf overrides the installed portal config" "$work/out" &&
    ok "warns when a user portal config shadows the system one"
rm -rf "$work/home/data/xdg-desktop-portal"

# Uninstall works offline from the saved installers, in reverse order.
: >"$work/home/data/calls.log"
mv "$work/dl" "$work/dl.offline"
run --uninstall >"$work/out" 2>&1 || fail "uninstall: $(cat "$work/out")"
mv "$work/dl.offline" "$work/dl"
order=$(awk '{print $1}' "$work/home/data/calls.log" | paste -sd' ')
[[ $order == "knave-files knave-settings xdg-desktop-portal-knave knave" ]] && ok "uninstalls offline in reverse order"
grep -qx 'knave --system --uninstall' "$work/home/data/calls.log" && ok "uninstall passes the recorded flags"
[[ -z $(ls -A "$work/home/data/fake") && ! -e $state ]] && ok "uninstall removes components and state"

# Configuration migration is Knave's own command; the installer only runs it.
fake_knave() {
    mkdir -p "$1"
    cat >"$1/knave" <<SH
#!/usr/bin/env bash
if [[ \$1 == --help ]]; then printf 'knave config $2\n'; exit; fi
printf '%s\n' "\$*" >>"$work/home/data/knave-calls.log"
exit $3
SH
    chmod 755 "$1/knave"
}
reset_home
fake_knave "$work/prefix/bin" 'path|init|check|migrate|print' 0
run >"$work/out" 2>&1 || fail "install with migration: $(cat "$work/out")"
[[ $(cat "$work/home/data/knave-calls.log") == "config migrate" ]] && ok "runs the installed knave's configuration migration"
reset_home
fake_knave "$work/home/.local/bin" 'path|init|check|migrate|print' 0
run --user >"$work/out" 2>&1 || fail "user install with migration: $(cat "$work/out")"
[[ $(cat "$work/home/data/knave-calls.log") == "config migrate" ]] && ok "--user migrates with the user's knave"
reset_home
fake_knave "$work/prefix/bin" 'path|init|check|migrate|print' 1
run >"$work/out" 2>&1 || fail "a failed migration must not fail the install: $(cat "$work/out")"
grep -q 'some configuration files were not updated' "$work/out" && ok "a failed migration only warns"
reset_home
fake_knave "$work/prefix/bin" 'path|init|check|print' 1
run >"$work/out" 2>&1 || fail "install of a release without migrations: $(cat "$work/out")"
[[ ! -e $work/home/data/knave-calls.log ]] && ! grep -q 'were not updated' "$work/out" && ok "a release without migrations is left alone"

# --user: no root, per-user prefix, and knave registers the session unless told not to.
reset_home
run --user >/dev/null 2>&1 || fail "--user install"
grep -qx 'knave --user --register-session' "$work/home/data/calls.log" && grep -qx 'knave-files --user' "$work/home/data/calls.log" &&
    [[ -f $work/home/data/knave/install/installed && ! -e $work/prefix/share/knave ]] &&
    ok "--user installs per user and registers the session"
grep -qx 'mode=user' "$work/home/data/knave/install/installed" && ok "the user install records its mode"
run --uninstall >"$work/out" 2>&1 && fail "uninstalling the default system install must not find a user install"
grep -q 'a user install exists; rerun with --user' "$work/out" && ok "uninstall hints at --user when only a user install exists"
: >"$work/home/data/calls.log"
run --uninstall --user >/dev/null 2>&1 || fail "--uninstall --user"
grep -qx 'knave --user --register-session --uninstall' "$work/home/data/calls.log" && [[ ! -e $work/home/data/knave/install ]] &&
    ok "--uninstall --user removes a user install with its recorded flags"
reset_home
run --user --no-session >/dev/null 2>&1
grep -qx 'knave --user' "$work/home/data/calls.log" && ok "--user --no-session skips session registration"
reset_home
run --no-session >"$work/out" 2>&1 || fail "--no-session on a system install"
grep -qx 'knave --system' "$work/home/data/calls.log" && grep -q -- '--no-session only applies to --user' "$work/out" &&
    ok "--no-session is ignored with a warning on system installs"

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

# --- System packages, services and the systemd preflight ----------------------
calls() { cat "$work/state/calls.log" 2>/dev/null || true; }
has_call() { grep -qE -- "$1" "$work/state/calls.log" 2>/dev/null; }
# plan_group FILE required|recommended: package names in that group of the plan.
plan_group() {
    awk -v g="  $2:" '
        $0 == g { on = 1; next }
        /^  [a-z]+:$/ || /^==>/ { on = 0 }
        on && /^    / { print $1 }
    ' "$1" | sort | paste -sd' '
}
set_missing() { # NAME... : report these packages as not installed
    printf '%s\n' "$@" >>"$work/state/pkgs-missing"
}
installed_by_pm() { # prints the sorted package arguments of the install command
    calls | awk -v re="$1" '$0 ~ re { for (i = 1; i <= NF; i++) if ($i !~ /^-/ && i > n) print $i }' n="$2" | sort | paste -sd' '
}

# Components of the fake releases used below.
make_component knave-welcome 0.0.1 v0.0.1
make_component knave-notepad 0.0.1 v0.0.1
make_component knave-mystery 0.0.1 v0.0.1
cat >"$work/site/releases/0.0.2.toml" <<'TOML'
[release]
version = "0.0.2"

[components]
knave = "0.0.1"
xdg-desktop-portal-knave = "0.0.1"
knave-settings = "0.0.2"
knave-files = "0.0.1"
knave-welcome = "0.0.1"
knave-notepad = "0.0.1"
TOML
cat >"$work/site/releases/0.0.3.toml" <<'TOML'
[release]
version = "0.0.3"

[components]
knave = "0.0.1"
knave-mystery = "0.0.1"
TOML

# systemd preflight: refused before anything is downloaded.
reset_home
TEST_SYSTEMD_DIR=$work/not-systemd
run --dry-run >"$work/out" 2>&1 && fail "non-systemd host should be refused"
if grep -q 'currently requires systemd' "$work/out" && ! grep -q 'Knave 0.0.1 for' "$work/out"; then
    ok "non-systemd host refused before downloading anything"
else
    fail "non-systemd host refused before downloading anything"
fi
TEST_SYSTEMD_DIR=$work/systemd

# The package table: every component of a full release resolves on every distro.
make_component knave 0.0.1 v0.0.1 debian
for distro in arch fedora debian; do
    printf 'ID=%s\n' "$distro" >"$work/os-release"
    reset_state
    printf '*\n' >"$work/state/pkgs-missing"
    : >"$work/state/pkgs-installed"
    : >"$work/state/units-enabled"
    : >"$work/state/units-active"
    run --release 0.0.2 --dry-run >"$work/plan-$distro" 2>&1 || fail "$distro plan: $(cat "$work/plan-$distro")"
    ! grep -q 'no system package data' "$work/plan-$distro" || fail "$distro: a component has no package data"
    [[ -n $(plan_group "$work/plan-$distro" required) && -n $(plan_group "$work/plan-$distro" recommended) ]] ||
        fail "$distro plan lacks a required or recommended group"
    grep -q 'Dry run: no packages installed, no services enabled' "$work/plan-$distro" || fail "$distro plan"
    [[ -n ${KNAVE_TEST_PLAN_DIR:-} ]] && cp "$work/plan-$distro" "$KNAVE_TEST_PLAN_DIR/$distro.txt"
done
ok "all six components map to required and recommended packages on arch, fedora and debian"
for distro in arch fedora debian; do
    required=$(plan_group "$work/plan-$distro" required)
    for needed in xdg-utils wl-clipboard swaylock upower; do
        [[ " $required " == *" $needed "* ]] || fail "$distro: $needed should be required"
    done
done
ok "xdg-utils, wl-clipboard, swaylock and upower are required everywhere"
for distro in arch fedora; do
    required=$(plan_group "$work/plan-$distro" required)
    recommended=$(plan_group "$work/plan-$distro" recommended)
    [[ " $required " == *" dconf "* ]] || fail "$distro: dconf should be required"
    [[ " $recommended " != *" dconf "* ]] || fail "$distro: dconf should not be recommended"
    [[ " $recommended " == *" gsettings-desktop-schemas "* ]] || fail "$distro: gsettings-desktop-schemas should remain recommended"
done
debian_required=$(plan_group "$work/plan-debian" required)
debian_recommended=$(plan_group "$work/plan-debian" recommended)
[[ " $debian_required " == *" dconf-cli "* ]] || fail "debian: dconf-cli should be required"
[[ " $debian_recommended " != *" dconf-cli "* ]] || fail "debian: dconf-cli should not be recommended"
[[ " $debian_recommended " == *" dconf-gsettings-backend "* &&
    " $debian_recommended " == *" gsettings-desktop-schemas "* &&
    " $debian_required " == *" libglib2.0-bin "* ]] ||
    fail "debian: optional GTK appearance packages should remain recommended (and libglib2.0-bin required by knave-files)"
ok "dconf executable is required everywhere (dconf-cli on debian) and optional GTK appearance packages stay recommended"
printf 'ID=debian\n' >"$work/os-release"
reset_state
printf '*\n' >"$work/state/pkgs-missing"
: >"$work/state/pkgs-installed"
run --release 0.0.3 --dry-run >"$work/out" 2>&1 || fail "unknown component: $(cat "$work/out")"
if grep -q 'no system package data for knave-mystery' "$work/out"; then
    ok "a component without package data is reported"
else
    fail "a component without package data is reported"
fi

# Row syntax and package-name sanity of the table itself.
sed '$d' "$installer" >"$work/installer-lib.sh"
if (
    # shellcheck disable=SC1091
    . "$work/installer-lib.sh"
    dependency_table
    for component in knave xdg-desktop-portal-knave knave-settings knave-files knave-welcome knave-notepad; do
        found=no
        for ((i = 0; i < ${#DEP_COMPONENT[@]}; i++)); do
            [[ ${DEP_COMPONENT[i]} == "$component" ]] && found=yes
        done
        [[ $found == yes ]] || { echo "no rows for $component" >&2; exit 1; }
    done
    for ((i = 0; i < ${#DEP_COMPONENT[@]}; i++)); do
        [[ ${DEP_KIND[i]} == required || ${DEP_KIND[i]} == recommended ]] || exit 1
        [[ -n ${DEP_WHY[i]} ]] || exit 1
        for distro in arch fedora debian; do
            read -r -a names <<<"${DEP_PACKAGES[$i:$distro]}"
            ((${#names[@]} > 0)) || { echo "row $i empty for $distro" >&2; exit 1; }
            for name in "${names[@]}"; do
                [[ $name == - || $name =~ ^[A-Za-z0-9][A-Za-z0-9+._-]*$ ]] || { echo "bad package '$name'" >&2; exit 1; }
            done
        done
    done
    # A row that is not exactly six fields is rejected.
    ( dep knave required too-few 2>/dev/null ) && exit 1
    exit 0
) ; then
    ok "dependency rows are well formed"
else
    fail "dependency table is malformed"
fi

# Package installation. knave has per-distro builds; fedora/debian use their own.
printf 'ID=arch\n' >"$work/os-release"
reset_home
reset_state
set_missing seatd swaylock kitty brightnessctl
run --dry-run >"$work/out" 2>&1 || fail "dry run plan: $(cat "$work/out")"
if [[ $(plan_group "$work/out" required) == "seatd swaylock" && $(plan_group "$work/out" recommended) == "brightnessctl kitty" ]]; then
    ok "plan lists missing packages grouped required/recommended"
else
    fail "plan lists missing packages grouped required/recommended"
fi
if ! has_call '^(sudo|pacman -S)' && [[ ! -e $work/home/data/calls.log ]]; then
    ok "dry run installs nothing"
else
    fail "dry run installs nothing"
fi

reset_home
run >"$work/out" 2>&1 && fail "no terminal and no --yes should fail"
if grep -q 'no terminal to confirm on' "$work/out" && grep -q 'seatd' "$work/out" && grep -q 'Rerun with --yes' "$work/out" &&
        [[ ! -e $work/home/data/calls.log ]] && ! has_call '^pacman -S'; then
    ok "no terminal and no --yes: fails before installing anything"
else
    fail "no terminal and no --yes: fails before installing anything"
fi

reset_home
reset_state
set_missing seatd swaylock kitty brightnessctl
run --yes >"$work/out" 2>&1 || fail "--yes: $(cat "$work/out")"
if [[ $(installed_by_pm '^pacman -S ' 3) == "brightnessctl kitty seatd swaylock" ]] &&
        has_call '^pacman -S --needed --noconfirm '; then
    ok "--yes installs exactly the missing packages with pacman"
else
    fail "--yes installs exactly the missing packages with pacman"
fi
if [[ -f $work/home/data/fake/knave ]]; then
    ok "Knave installs after the packages"
else
    fail "Knave installs after the packages"
fi

reset_home
reset_state
set_missing seatd kitty
run --yes --no-recommended >"$work/out" 2>&1 || fail "--no-recommended: $(cat "$work/out")"
if [[ $(installed_by_pm '^pacman -S ' 3) == "seatd" ]] && ! grep -q 'kitty' "$work/out"; then
    ok "--no-recommended installs required packages only"
else
    fail "--no-recommended installs required packages only"
fi

reset_home
reset_state
set_missing seatd kitty
run --no-deps >"$work/out" 2>&1 || fail "--no-deps: $(cat "$work/out")"
if ! has_call '^(sudo|pacman -S|systemctl)' && [[ -f $work/home/data/fake/knave ]] && grep -q 'seatd' "$work/out" &&
        grep -q 'Knave may not start until they are installed: seatd' "$work/out"; then
    ok "--no-deps prints what is missing, installs nothing, still installs Knave"
else
    fail "--no-deps prints what is missing, installs nothing, still installs Knave"
fi

# Prompting goes to the terminal, never stdin.
printf 'n\n' >"$work/answer-no"
printf 'y\n' >"$work/answer-yes"
reset_home
reset_state
set_missing seatd kitty
TEST_TTY=$work/answer-no run >"$work/out" 2>&1 && fail "declining a required package should abort"
if grep -q 'Install these packages? \[Y/n\]' "$work/out" && grep -q 'nothing was installed' "$work/out" &&
        [[ ! -e $work/home/data/calls.log ]] && ! has_call '^pacman -S'; then
    ok "declining aborts before installing Knave when required packages are missing"
else
    fail "declining aborts before installing Knave when required packages are missing"
fi
reset_home
reset_state
set_missing kitty
TEST_TTY=$work/answer-no run >"$work/out" 2>&1 || fail "declining recommended should continue: $(cat "$work/out")"
if grep -q 'continuing without the recommended' "$work/out" && [[ -f $work/home/data/fake/knave ]] && ! has_call '^pacman -S'; then
    ok "declining recommended packages only warns and installs Knave"
else
    fail "declining recommended packages only warns and installs Knave"
fi
reset_home
reset_state
set_missing seatd
TEST_TTY=$work/answer-yes run >"$work/out" 2>&1 || fail "terminal yes: $(cat "$work/out")"
if [[ $(installed_by_pm '^pacman -S ' 3) == "seatd" ]]; then
    ok "answering yes on the terminal installs the packages"
else
    fail "answering yes on the terminal installs the packages"
fi

# Fedora and Debian use their own tools and package names.
printf 'ID=fedora\n' >"$work/os-release"
reset_home
reset_state
set_missing glib2 NetworkManager
run --yes >"$work/out" 2>&1 || fail "fedora: $(cat "$work/out")"
if [[ $(installed_by_pm '^dnf install -y ' 3) == "NetworkManager glib2" ]]; then
    ok "fedora installs with dnf install -y"
else
    fail "fedora installs with dnf install -y"
fi
printf 'ID=debian\n' >"$work/os-release"
reset_home
reset_state
set_missing libglib2.0-0t64 network-manager
run --yes >"$work/out" 2>&1 || fail "debian: $(cat "$work/out")"
update_line=$(calls | grep -n '^apt-get update' | head -1 | cut -d: -f1)
install_line=$(calls | grep -n '^apt-get install -y ' | head -1 | cut -d: -f1)
if [[ -n $update_line && -n $install_line && $update_line -lt $install_line ]] &&
        [[ $(installed_by_pm '^apt-get install -y ' 3) == "libglib2.0-0t64 network-manager" ]]; then
    ok "debian runs apt-get update, then apt-get install -y with the missing packages"
else
    fail "debian runs apt-get update, then apt-get install -y with the missing packages"
fi
reset_home
reset_state
set_missing dconf-cli dconf-gsettings-backend
run --yes --no-recommended >"$work/out" 2>&1 || fail "debian --no-recommended: $(cat "$work/out")"
if [[ $(installed_by_pm '^apt-get install -y ' 3) == "dconf-cli" ]] &&
        ! grep -q 'dconf-gsettings-backend' "$work/out"; then
    ok "debian --no-recommended still installs dconf-cli without dconf-gsettings-backend"
else
    fail "debian --no-recommended still installs dconf-cli without dconf-gsettings-backend"
fi
rm "$work/dl/knave/v0.0.1/knave-v0.0.1-linux-x86_64-debian.tar.gz"
make_component knave 0.0.1 v0.0.1 arch
printf 'ID=arch\n' >"$work/os-release"

# Services.
all_units='bluetooth.service NetworkManager.service power-profiles-daemon.service pipewire.socket pipewire-pulse.socket wireplumber.service'
enabled_units() { calls | awk '/^systemctl .*enable --now/ { print $NF }' | sort | paste -sd' '; }
reset_home
reset_state
: >"$work/state/units-enabled"
: >"$work/state/units-active"
run --yes >"$work/out" 2>&1 || fail "services: $(cat "$work/out")"
if [[ $(enabled_units) == "$(tr ' ' '\n' <<<"$all_units" | sort | paste -sd' ')" ]] &&
        has_call '^systemctl enable --now bluetooth.service$' &&
        has_call '^systemctl --user enable --now wireplumber.service$' &&
        has_call '^sudo systemctl enable --now NetworkManager.service$' &&
        ! has_call 'sudo systemctl --user'; then
    ok "--yes enables system units via sudo and user units without"
else
    fail "--yes enables system units via sudo and user units without"
fi
reset_home
reset_state
: >"$work/state/units-enabled"
: >"$work/state/units-active"
set_missing seatd
run --yes >"$work/out" 2>&1 || fail "order: $(cat "$work/out")"
pm_line=$(calls | grep -n '^pacman -S' | head -1 | cut -d: -f1)
svc_line=$(calls | grep -n 'enable --now' | head -1 | cut -d: -f1)
if [[ $pm_line -lt $svc_line ]]; then
    ok "services are enabled after the packages are installed"
else
    fail "services are enabled after the packages are installed"
fi

reset_home
reset_state
printf '%s\n' bluetooth.service user:pipewire.socket >"$work/state/units-enabled"
printf '%s\n' bluetooth.service user:pipewire.socket >"$work/state/units-active"
run --yes >"$work/out" 2>&1 || fail "partial services: $(cat "$work/out")"
if [[ $(enabled_units) == "NetworkManager.service pipewire-pulse.socket power-profiles-daemon.service wireplumber.service" ]]; then
    ok "units that are already enabled and active are skipped"
else
    fail "units that are already enabled and active are skipped"
fi

reset_home
reset_state
: >"$work/state/units-enabled"
printf '%s\n' systemd-networkd.service >"$work/state/units-active"
run --yes >"$work/out" 2>&1 || fail "networkd: $(cat "$work/out")"
if grep -q 'NetworkManager.service *skipped: systemd-networkd.service is active' "$work/out" &&
        grep -q 'to enable it yourself: sudo systemctl enable --now NetworkManager.service' "$work/out" &&
        [[ $(enabled_units) != *NetworkManager* && $(enabled_units) == *bluetooth.service* ]]; then
    ok "NetworkManager is left alone while systemd-networkd is active, with the command to enable it"
else
    fail "NetworkManager is left alone while systemd-networkd is active, with the command to enable it"
fi
reset_state
: >"$work/state/units-enabled"
printf '%s\n' iwd.service >"$work/state/units-active"
if run --dry-run >"$work/out" 2>&1 && grep -q 'NetworkManager.service *skipped: iwd.service is active' "$work/out"; then
    ok "a standalone iwd also keeps NetworkManager from being enabled"
else
    fail "a standalone iwd also keeps NetworkManager from being enabled"
fi
printf '%s\n' NetworkManager.service iwd.service >"$work/state/units-active"
printf '%s\n' NetworkManager.service >"$work/state/units-enabled"
if run --dry-run >"$work/out" 2>&1 && ! grep -q 'NetworkManager.service *skipped' "$work/out"; then
    ok "iwd as the backend of a running NetworkManager is not a conflict"
else
    fail "iwd as the backend of a running NetworkManager is not a conflict"
fi

reset_home
reset_state
: >"$work/state/units-enabled"
: >"$work/state/units-active"
set_missing seatd
run --yes --no-services >"$work/out" 2>&1 || fail "--no-services: $(cat "$work/out")"
if [[ -z $(enabled_units) && $(installed_by_pm '^pacman -S ' 3) == seatd ]] && grep -q 'Skipping services (--no-services)' "$work/out"; then
    ok "--no-services installs packages but enables nothing"
else
    fail "--no-services installs packages but enables nothing"
fi
reset_home
: >"$work/state/units-enabled"
: >"$work/state/units-active"
run --no-deps >"$work/out" 2>&1 || fail "--no-deps services: $(cat "$work/out")"
if [[ -z $(enabled_units) ]]; then
    ok "--no-deps enables no services either"
else
    fail "--no-deps enables no services either"
fi

reset_home
reset_state
: >"$work/state/units-enabled"
: >"$work/state/units-active"
set_missing seatd
run --dry-run >"$work/out" 2>&1 || fail "dry run services: $(cat "$work/out")"
if [[ -z $(enabled_units) ]] && grep -q 'Services to enable' "$work/out" && grep -q 'bluetooth.service' "$work/out" &&
        grep -q 'wireplumber.service' "$work/out"; then
    ok "dry run lists the services without enabling them"
else
    fail "dry run lists the services without enabling them"
fi

reset_home
reset_state
: >"$work/state/units-enabled"
: >"$work/state/units-active"
: >"$work/state/no-user-manager"
run --yes >"$work/out" 2>&1 || fail "no user manager: $(cat "$work/out")"
if [[ $(enabled_units) == "NetworkManager.service bluetooth.service power-profiles-daemon.service" ]] &&
        grep -q 'systemctl --user enable --now pipewire.socket' "$work/out" && grep -q 'not reachable' "$work/out"; then
    ok "without a user manager the user units are printed, not failed"
else
    fail "without a user manager the user units are printed, not failed"
fi

reset_home
reset_state
: >"$work/state/units-enabled"
: >"$work/state/units-active"
set_missing power-profiles-daemon
printf '' >"$work/state/pkgs-missing.tmp"
grep -vx tuned-ppd "$work/state/pkgs-missing" >"$work/state/pkgs-missing.tmp"
mv "$work/state/pkgs-missing.tmp" "$work/state/pkgs-missing"
run --yes >"$work/out" 2>&1 || fail "tuned-ppd: $(cat "$work/out")"
if ! has_call 'pacman -S.*power-profiles-daemon' && [[ $(enabled_units) != *power-profiles-daemon* ]] &&
        grep -q 'tuned-ppd is installed' "$work/out"; then
    ok "tuned-ppd replaces power-profiles-daemon: not installed, not enabled"
else
    fail "tuned-ppd replaces power-profiles-daemon: not installed, not enabled"
fi
reset_state
set_missing power-profiles-daemon
printf '#!/bin/sh\n' >"$work/bin/powerprofilesctl"
chmod 755 "$work/bin/powerprofilesctl"
run --dry-run >"$work/out" 2>&1 || fail "powerprofilesctl: $(cat "$work/out")"
if ! grep -q '^    power-profiles-daemon ' "$work/out" && grep -q 'powerprofilesctl is already installed' "$work/out"; then
    ok "an existing powerprofilesctl also satisfies power-profiles-daemon"
else
    fail "an existing powerprofilesctl also satisfies power-profiles-daemon"
fi
rm "$work/bin/powerprofilesctl"

# Vulkan is recommended, never required; Arch gets the driver for each GPU.
# fake_gpu CARD VENDOR DRIVER
fake_gpu() {
    mkdir -p "$work/drm/$1/device" "$work/drivers/$3"
    printf '%s\n' "$2" >"$work/drm/$1/device/vendor"
    ln -sfn "$work/drivers/$3" "$work/drm/$1/device/driver"
}
rm -rf "$work/drm"
fake_gpu card0 0x10de nvidia
fake_gpu card1 0x8086 i915
fake_gpu card2 0x1002 amdgpu
mkdir -p "$work/drm/card0-eDP-1" # a connector, not a GPU
printf 'ID=arch\n' >"$work/os-release"
reset_home
reset_state
printf '*\n' >"$work/state/pkgs-missing"
: >"$work/state/pkgs-installed"
run --dry-run >"$work/out" 2>&1 || fail "gpu plan: $(cat "$work/out")"
recommended=$(plan_group "$work/out" recommended)
required=$(plan_group "$work/out" required)
if [[ " $recommended " == *" vulkan-intel "* && " $recommended " == *" vulkan-radeon "* &&
    " $recommended " == *" vulkan-icd-loader "* && " $recommended " != *" vulkan-nouveau "* &&
    " $required " != *vulkan* ]]; then
    ok "arch recommends vulkan-intel and vulkan-radeon for detected GPUs, nothing for proprietary NVIDIA"
else
    fail "arch GPU detection: required='$required' recommended='$recommended'"
fi
rm -rf "$work/drm"
fake_gpu card0 0x10de nouveau
run --dry-run >"$work/out" 2>&1 || fail "nouveau plan: $(cat "$work/out")"
[[ " $(plan_group "$work/out" recommended) " == *" vulkan-nouveau "* ]] && ok "nouveau GPU gets vulkan-nouveau"
rm -rf "$work/drm"
run --dry-run >"$work/out" 2>&1 || fail "no-gpu plan: $(cat "$work/out")"
recommended=$(plan_group "$work/out" recommended)
[[ " $recommended " == *" vulkan-icd-loader "* && " $recommended " != *" vulkan-intel "* ]] &&
    ok "no detected GPU: only the Vulkan loader is recommended"
make_component knave 0.0.1 v0.0.1 debian
make_component knave 0.0.1 v0.0.1 fedora
for distro in fedora debian; do
    printf 'ID=%s\n' "$distro" >"$work/os-release"
    run --dry-run >"$work/out" 2>&1 || fail "$distro vulkan plan: $(cat "$work/out")"
    [[ " $(plan_group "$work/out" recommended) " == *" mesa-vulkan-drivers "* && " $(plan_group "$work/out" required) " != *vulkan* ]] ||
        fail "$distro: Vulkan must be recommended only"
done
ok "fedora and debian recommend mesa-vulkan-drivers and never require Vulkan"
printf 'ID=arch\n' >"$work/os-release"

# Uninstalling never touches packages or services.
reset_home
reset_state
run --yes >/dev/null 2>&1 || fail "install before uninstall"
: >"$work/state/calls.log"
run --uninstall --yes >"$work/out" 2>&1 || fail "uninstall: $(cat "$work/out")"
if [[ ! -s $work/state/calls.log ]]; then
    ok "--uninstall leaves packages and services alone"
else
    fail "--uninstall leaves packages and services alone"
fi

# Stable or nightly: explicit flags, the newer-wins suggestion, and the prompt.
reset_home
reset_state
write_site 0.0.1 <<'TOML'
[release]
version = "0.0.1"
date = "2026-12-19T19:45:24Z"

[components]
knave = "0.0.1"
knave-files = "0.0.1"
TOML
nv=0.0.2-nightly.20261220.3
nt="v$nv"
make_nightly "$nt" knave "$nv" "$nt" arch
make_nightly "$nt" knave-files 0.0.2-nightly.20261220.3 "$nt"
write_nightly() {
    mkdir -p "$work/dl/knave/nightly"
    cat >"$work/dl/knave/nightly/nightly.toml" <<TOML
[release]
version = "$nv"
tag = "${2:-$nt}"
date = "$1"

[components]
knave = "$nv"
knave-files = "$nv"
TOML
}
write_nightly 2026-12-20T00:12:34Z
run --dry-run >"$work/out" 2>&1 || fail "auto channel: $(cat "$work/out")"
grep -q 'Installing nightly, the most recently published' "$work/out" && grep -q '==> Knave 0.0.2-nightly.20261220.3 for arch' "$work/out" &&
    grep -q 'All 2 components verified against knave v0.0.2-nightly.20261220.3' "$work/out" &&
    ok "without a terminal the newer nightly is installed"
write_nightly 2026-12-19T10:00:00Z
run --dry-run >"$work/out" 2>&1 || fail "older nightly: $(cat "$work/out")"
grep -q 'Installing stable' "$work/out" && grep -q '==> Knave 0.0.1 for arch' "$work/out" &&
    ok "a nightly older than the stable release suggests stable"
run --nightly --dry-run >"$work/out" 2>&1 || fail "--nightly older than stable: $(cat "$work/out")"
grep -q 'the latest nightly is older than stable 0.0.1; installing stable' "$work/out" &&
    grep -q '==> Knave 0.0.1 for arch' "$work/out" && ! grep -q '0.0.2-nightly' "$work/out" &&
    ok "--nightly installs the newer stable release when the nightly is older"
reset_home
TEST_TTY=$work/no-tty run --nightly --no-deps >"$work/out" 2>&1 || fail "--nightly fallback install: $(cat "$work/out")"
grep -qx 'release=0.0.1' "$work/prefix/share/knave/install/installed" &&
    grep -qx 'channel=stable' "$work/prefix/share/knave/install/installed" &&
    ok "--nightly records stable when it installs the stable release"
write_nightly 2026-12-20T00:12:34Z
run --stable --dry-run >"$work/out" 2>&1 && grep -q '==> Knave 0.0.1 for arch' "$work/out" && ! grep -q nightly "$work/out" &&
    ok "--stable never looks at the nightly"
run --release 0.0.1 --dry-run >"$work/out" 2>&1 && grep -q '==> Knave 0.0.1 for arch' "$work/out" &&
    ok "--release installs that stable release"
run --nightly --release 0.0.1 --dry-run >"$work/out" 2>&1 && fail "--nightly with --release should fail"
ok "--nightly and --release conflict"
printf 's\n' >"$work/answer-s"
TEST_TTY=$work/answer-s run --dry-run >"$work/out" 2>&1 || fail "prompt stable: $(cat "$work/out")"
grep -q 'Choice \[n\]' "$work/out" && grep -q '==> Knave 0.0.1 for arch' "$work/out" &&
    ok "the prompt suggests the newer nightly and honors 's'"
printf '\n' >"$work/answer-empty"
TEST_TTY=$work/answer-empty run --dry-run --no-deps >"$work/out" 2>&1 || fail "prompt default: $(cat "$work/out")"
grep -q '==> Knave 0.0.2-nightly.20261220.3' "$work/out" && ok "Enter takes the suggested channel"
reset_home
TEST_TTY=$work/no-tty run --nightly --no-deps >"$work/out" 2>&1 || fail "nightly install: $(cat "$work/out")"
grep -qx 'channel=nightly' "$work/prefix/share/knave/install/installed" &&
    grep -qx 'date=2026-12-20T00:12:34Z' "$work/prefix/share/knave/install/installed" &&
    grep -qx "release=$nv" "$work/prefix/share/knave/install/installed" &&
    ok "the install record keeps the channel, release and its date for update checks"
printf 'x\n' >"$work/answer-x"
TEST_TTY=$work/answer-x run --dry-run >"$work/out" 2>&1 && fail "an unknown answer should abort"
ok "an unknown channel answer aborts"
make_nightly "$nt" knave-files 0.0.2-nightly.20261220.3 v0.0.1
run --nightly --dry-run >"$work/out" 2>&1 && fail "nightly built against stable core should fail"
grep -q 'Refusing an incompatible set' "$work/out" && ok "a nightly component built against another core is refused"
make_nightly "$nt" knave-files 0.0.2-nightly.20261220.3 "$nt"
rm "$work/dl/knave/nightly/nightly.toml"
run --dry-run >"$work/out" 2>&1 && grep -q 'no nightly build is published; installing stable 0.0.1' "$work/out" &&
    ok "falls back to stable when no nightly is published"
run --nightly --dry-run >"$work/out" 2>&1 || fail "--nightly without a nightly: $(cat "$work/out")"
grep -q 'no nightly build is published; installing stable 0.0.1' "$work/out" &&
    grep -q '==> Knave 0.0.1 for arch' "$work/out" &&
    ok "--nightly falls back to stable when no nightly is published"
write_nightly 2026-12-20T00:12:34Z v0.0.3-nightly.20261220.3
run --nightly --dry-run >"$work/out" 2>&1 && fail "mismatched nightly tag should fail"
grep -q 'does not match version' "$work/out" && ok "the nightly tag must match the nightly version"
write_nightly 2026-12-20T00:12:34Z
sed -i 's/^version = .*/version = "0.0.3-nightly.20261220.3"/' "$work/dl/knave/nightly/nightly.toml"
sed -i 's/^tag = .*/tag = "v0.0.3-nightly.20261220.3"/' "$work/dl/knave/nightly/nightly.toml"
run --nightly --dry-run >"$work/out" 2>&1 && fail "nightly version differing from knave should fail"
grep -q 'does not match its knave version' "$work/out" && ok "the nightly version must equal knave's"

printf 'All %d installer tests passed.\n' "$pass"
