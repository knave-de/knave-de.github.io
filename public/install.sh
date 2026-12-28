#!/usr/bin/env bash
# Knave Desktop Environment installer.
#
#   curl -fsSL https://knave-de.github.io/install.sh | bash
#   curl -fsSL https://knave-de.github.io/install.sh | bash -s -- --help
#
# Installs one published Knave release set, stable or nightly (system-wide into /usr/local by
# default, or into ~/.local with --user): the exact component versions named
# in https://knave-de.github.io/releases/<version>.toml. --nightly resolves
# to the most recent published set, nightly or stable. Every tarball is
# downloaded and verified, and all components must have been built against the
# same knave core tag, before anything is installed. It then installs the
# system packages those components need at run time (see dependency_table) and
# enables the system and user services Knave's quick settings rely on.

# Everything runs from main() so a truncated download never executes partially.
set -euo pipefail

SITE_URL=${KNAVE_SITE_URL:-https://knave-de.github.io}
# {repo} {tag} {asset} are substituted per download. Kept out of ${..:-..},
# whose first '}' would end the expansion.
DEFAULT_DOWNLOAD_URL='https://github.com/knave-de/{repo}/releases/download/{tag}/{asset}'
DOWNLOAD_URL=${KNAVE_DOWNLOAD_URL:-$DEFAULT_DOWNLOAD_URL}
# The floating `nightly` release keeps only `nightly.toml`, which points via
# `[release].tag` to the latest permanent dated prerelease of the knave repo.
NIGHTLY_REPO=knave
NIGHTLY_TAG=nightly
OS_RELEASE=${KNAVE_OS_RELEASE:-/etc/os-release}
# Present only while systemd is PID 1 (the check sd_booted() uses).
SYSTEMD_DIR=${KNAVE_SYSTEMD_DIR:-/run/systemd/system}
# Where confirmations are read from: stdin is the script under `curl | bash`.
PROMPT_TTY=${KNAVE_TTY:-/dev/tty}
# GPUs are read from sysfs to pick Arch's hardware-specific Vulkan driver.
DRM_DIR=${KNAVE_DRM_DIR:-/sys/class/drm}
ARCH_TRIPLE=linux-x86_64
# Components that other components need running first; the rest keep manifest order.
INSTALL_FIRST=(knave xdg-desktop-portal-knave)

usage() {
    cat <<'USAGE'
Usage: install.sh [options]

Options:
  --stable            Install the current stable release.
  --nightly           Install the newest published release: the nightly build when
                      it is newer than stable, otherwise the stable release.
  --release VERSION   Install this stable Knave release.
  --system            Install into /usr/local and register the Knave login session
                      (default; the component installers use sudo when needed).
  --user              Install into ~/.local instead, without root. Registering the
                      login session then needs sudo for one file.
  --no-session        With --user, do not register the Knave login session.
  --uninstall         Remove the Knave release installed by this script (add
                      --user for a --user install). System packages and services
                      are never removed.
  --dry-run           Download and verify everything and print the package and
                      service plan, then stop before installing anything.
  -y, --yes           Do not ask before installing packages and enabling services.
  --no-deps           Do not install system packages or enable services; only
                      print which packages are missing.
  --no-recommended    Install only the required packages, not the recommended ones.
  --no-services       Do not enable any services.
  -h, --help          Show this help.

System packages are installed with pacman, dnf or apt-get through sudo. Without
a terminal to ask on (stdin is the script under `curl | bash`), pass --yes, or
skip the step with --no-deps / --no-services.

Without --stable, --nightly or --release, the installer asks which one to
install and suggests whichever was published more recently; without a terminal
(or with --yes) it takes that suggestion. --nightly always installs whichever
of nightly or stable was published more recently.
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

# manifest_value FILE SECTION KEY
manifest_value() {
    toml_section "$1" "$2" | awk -F'\t' -v k="$3" '$1 == k { print $2; exit }'
}

# The [release] date is UTC RFC 3339 (2026-12-20T00:12:34Z), so newer sorts
# later as a string. A manifest without one counts as oldest.
manifest_date() {
    local date
    date=$(manifest_value "$1" release date)
    if [[ -n $date && ! $date =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$ ]]; then
        die "invalid release date '$date' in $(basename -- "$1")."
    fi
    printf '%s' "$date"
}

# newer_channel STABLE_MANIFEST NIGHTLY_MANIFEST -> prints stable|nightly
newer_channel() {
    local stable=$1 nightly=$2
    local stable_date nightly_date
    stable_date=$(manifest_date "$stable")
    nightly_date=$(manifest_date "$nightly")
    if [[ $nightly_date > $stable_date ]]; then
        printf nightly
    else
        printf stable
    fi
}

# choose_channel STABLE_MANIFEST NIGHTLY_MANIFEST ASSUME_YES -> prints stable|nightly
choose_channel() {
    local stable=$1 nightly=$2 assume_yes=$3
    local stable_date nightly_date suggested answer
    stable_date=$(manifest_date "$stable")
    nightly_date=$(manifest_date "$nightly")
    suggested=$(newer_channel "$stable" "$nightly")
    if [[ $assume_yes == no ]] && can_prompt; then
        {
            printf 'Which Knave do you want to install?\n'
            printf '  [s] stable   %s  (published %s)\n' "$(manifest_value "$stable" release version)" "${stable_date:-unknown}"
            printf '  [n] nightly  %s  (built %s)\n' "$(manifest_value "$nightly" release version)" "${nightly_date:-unknown}"
            printf 'Choice [%s]: ' "${suggested:0:1}"
        } >&2
        read -r answer <"$PROMPT_TTY" || answer=""
        case ${answer:-$suggested} in
            [Ss] | [Ss]table) suggested=stable ;;
            [Nn] | [Nn]ightly) suggested=nightly ;;
            *) die "unrecognized choice '$answer'; pass --stable or --nightly." ;;
        esac
    else
        say "Installing $suggested, the most recently published Knave (pass --stable or --nightly to choose)." >&2
    fi
    printf '%s' "$suggested"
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

# --- Runtime dependency data -------------------------------------------------
# What each component needs from the system, per distribution. Edit this block
# (and only this block) when a component starts or stops using an external
# program, library, D-Bus service or systemd unit.
#
#   dep COMPONENT KIND WHY ARCH FEDORA DEBIAN
#     KIND is `required` (Knave does not start, or a core function breaks) or
#     `recommended` (one feature degrades). WHY names the feature or UI element
#     that needs the packages; the install plan prints it. The last three are
#     space-separated package names for Arch, Fedora 45 and Debian 13; `-` means
#     nothing is needed on that distribution. Every component has at least one
#     row so that a component without data is reported, not silently skipped.
#   svc COMPONENT SCOPE UNIT WHY GUARD
#     A unit enabled with `systemctl enable --now` once its packages are
#     installed. SCOPE is `system` (via sudo) or `user` (the invoking user).
#     GUARD names an extra rule, or `-` for none.
#
# Package names were checked against the Arch repositories, the Fedora 45
# `releases/45/Everything` primary metadata and the Debian 13 (trixie) Packages
# and Contents indexes. Deliberately not listed: a web browser (xdg-open uses
# the user's default; Knave pins none) and xdg-terminal-exec (the Overview hides Terminal=true applications).
# Prints Arch's Vulkan driver packages for this machine's GPUs (PCI vendor and
# bound kernel driver). Fedora and Debian ship one mesa-vulkan-drivers package.
# NVIDIA's proprietary driver brings its own Vulkan driver (nvidia-utils).
arch_vulkan_drivers() {
    local card vendor driver pkg
    local -a found=()
    for card in "$DRM_DIR"/card[0-9]*; do
        [[ ${card##*/} == *-* ]] && continue # connectors such as card0-eDP-1
        [[ -r $card/device/vendor ]] || continue
        vendor=$(<"$card/device/vendor")
        driver=""
        [[ -d $card/device/driver ]] && driver=$(cd -P -- "$card/device/driver" && pwd) && driver=${driver##*/}
        case $vendor in
            0x8086) pkg=vulkan-intel ;;
            0x1002) pkg=vulkan-radeon ;;
            0x10de) [[ $driver == nouveau ]] && pkg=vulkan-nouveau || pkg="" ;;
            *) pkg="" ;;
        esac
        [[ -n $pkg && " ${found[*]} " != *" $pkg "* ]] && found+=("$pkg")
    done
    printf '%s' "${found[*]}"
}

dependency_table() {
    # knave: required.
    dep knave required "Wayland client and EGL libraries (loaded at run time)" \
        "wayland" "libwayland-client libwayland-egl" "libwayland-client0 libwayland-egl1"
    # Villain renders with GLES and the shell/apps prefer EGL, so OpenGL/EGL is
    # required and Vulkan is only a fallback.
    dep knave required "graphics stack: gbm (linked), EGL and Mesa OpenGL drivers" \
        "mesa libglvnd" \
        "mesa-libgbm mesa-libEGL mesa-dri-drivers" \
        "libgbm1 libegl1 libgl1-mesa-dri"
    dep knave required "input devices and keymaps (libinput, xkbcommon)" \
        "libinput libxkbcommon" "libinput libxkbcommon" "libinput10 libxkbcommon0"
    dep knave required "access to GPU and input devices from a login session (libseat)" \
        "seatd" "libseat" "libseat1"
    dep knave required "systemd, udev and logind (session target, device enumeration, lock before sleep)" \
        "systemd systemd-libs" "systemd systemd-libs" "systemd libudev1"
    dep knave required "notification history database (SQLite)" \
        "sqlite" "sqlite-libs" "libsqlite3-0"
    dep knave required "authentication dialogs (polkit agent libraries and daemon)" \
        "polkit" "polkit polkit-libs" "polkitd libpolkit-agent-1-0 libpolkit-gobject-1-0"
    dep knave required "GLib and GIO (linked)" \
        "glib2" "glib2" "libglib2.0-0t64"
    dep knave required "D-Bus session bus and dbus-update-activation-environment (session start)" \
        "dbus" "dbus-tools" "dbus-bin dbus-user-session"
    dep knave required "GTK window-button policy compiler (dconf, session start)" \
        "dconf" "dconf" "dconf-cli"
    dep knave required "screen lock (Villain session lock; package provides the PAM config)" \
        "swaylock" "swaylock" "swaylock"
    dep knave required "xdg-open for the screenshot notification action" \
        "xdg-utils" "xdg-utils" "xdg-utils"
    dep knave required "quick settings Network (nmcli)" \
        "networkmanager" "NetworkManager" "network-manager"
    dep knave required "quick settings Bluetooth (bluetoothctl)" \
        "bluez bluez-utils" "bluez" "bluez"
    dep knave required "audio controls in quick settings (wpctl, pactl)" \
        "pipewire pipewire-pulse wireplumber libpulse" \
        "pipewire pipewire-pulseaudio wireplumber pulseaudio-utils" \
        "pipewire pipewire-pulse wireplumber pulseaudio-utils"
    dep knave required "quick settings battery (org.freedesktop.UPower)" \
        "upower" "upower" "upower"
    # Fedora's tuned-ppd also provides powerprofilesctl and conflicts with this
    # package; plan_packages leaves power-profiles-daemon out in that case.
    dep knave required "quick settings power profiles (powerprofilesctl)" \
        "power-profiles-daemon" "power-profiles-daemon" "power-profiles-daemon"
    # knave: recommended.
    dep knave recommended "Vulkan fallback renderer when EGL cannot serve the shell or apps" \
        "vulkan-icd-loader $(arch_vulkan_drivers)" \
        "vulkan-loader mesa-vulkan-drivers" \
        "libvulkan1 mesa-vulkan-drivers"
    dep knave recommended "default terminal (MOD+Return)" \
        "kitty" "kitty" "kitty"
    dep knave recommended "media keys (XF86AudioPlay, Next, Prev, Stop: playerctl)" \
        "playerctl" "playerctl" "playerctl"
    dep knave recommended "brightness slider and XF86MonBrightness keys (brightnessctl)" \
        "brightnessctl" "brightnessctl" "brightnessctl"
    dep knave recommended "quick settings Network > Manage networks button (nm-connection-editor)" \
        "nm-connection-editor" "nm-connection-editor" "nm-connection-editor"
    dep knave recommended "quick settings Audio devices & apps button (pavucontrol)" \
        "pavucontrol" "pavucontrol" "pavucontrol"
    dep knave recommended "X11 applications (Xwayland)" \
        "xorg-xwayland" "xorg-x11-server-Xwayland" "xwayland"
    dep knave recommended "GTK appearance sync (gsettings, dconf backend, schemas)" \
        "glib2 gsettings-desktop-schemas" \
        "glib2 gsettings-desktop-schemas" \
        "libglib2.0-bin dconf-gsettings-backend gsettings-desktop-schemas"
    dep knave recommended "battery charge limit helper (pkexec)" \
        "polkit" "polkit" "pkexec"

    # xdg-desktop-portal-knave.
    dep xdg-desktop-portal-knave required "portal frontend (xdg-desktop-portal)" \
        "xdg-desktop-portal" "xdg-desktop-portal" "xdg-desktop-portal"
    dep xdg-desktop-portal-knave required "fallback backend for portal interfaces Knave doesn't implement (knave-portals.conf)" \
        "xdg-desktop-portal-gtk" "xdg-desktop-portal-gtk" "xdg-desktop-portal-gtk"
    dep xdg-desktop-portal-knave required "screen casting (ScreenCast portal, libpipewire linked)" \
        "libpipewire pipewire wireplumber" "pipewire-libs pipewire wireplumber" "libpipewire-0.3-0t64 pipewire wireplumber"
    dep xdg-desktop-portal-knave required "keymaps for global shortcuts (xkbcommon, linked)" \
        "libxkbcommon" "libxkbcommon" "libxkbcommon0"
    dep xdg-desktop-portal-knave required "Email portal opens mailto: links (xdg-open)" \
        "xdg-utils" "xdg-utils" "xdg-utils"

    # knave-files.
    dep knave-files required "opening files and the trash (gio)" \
        "glib2" "glib2" "libglib2.0-bin"
    dep knave-files required "copying and pasting files (wl-copy, wl-paste)" \
        "wl-clipboard" "wl-clipboard" "wl-clipboard"
    dep knave-files recommended "volumes and trash integration (GVfs)" \
        "gvfs" "gvfs" "gvfs"
    dep knave-files recommended "content search (rg)" \
        "ripgrep" "ripgrep" "ripgrep"
    dep knave-files recommended "PDF previews (pdftoppm, prlimit)" \
        "poppler util-linux" "poppler-utils util-linux" "poppler-utils util-linux"
    dep knave-files recommended "open a terminal here (kitty, or \$TERMINAL)" \
        "kitty" "kitty" "kitty"

    # knave-welcome.
    dep knave-welcome required "Welcome links open in your browser (xdg-open)" \
        "xdg-utils" "xdg-utils" "xdg-utils"

    # Components that need nothing beyond knave.
    dep knave-settings required "nothing beyond knave (it drives the knave CLI)" "-" "-" "-"
    dep knave-notepad required "nothing beyond knave (fonts are bundled; uses knave's graphics stack)" "-" "-" "-"

    # Services. Packages that ship a unit do not all enable it.
    svc knave system bluetooth.service "quick settings Bluetooth (bluetoothctl)" -
    svc knave system NetworkManager.service "quick settings Network (nmcli)" no-other-network-manager
    svc knave system power-profiles-daemon.service "quick settings power profiles (powerprofilesctl)" unless-provided-elsewhere
    svc knave user pipewire.socket "audio controls in quick settings (wpctl, pactl)" -
    svc knave user pipewire-pulse.socket "audio controls in quick settings (wpctl, pactl)" -
    svc knave user wireplumber.service "audio controls in quick settings (wpctl, pactl)" -
    # upower is D-Bus activated: installing it is enough.
}

declare -a DEP_COMPONENT=() DEP_KIND=() DEP_WHY=()
declare -A DEP_PACKAGES=()
declare -a SVC_COMPONENT=() SVC_SCOPE=() SVC_UNIT=() SVC_WHY=() SVC_GUARD=()

dep() {
    (($# == 6)) || die "internal error: a dependency row needs 6 fields: $*"
    local row=${#DEP_COMPONENT[@]}
    DEP_COMPONENT+=("$1")
    DEP_KIND+=("$2")
    DEP_WHY+=("$3")
    DEP_PACKAGES["$row:arch"]=$4
    DEP_PACKAGES["$row:fedora"]=$5
    DEP_PACKAGES["$row:debian"]=$6
}

svc() {
    (($# == 5)) || die "internal error: a service row needs 5 fields: $*"
    SVC_COMPONENT+=("$1")
    SVC_SCOPE+=("$2")
    SVC_UNIT+=("$3")
    SVC_WHY+=("$4")
    SVC_GUARD+=("$5")
}

# --- Package and service planning ---------------------------------------------
# Results of plan_packages / plan_services, read by the printing and apply steps.
declare -a PLAN_ORDER=() MISSING_REQUIRED=() MISSING_RECOMMENDED=()
declare -A PLAN_KIND=() PLAN_WHY=() PLAN_USERS=() PLAN_ALT=()
PLAN_TOTAL=0
declare -a SVC_ENABLE=() SVC_SKIPPED=() SVC_MANUAL=()
declare -A SVC_WHY_OF=()
SVC_USER_MANAGER=reachable

pkg_manager_for() {
    case $1 in
        arch) printf pacman ;;
        fedora) printf dnf ;;
        debian) printf apt-get ;;
    esac
}

pkg_query_tool_for() {
    case $1 in
        arch) printf pacman ;;
        fedora) printf rpm ;;
        debian) printf dpkg-query ;;
    esac
}

pkg_installed() {
    local distro=$1 pkg=$2
    # dpkg-query expands ${Status} itself; "deinstall ok config-files" is not installed.
    # shellcheck disable=SC2016
    local status_format='${Status}'
    case $distro in
        arch) pacman -Q "$pkg" >/dev/null 2>&1 ;;
        fedora) rpm -q "$pkg" >/dev/null 2>&1 ;;
        debian) [[ $(dpkg-query -W -f="$status_format" "$pkg" 2>/dev/null) == *"install ok installed" ]] ;;
    esac
}

# Prints why an uninstalled package is not needed because something else already
# provides what Knave uses it for.
pkg_provided_elsewhere() {
    local distro=$1 pkg=$2
    if [[ $pkg == power-profiles-daemon ]]; then
        if pkg_installed "$distro" tuned-ppd; then
            printf 'tuned-ppd is installed'
        elif command -v powerprofilesctl >/dev/null 2>&1; then
            printf 'powerprofilesctl is already installed'
        else
            return 1
        fi
        return 0
    fi
    return 1
}

# plan_packages DISTRO INCLUDE_RECOMMENDED COMPONENT...
# Fills PLAN_* and MISSING_*; a package needed by several components appears
# once, and `required` wins over `recommended`.
plan_packages() {
    local distro=$1 recommended=$2
    shift 2
    PLAN_ORDER=() MISSING_REQUIRED=() MISSING_RECOMMENDED=()
    PLAN_KIND=() PLAN_WHY=() PLAN_USERS=() PLAN_ALT=()
    PLAN_TOTAL=0

    local component row known kind pkg
    local -a names
    for component in "$@"; do
        known=no
        for ((row = 0; row < ${#DEP_COMPONENT[@]}; row++)); do
            [[ ${DEP_COMPONENT[row]} == "$component" ]] || continue
            known=yes
            kind=${DEP_KIND[row]}
            [[ $kind == recommended && $recommended == no ]] && continue
            read -r -a names <<<"${DEP_PACKAGES[$row:$distro]}"
            for pkg in "${names[@]}"; do
                [[ $pkg == - ]] && continue
                if [[ -z ${PLAN_KIND[$pkg]:-} ]]; then
                    PLAN_ORDER+=("$pkg")
                    PLAN_KIND[$pkg]=$kind
                    PLAN_WHY[$pkg]=${DEP_WHY[row]}
                    PLAN_USERS[$pkg]=$component
                else
                    [[ $kind == required ]] && PLAN_KIND[$pkg]=required
                    [[ ", ${PLAN_USERS[$pkg]}, " == *", $component, "* ]] || PLAN_USERS[$pkg]+=", $component"
                fi
            done
        done
        [[ $known == yes ]] || warn "no system package data for $component; its dependencies were not checked."
    done

    local reason
    PLAN_TOTAL=${#PLAN_ORDER[@]}
    for pkg in "${PLAN_ORDER[@]}"; do
        pkg_installed "$distro" "$pkg" && continue
        if reason=$(pkg_provided_elsewhere "$distro" "$pkg"); then
            PLAN_ALT[$pkg]=$reason
            continue
        fi
        if [[ ${PLAN_KIND[$pkg]} == required ]]; then
            MISSING_REQUIRED+=("$pkg")
        else
            MISSING_RECOMMENDED+=("$pkg")
        fi
    done
}

print_package_group() {
    local title=$1 pkg
    shift
    (($# > 0)) || return 0
    printf '  %s:\n' "$title"
    for pkg in "$@"; do
        printf '    %-26s %s [%s]\n' "$pkg" "${PLAN_WHY[$pkg]}" "${PLAN_USERS[$pkg]}"
    done
}

unit_enabled() {
    if [[ $1 == user ]]; then
        systemctl --user is-enabled --quiet "$2" 2>/dev/null
    else
        systemctl is-enabled --quiet "$2" 2>/dev/null
    fi
}

unit_active() {
    if [[ $1 == user ]]; then
        systemctl --user is-active --quiet "$2" 2>/dev/null
    else
        systemctl is-active --quiet "$2" 2>/dev/null
    fi
}

# Prints the name of a running network manager that would clash with
# NetworkManager. iwd counts only here: while NetworkManager runs it may use iwd
# as its Wi-Fi backend.
conflicting_network_manager() {
    local unit
    for unit in systemd-networkd.service iwd.service connman.service dhcpcd.service netctl.service wicd.service; do
        if unit_active system "$unit"; then
            printf '%s' "$unit"
            return 0
        fi
    done
    return 1
}

# plan_services COMPONENT...
# Fills SVC_ENABLE ("scope unit"), SVC_SKIPPED ("scope unit reason") and
# SVC_MANUAL ("scope unit"): units that need the user's own session or a
# decision. Anything already enabled (and, for system units, running) is left
# alone; nothing is ever disabled, stopped or masked.
plan_services() {
    SVC_ENABLE=() SVC_SKIPPED=() SVC_MANUAL=() SVC_WHY_OF=()
    command -v systemctl >/dev/null 2>&1 || return 0

    local user_manager=reachable
    if [[ $(id -u) -eq 0 ]]; then
        user_manager="not available as root"
    elif ! systemctl --user show-environment >/dev/null 2>&1; then
        user_manager="not reachable from this shell (for example over ssh)"
    fi

    local -A seen=()
    local row scope unit conflict
    for ((row = 0; row < ${#SVC_COMPONENT[@]}; row++)); do
        [[ " $* " == *" ${SVC_COMPONENT[row]} "* ]] || continue
        scope=${SVC_SCOPE[row]}
        unit=${SVC_UNIT[row]}
        [[ -z ${seen[$scope $unit]:-} ]] || continue
        seen[$scope $unit]=1
        SVC_WHY_OF[$scope $unit]=${SVC_WHY[row]}

        if [[ $scope == user ]]; then
            if [[ $user_manager != reachable ]]; then
                SVC_MANUAL+=("$scope $unit")
            elif ! unit_enabled user "$unit"; then
                SVC_ENABLE+=("$scope $unit")
            fi
            continue
        fi

        if [[ ${SVC_GUARD[row]} == unless-provided-elsewhere && -n ${PLAN_ALT[${unit%.service}]:-} ]]; then
            SVC_SKIPPED+=("$scope $unit ${PLAN_ALT[${unit%.service}]}")
            continue
        fi
        if unit_enabled system "$unit" && unit_active system "$unit"; then
            continue
        fi
        if [[ ${SVC_GUARD[row]} == no-other-network-manager ]] && ! unit_active system "$unit" &&
            conflict=$(conflicting_network_manager); then
            SVC_SKIPPED+=("$scope $unit $conflict is active")
            continue
        fi
        SVC_ENABLE+=("$scope $unit")
    done
    SVC_USER_MANAGER=$user_manager
}

enable_command() {
    if [[ $1 == user ]]; then
        printf 'systemctl --user enable --now %s' "$2"
    else
        printf 'sudo systemctl enable --now %s' "$2"
    fi
}

print_service_plan() {
    local entry scope unit rest
    if ((${#SVC_ENABLE[@]} > 0)); then
        say "Services to enable (systemctl enable --now):"
        for entry in "${SVC_ENABLE[@]}"; do
            read -r scope unit <<<"$entry"
            printf '    %-26s %s (%s)\n' "$unit" "${SVC_WHY_OF[$entry]}" "$scope"
        done
    fi
    if ((${#SVC_SKIPPED[@]} > 0)); then
        say "Services not enabled:"
        for entry in "${SVC_SKIPPED[@]}"; do
            read -r scope unit rest <<<"$entry"
            printf '    %-26s skipped: %s\n' "$unit" "$rest"
            printf '      to enable it yourself: %s\n' "$(enable_command "$scope" "$unit")"
        done
    fi
    if ((${#SVC_MANUAL[@]} > 0)); then
        say "User services to enable from your login session (systemd user manager $SVC_USER_MANAGER):"
        for entry in "${SVC_MANUAL[@]}"; do
            read -r scope unit <<<"$entry"
            printf '    %s\n' "$(enable_command "$scope" "$unit")"
        done
    fi
}

# Runs a command as root, through sudo unless already root.
as_root() {
    if [[ $(id -u) -eq 0 ]]; then
        "$@"
    else
        need sudo
        sudo "$@"
    fi
}

install_packages() {
    local distro=$1
    shift
    say "Installing $# system packages with $(pkg_manager_for "$distro")"
    # stdin is the script under `curl | bash`; keep package managers off it.
    case $distro in
        arch)
            need pacman
            as_root pacman -S --needed --noconfirm "$@" </dev/null
            ;;
        fedora)
            need dnf
            as_root dnf install -y "$@" </dev/null
            ;;
        debian)
            need apt-get
            as_root env DEBIAN_FRONTEND=noninteractive apt-get update </dev/null
            as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y "$@" </dev/null
            ;;
    esac
}

enable_services() {
    local entry scope unit
    for entry in "${SVC_ENABLE[@]}"; do
        read -r scope unit <<<"$entry"
        say "Enabling $unit ($scope)"
        if [[ $scope == user ]]; then
            systemctl --user enable --now "$unit" </dev/null ||
                warn "could not enable $unit; run: $(enable_command "$scope" "$unit")"
        else
            as_root systemctl enable --now "$unit" </dev/null ||
                warn "could not enable $unit; run: $(enable_command "$scope" "$unit")"
        fi
    done
}

# True when a terminal is available to ask on.
can_prompt() {
    { : <"$PROMPT_TTY"; } 2>/dev/null
}

confirm() {
    local answer
    printf '%s [Y/n] ' "$1" >&2
    read -r answer <"$PROMPT_TTY" || answer=n
    case ${answer:-y} in
        [Yy]*) return 0 ;;
        *) return 1 ;;
    esac
}

# ensure_system_setup DISTRO ASSUME_YES USE_DEPS USE_RECOMMENDED USE_SERVICES DRY_RUN COMPONENT...
# Prints the plan, asks once, installs the missing packages, then enables services.
ensure_system_setup() {
    local distro=$1 assume_yes=$2 use_deps=$3 use_recommended=$4 use_services=$5 dry_run=$6
    shift 6
    local manager query
    manager=$(pkg_manager_for "$distro")
    query=$(pkg_query_tool_for "$distro")

    if ! command -v "$query" >/dev/null 2>&1; then
        [[ $use_deps == no || $dry_run == yes ]] || die "'$query' is required to check the installed packages but was not found."
        warn "'$query' not found; cannot check which system packages are installed."
        return 0
    fi

    dependency_table
    plan_packages "$distro" "$use_recommended" "$@"
    if [[ $use_deps == yes && $use_services == yes ]]; then
        plan_services "$@"
    else
        SVC_ENABLE=() SVC_SKIPPED=() SVC_MANUAL=()
    fi

    local -a missing=("${MISSING_REQUIRED[@]}" "${MISSING_RECOMMENDED[@]}")
    local pkg
    for pkg in "${!PLAN_ALT[@]}"; do
        say "Not installing $pkg: ${PLAN_ALT[$pkg]}."
    done
    if ((${#missing[@]} == 0)); then
        say "All $PLAN_TOTAL system packages for $distro are installed."
    else
        say "System packages for $distro: ${#missing[@]} of $PLAN_TOTAL missing ($manager)"
        print_package_group required "${MISSING_REQUIRED[@]}"
        print_package_group recommended "${MISSING_RECOMMENDED[@]}"
    fi
    print_service_plan

    if [[ $dry_run == yes ]]; then
        say "Dry run: no packages installed, no services enabled."
        return 0
    fi
    if [[ $use_deps == no ]]; then
        say "Skipping system packages and services (--no-deps)."
        ((${#MISSING_REQUIRED[@]} == 0)) ||
            warn "required packages are missing; Knave may not start until they are installed: ${MISSING_REQUIRED[*]}"
        return 0
    fi
    [[ $use_services == yes ]] || say "Skipping services (--no-services)."
    if ((${#missing[@]} == 0 && ${#SVC_ENABLE[@]} == 0)); then
        return 0
    fi

    local what="Install these packages and enable these services?"
    if ((${#missing[@]} == 0)); then
        what="Enable these services?"
    elif ((${#SVC_ENABLE[@]} == 0)); then
        what="Install these packages?"
    fi
    if [[ $assume_yes == no ]]; then
        if ! can_prompt; then
            die "there is no terminal to confirm on (stdin is the script). Missing packages: ${missing[*]:-none}; services to enable: ${#SVC_ENABLE[@]}. Rerun with --yes to apply them, or with --no-deps (everything) / --no-services (services only) to skip."
        fi
        if ! confirm "$what"; then
            ((${#MISSING_REQUIRED[@]} == 0)) ||
                die "required packages were not installed (${MISSING_REQUIRED[*]}); nothing was installed. Install them yourself or rerun with --no-deps."
            warn "continuing without the recommended packages and services above."
            return 0
        fi
    fi

    if ((${#missing[@]} > 0)); then
        install_packages "$distro" "${missing[@]}"
        for pkg in "${MISSING_REQUIRED[@]}"; do
            pkg_installed "$distro" "$pkg" || die "required package '$pkg' is still not installed."
        done
    fi
    enable_services
}

# xdg-desktop-portal reads the first directory holding a config for the
# current desktop, so an older Knave/Villain config in a user or /etc
# directory overrides the one just installed (e.g. Settings falls back to gtk).
warn_shadowing_portal_configs() {
    local mode=$1 dir file
    local -a dirs=("${XDG_CONFIG_HOME:-$HOME/.config}/xdg-desktop-portal")
    local -a config_dirs
    IFS=: read -r -a config_dirs <<<"${XDG_CONFIG_DIRS:-/etc/xdg}"
    for dir in "${config_dirs[@]}"; do dirs+=("$dir/xdg-desktop-portal"); done
    dirs+=(/etc/xdg-desktop-portal)
    [[ $mode == system ]] && dirs+=("${XDG_DATA_HOME:-$HOME/.local/share}/xdg-desktop-portal")
    for dir in "${dirs[@]}"; do
        for file in "$dir"/knave-portals.conf "$dir"/villain-portals.conf; do
            [[ -f $file ]] && warn "$file overrides the installed portal config; remove it so Knave's portal settings (dark mode, accent) apply."
        done
    done
    return 0
}

# Brings the invoking user's configuration up to date with the installed
# release, so apps work before the next login. The edits are Knave's own, and
# Knave repeats them for each user at login: a one-click update runs this as
# root and cannot tell whose files to change.
migrate_configuration() {
    local mode=$1 knave=${XDG_BIN_HOME:-$HOME/.local/bin}/knave
    [[ $mode == system ]] && knave=${PREFIX:-/usr/local}/bin/knave
    # Older releases have no migrations to run.
    [[ $("$knave" --help 2>/dev/null) == *'|migrate|'* ]] || return 0
    "$knave" config migrate || warn "some configuration files were not updated."
}

install_release() {
    local channel=$1 release=$2 mode=$3 session=$4 dry_run=$5
    local assume_yes=$6 use_deps=$7 use_recommended=$8 use_services=$9

    need curl tar sha256sum awk sed
    [[ $(uname -s) == Linux ]] || die "Knave only runs on Linux."
    [[ $(uname -m) == x86_64 ]] || die "Knave release builds are x86_64 only (this machine is $(uname -m))."
    if [[ $mode == user && $(id -u) -eq 0 ]]; then
        die "refusing a per-user install as root; run as your user, or drop --user for a system install."
    fi
    if [[ $mode == system && $session == no ]]; then
        warn "--no-session only applies to --user installs; system installs register the session."
    fi
    [[ -d $SYSTEMD_DIR ]] ||
        die "systemd is not running as the init system here ($SYSTEMD_DIR is missing). Knave's session runs as systemd user units and uses logind, so it currently requires systemd (not OpenRC, runit, s6 or sysvinit)."

    local distro work
    distro=$(detect_distro)
    work=$(mktemp -d "${TMPDIR:-/tmp}/knave-install.XXXXXX")
    # shellcheck disable=SC2064 # expand now: $work is local
    trap "rm -rf -- '$work'" EXIT

    # An explicit --release pins a stable release; otherwise stable is always
    # one candidate, including for --nightly so it can install the newest set.
    [[ -n $release ]] && channel=stable
    if [[ -z $release ]]; then
        fetch "$SITE_URL/releases/stable" "$work/stable"
        release=$(tr -d '[:space:]' <"$work/stable")
    fi
    [[ $release =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "invalid release version '$release'."
    fetch "$SITE_URL/releases/$release.toml" "$work/stable.toml"
    if [[ $channel != stable ]]; then
        local nightly_url
        nightly_url=$(download_url "$NIGHTLY_REPO" "$NIGHTLY_TAG" nightly.toml)
        if curl --proto '=https,file' --tlsv1.2 -fsSL --retry 3 -o "$work/nightly.toml" "$nightly_url" 2>/dev/null; then
            if [[ -z $channel ]]; then
                channel=$(choose_channel "$work/stable.toml" "$work/nightly.toml" "$assume_yes")
            elif [[ $(newer_channel "$work/stable.toml" "$work/nightly.toml") == stable ]]; then
                warn "the latest nightly is older than stable $release; installing stable."
                channel=stable
            fi
        else
            warn "no nightly build is published; installing stable $release."
            channel=stable
        fi
    fi

    local component_pattern='^[0-9]+\.[0-9]+\.[0-9]+$'
    local nightly_release_tag=""
    if [[ $channel == nightly ]]; then
        cp -- "$work/nightly.toml" "$work/manifest.toml"
        release=$(manifest_value "$work/manifest.toml" release version)
        [[ $release =~ ^[0-9]+\.[0-9]+\.[0-9]+-nightly\.[0-9]{8}\.[0-9]+$ ]] || die "invalid nightly version '$release'."
        nightly_release_tag=$(manifest_value "$work/manifest.toml" release tag)
        [[ $nightly_release_tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+-nightly\.[0-9]{8}\.[0-9]+$ ]] || die "invalid nightly tag '$nightly_release_tag'."
        [[ $nightly_release_tag == "v$release" ]] || die "nightly tag '$nightly_release_tag' does not match version '$release'."
        component_pattern='^[0-9]+\.[0-9]+\.[0-9]+-nightly\.[0-9]{8}\.[0-9]+$'
    else
        cp -- "$work/stable.toml" "$work/manifest.toml"
    fi

    say "Knave $release for $distro ($mode install)"

    local -A versions=()
    local -a order=()
    local name version
    while IFS=$'\t' read -r name version; do
        [[ $name =~ ^[a-z0-9-]+$ ]] || die "invalid component name '$name' in manifest."
        [[ $version =~ $component_pattern ]] || die "invalid version '$version' for $name in manifest."
        versions[$name]=$version
        order+=("$name")
    done < <(toml_section "$work/manifest.toml" components)
    [[ -n ${versions[knave]:-} ]] || die "manifest for $release does not name a knave version."
    if [[ $channel == nightly && ${versions[knave]} != "$release" ]]; then
        die "nightly $release does not match its knave version ${versions[knave]}."
    fi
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
    local tag sums asset expected dir info core repo release_tag
    for name in "${install_order[@]}"; do
        version=${versions[$name]}
        tag="v$version"
        repo=$name release_tag=$tag
        if [[ $channel == nightly ]]; then
            repo=$NIGHTLY_REPO release_tag=$nightly_release_tag
        fi
        sums="$work/$name.sums"
        fetch "$(download_url "$repo" "$release_tag" SHA256SUMS.txt)" "$sums"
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
        fetch "$(download_url "$repo" "$release_tag" "$asset")" "$work/$asset"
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
    ensure_system_setup "$distro" "$assume_yes" "$use_deps" "$use_recommended" "$use_services" "$dry_run" "${install_order[@]}"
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
        # channel and date let Knave's update check compare against newer sets.
        printf 'release=%s\nchannel=%s\ndate=%s\nmode=%s\ndistro=%s\nsession=%s\n' \
            "$release" "${channel:-stable}" "$(manifest_date "$work/manifest.toml")" "$mode" "$distro" "$session"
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
    migrate_configuration "$mode"
    warn_shadowing_portal_configs "$mode"
    if [[ $mode == user && $session == no ]]; then
        say "The login session was not registered; rerun without --no-session to add it."
    fi
    say "Log out and choose \"Knave\" in your display manager to start it."
}

uninstall_release() {
    local mode=$1 session=$2
    local state
    state=$(state_dir_for "$mode")
    if [[ ! -f $state/installed ]]; then
        local other=user
        [[ $mode == user ]] && other=system
        if [[ -f $(state_dir_for "$other")/installed ]]; then
            die "no Knave release installed by this script was found in $state, but a $other install exists; rerun with --$other."
        fi
        die "no Knave release installed by this script was found in $state."
    fi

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
    local channel="" release="" mode=system session=yes action=install dry_run=no
    local assume_yes=no use_deps=yes use_recommended=yes use_services=yes
    while (($# > 0)); do
        case $1 in
            --release)
                (($# >= 2)) || die "--release needs a version."
                release=$2
                shift
                ;;
            --release=*) release=${1#--release=} ;;
            --stable) channel=stable ;;
            --nightly) channel=nightly ;;
            --user) mode=user ;;
            --system) mode=system ;;
            --no-session) session=no ;;
            --uninstall) action=uninstall ;;
            --dry-run) dry_run=yes ;;
            -y | --yes) assume_yes=yes ;;
            --no-deps) use_deps=no ;;
            --no-recommended) use_recommended=no ;;
            --no-services) use_services=no ;;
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
        if [[ $channel == nightly && -n $release ]]; then
            die "--nightly and --release cannot be combined."
        fi
        install_release "$channel" "$release" "$mode" "$session" "$dry_run" "$assume_yes" "$use_deps" "$use_recommended" "$use_services"
    fi
}

main "$@"
