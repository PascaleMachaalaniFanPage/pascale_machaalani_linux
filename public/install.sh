#!/usr/bin/env bash
# ============================================================================
#  Pascale Linux Builder (Debian 13 Trixie · live-build · GNOME)
#  Independent, unofficial fan-made project inspired by Pascale Machaalani.
#  NOT affiliated with, endorsed by, or representing the artist.
#  License: GPLv2 — Free & Open Source
#  Repository: https://github.com/PascaleMachaalaniFanPage/pascale_machaalani_linux
#  Authored/refactored with Gemini.
# ============================================================================

set -euo pipefail

DRY_RUN="${PASCALE_DRY_RUN:-0}"

print_usage() {
  cat << 'EOF'
Pascale Linux Builder — Debian 13 (Trixie) live-build script

Usage:
  sudo bash install.sh              Run the full ISO build (requires root, apt, 30GB disk)
  bash install.sh --dry-run         Preview every check, command, and generated file safely
  bash install.sh -n                Short alias for --dry-run
  bash install.sh --help            Show this help message

Environment variables:
  PASCALE_DRY_RUN=1                 Same as passing --dry-run

Note:
  This is an independent, unofficial fan project (GPLv2) and is NOT affiliated
  with, endorsed by, or representing Pascale Machaalani.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --dry-run|-n)
      DRY_RUN=1
      ;;
    -h|--help)
      print_usage
      exit 0
      ;;
    *)
      printf "Unknown option: %s\n\n" "$arg" >&2
      print_usage >&2
      exit 1
      ;;
  esac
done

case "$DRY_RUN" in
  1|true|TRUE|yes|YES) DRY_RUN=1 ;;
  0|false|FALSE|no|NO|"") DRY_RUN=0 ;;
  *)
    printf "Invalid PASCALE_DRY_RUN value: %s (expected 0 or 1)\n" "$DRY_RUN" >&2
    exit 1
    ;;
esac

if [ -t 1 ]; then
  RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
  BLUE='\033[0;34m'; MAGENTA='\033[0;35m'; CYAN='\033[0;36m'
  BOLD='\033[1m'; NC='\033[0m'
else
  RED=''; GREEN=''; YELLOW=''; BLUE=''; MAGENTA=''; CYAN=''; BOLD=''; NC=''
fi

PROJECT_DIR="/opt/pascale-linux-build"
BUILD_LOG="/tmp/pascale-build.log"
REPO_URL="https://github.com/PascaleMachaalaniFanPage/pascale_machaalani_linux"
DRY_RUN_WARNINGS=0

info() { printf "${CYAN}[INFO]${NC} %s\n" "$*"; }
ok()   { printf "${GREEN}[OK]${NC} %s\n" "$*"; }
warn() {
  DRY_RUN_WARNINGS=$((DRY_RUN_WARNINGS + 1))
  printf "${YELLOW}[WARN]${NC} %s\n" "$*"
}
fail_or_warn() {
  if [ "$DRY_RUN" = "1" ]; then
    DRY_RUN_WARNINGS=$((DRY_RUN_WARNINGS + 1))
    printf "${CYAN}[DRY-RUN]${NC}${YELLOW}[WARN]${NC} %s\n" "$*"
  else
    printf "${RED}[ERROR]${NC} %s\n" "$*" >&2
    exit 1
  fi
}

run_cmd() {
  if [ "$DRY_RUN" = "1" ]; then
    printf "${CYAN}[DRY-RUN] Would run:${NC} %s\n" "$*"
  else
    "$@"
  fi
}

write_file() {
  local dest="$1"
  local content
  content="$(cat)"
  if [ "$DRY_RUN" = "1" ]; then
    local lines
    lines=$(printf "%s\n" "$content" | wc -l)
    printf "${CYAN}[DRY-RUN] Would write:${NC} %s (%s lines)\n" "$dest" "$lines"
  else
    mkdir -p "$(dirname "$dest")"
    printf "%s\n" "$content" > "$dest"
  fi
}

if [ "$DRY_RUN" = "0" ] && [ -t 1 ]; then
  clear || true
fi

printf "${MAGENTA}${BOLD}\n"
printf "  +------------------------------------------------------+\n"
printf "  |           PASCALE LINUX — باسكال لينكس               |\n"
printf "  |      Debian 13 Trixie · GNOME · GPLv2 Open Source    |\n"
printf "  |   Unofficial Fan Project (Not Affiliated w/ Artist)  |\n"
printf "  +------------------------------------------------------+\n"
printf "${NC}\n"

if [ "$DRY_RUN" = "1" ]; then
  printf "${CYAN}${BOLD}[DRY-RUN] Preview mode enabled — zero files, packages, or directories will be modified.${NC}\n\n"
fi

# ────────────────────────────────────────────────────────────────────────────
# [1/6] Environment, Architecture & Privilege Check
# ────────────────────────────────────────────────────────────────────────────
printf "${BOLD}[1/6] Checking environment and architecture...${NC}\n"

OS_TYPE=$(uname -s)
ARCH_TYPE=$(uname -m)

IS_ANDROID=false
if [ -f /system/bin/app_process ] || [ -n "${TERMUX_VERSION:-}" ]; then
  IS_ANDROID=true
fi

IS_WSL=false
if grep -qi "microsoft" /proc/version 2>/dev/null; then
  IS_WSL=true
fi

if [[ "$OS_TYPE" == "Darwin" ]]; then
  fail_or_warn "macOS detected. A Linux environment (or Docker/VM) is required for live-build."
elif [[ "$IS_ANDROID" == "true" ]]; then
  fail_or_warn "Android/Termux detected. A standard Debian/Ubuntu Linux host is required."
elif [[ "$IS_WSL" == "true" ]]; then
  ok "WSL (Windows Subsystem for Linux) detected."
elif [[ "$OS_TYPE" == *"MINGW"* ]] || [[ "$OS_TYPE" == *"MSYS"* ]] || [[ "$OS_TYPE" == *"CYGWIN"* ]]; then
  fail_or_warn "Windows shell detected. Use WSL2 or a native Linux environment."
else
  ok "Host OS: ${OS_TYPE}"
fi

LB_FLAVOUR="amd64"
KERNEL_PKG="linux-image-amd64"

if [[ "$ARCH_TYPE" == *"armv7"* ]] || [[ "$ARCH_TYPE" == "armeabi-v7a" ]]; then
  fail_or_warn "ARMv7 (32-bit) detected. 64-bit x86_64 or arm64 is required."
elif [[ "$ARCH_TYPE" == "x86_64" ]]; then
  LB_FLAVOUR="amd64"
  KERNEL_PKG="linux-image-amd64"
  ok "Supported 64-bit architecture: x86_64 (Debian flavour: amd64)."
elif [[ "$ARCH_TYPE" == "aarch64" ]] || [[ "$ARCH_TYPE" == "arm64" ]]; then
  LB_FLAVOUR="arm64"
  KERNEL_PKG="linux-image-arm64"
  ok "Supported 64-bit architecture: ${ARCH_TYPE} (Debian flavour: arm64)."
else
  fail_or_warn "Unsupported architecture: ${ARCH_TYPE}. Defaulting dry-run preview to amd64."
fi

if [ "$(id -u)" -ne 0 ]; then
  if [ "$DRY_RUN" = "1" ]; then
    info "Running without root (allowed in --dry-run; real build requires sudo)."
  else
    printf "${RED}[ERROR] Root privileges required. Run with sudo.${NC}\n" >&2
    exit 1
  fi
else
  ok "Root privileges confirmed."
fi

# ────────────────────────────────────────────────────────────────────────────
# [2/6] System Requirements Check
# ────────────────────────────────────────────────────────────────────────────
printf "\n${BOLD}[2/6] Checking system requirements...${NC}\n"

if command -v apt-get &>/dev/null; then
  ok "Debian/Ubuntu package manager (apt-get) found."
else
  fail_or_warn "apt-get not found. Real build requires a Debian-based host."
fi

if [ "$DRY_RUN" = "1" ]; then
  info "Skipping live network ping to deb.debian.org in --dry-run mode."
else
  if ping -c1 deb.debian.org &>/dev/null; then
    ok "Reachable: deb.debian.org"
  else
    printf "${RED}[ERROR] Unable to reach deb.debian.org. Check your internet connection.${NC}\n" >&2
    exit 1
  fi
fi

AVAIL=$(df -BG / 2>/dev/null | awk 'NR==2{gsub("G",""); print $4}' || echo "0")
if [ "${AVAIL:-0}" -ge 30 ]; then
  ok "Available disk space on /: ${AVAIL}GB (30GB+ required)."
else
  fail_or_warn "Available disk space on / is ${AVAIL}GB (30GB+ required for a full build)."
fi

RAM=$(grep MemTotal /proc/meminfo 2>/dev/null | awk '{print int($2/1024/1024)}' || echo "0")
if [ "${RAM:-0}" -ge 2 ]; then
  ok "Detected RAM: ${RAM}GB."
else
  warn "Detected RAM is under 2GB (${RAM}GB) — build may be slow (4GB+ recommended)."
fi

# ────────────────────────────────────────────────────────────────────────────
# [3/6] Install Build Tools
# ────────────────────────────────────────────────────────────────────────────
printf "\n${BOLD}[3/6] Installing live-build toolchain...${NC}\n"

BUILD_PACKAGES=(
  live-build
  debootstrap
  squashfs-tools
  live-boot
  live-config
  live-config-systemd
  xorriso
  isolinux
  syslinux-common
  syslinux-utils
  curl
  wget
  cpio
  rsync
)

run_cmd apt-get update -qq
run_cmd apt-get install -y "${BUILD_PACKAGES[@]}"

if [ "$DRY_RUN" = "0" ]; then
  ok "Build tools installed."
fi

# ────────────────────────────────────────────────────────────────────────────
# [4/6] Configure live-build Project (Debian 13 Trixie)
# ────────────────────────────────────────────────────────────────────────────
printf "\n${BOLD}[4/6] Configuring live-build project (Debian 13 Trixie)...${NC}\n"

run_cmd mkdir -p "${PROJECT_DIR}"
if [ "$DRY_RUN" = "1" ]; then
  printf "${CYAN}[DRY-RUN] Would run:${NC} cd %s\n" "${PROJECT_DIR}"
else
  cd "${PROJECT_DIR}"
fi
info "Target build directory: ${PROJECT_DIR}"

if [ -d "${PROJECT_DIR}/.build" ]; then
  run_cmd lb clean --all
elif [ "$DRY_RUN" = "1" ]; then
  info "No existing ${PROJECT_DIR}/.build directory detected (lb clean --all would run if present)."
fi

LB_CONFIG_ARGS=(
  --mode                    "debian"
  --distribution            "trixie"
  --parent-mirror-bootstrap "https://deb.debian.org/debian/"
  --parent-mirror-chroot    "https://deb.debian.org/debian/"
  --parent-mirror-binary    "https://deb.debian.org/debian/"
  --mirror-bootstrap        "https://deb.debian.org/debian/"
  --mirror-chroot           "https://deb.debian.org/debian/"
  --mirror-binary           "https://deb.debian.org/debian/"
  --mirror-debian-installer "https://deb.debian.org/debian/"
  --security                false
  --backports               false
  --architectures           "${LB_FLAVOUR}"
  --archive-areas           "main contrib non-free non-free-firmware"
  --debian-installer        false
  --initramfs               "live-boot"
  --initsystem              "systemd"
  --cache                   true
  --cache-packages          true
  --cache-stages            "bootstrap chroot"
  --cache-indices           false
  --bootappend-live         "boot=live components locales=en_US.UTF-8 keyboard-layouts=us,ara username=pascale user-fullname=Pascale"
  --iso-volume              "Pascale Linux 1.0"
  --iso-publisher           "Pascale Linux Fan Project"
  --iso-application         "Pascale Linux 1.0 — Debian 13 Trixie"
  --binary-images           "iso"
  --bootloader              "grub-pc"
  --win32-loader            false
  --linux-packages          "linux-image"
  --linux-flavours          "${LB_FLAVOUR}"
)

run_cmd lb config "${LB_CONFIG_ARGS[@]}"

# ──── Package list ──────────────────────────────────────────────────────────
run_cmd mkdir -p "${PROJECT_DIR}/config/package-lists"
write_file "${PROJECT_DIR}/config/package-lists/pascale-desktop.list.chroot" << PKGLIST
# ============================================================================
# Pascale Linux — Desktop Package List (Debian 13 Trixie · GNOME)
# Unofficial fan-made distribution (GPLv2)
# ============================================================================

# GNOME desktop environment
task-gnome-desktop
${KERNEL_PKG}
gnome-shell
gnome-session
gnome-terminal
gnome-control-center
gnome-system-monitor
gnome-disk-utility
gnome-calculator
gnome-calendar
gnome-clocks
nautilus
eog

# Graphical installer
calamares
calamares-settings-debian

# Native .deb browser (no Snap)
firefox-esr

# Productivity
libreoffice
libreoffice-l10n-ar

# Multimedia
vlc
rhythmbox
totem

# Fonts (Latin + Arabic)
fonts-ubuntu
fonts-ubuntu-console
fonts-noto-core
fonts-arabeyes
fonts-farsiweb

# Networking
network-manager
network-manager-gnome

# Utilities
curl
wget
git
htop
fastfetch
bash-completion
command-not-found
syslinux-utils
PKGLIST

# ──── GNOME dark defaults & font hook ───────────────────────────────────────
run_cmd mkdir -p "${PROJECT_DIR}/config/hooks/normal"
write_file "${PROJECT_DIR}/config/hooks/normal/0099-pascale-defaults.hook.chroot" << 'HOOKEOF'
#!/bin/bash
# Pascale Linux — Apply GNOME dark defaults and system fonts via dconf

mkdir -p /etc/dconf/profile
cat > /etc/dconf/profile/user << 'PROFILEEOF'
user-db:user
system-db:local
PROFILEEOF

mkdir -p /etc/dconf/db/local.d
cat > /etc/dconf/db/local.d/00-pascale << 'DCONFEOF'
[org/gnome/desktop/interface]
color-scheme='prefer-dark'
font-name='Ubuntu 11'
document-font-name='Ubuntu 11'
monospace-font-name='Ubuntu Mono 13'
clock-show-date=true
clock-show-weekday=true

[org/gnome/desktop/wm/preferences]
button-layout='appmenu:minimize,maximize,close'
titlebar-font='Ubuntu Bold 11'
DCONFEOF

dconf update 2>/dev/null || true
echo "[OK] Pascale Linux GNOME defaults applied (Ubuntu + Ubuntu Mono)."
HOOKEOF

run_cmd chmod +x "${PROJECT_DIR}/config/hooks/normal/0099-pascale-defaults.hook.chroot"

# ──── Distribution identity files ───────────────────────────────────────────
run_cmd mkdir -p "${PROJECT_DIR}/config/includes.chroot/etc"
write_file "${PROJECT_DIR}/config/includes.chroot/etc/os-release" << OSREL
PRETTY_NAME="Pascale Linux 1.0 (Machaalani)"
NAME="Pascale Linux"
VERSION_ID="1.0"
VERSION="1.0 (Machaalani)"
VERSION_CODENAME=machaalani
ID=pascale
ID_LIKE=debian
HOME_URL="${REPO_URL}"
SUPPORT_URL="${REPO_URL}/issues"
BUG_REPORT_URL="${REPO_URL}/issues"
LOGO=pascale-linux-logo
OSREL

write_file "${PROJECT_DIR}/config/includes.chroot/etc/pascale-release" << PLREL
PASCALE_LINUX_VERSION="1.0"
PASCALE_LINUX_CODENAME="Machaalani"
PASCALE_LINUX_BASE="Debian 13 Trixie"
PASCALE_LINUX_BUILD_DATE="2026"
PASCALE_LINUX_FONTS="Ubuntu, Ubuntu Mono, Noto, Arabeyes, FarsiWeb"
PASCALE_LINUX_HOMEPAGE="${REPO_URL}"
PASCALE_LINUX_DESCRIPTION="Unofficial fan-made Debian 13 distribution inspired by Pascale Machaalani"
PASCALE_LINUX_LICENSE="GPLv2 — Free & Open Source (No Snap)"
PLREL

if [ "$DRY_RUN" = "0" ]; then
  ok "live-build configuration, package list, GNOME hook, and release metadata are ready."
fi

# ────────────────────────────────────────────────────────────────────────────
# [5/6] Build ISO Image
# ────────────────────────────────────────────────────────────────────────────
printf "\n${BOLD}[5/6] Building Pascale Linux ISO...${NC}\n"

if [ "$DRY_RUN" = "1" ]; then
  printf "${CYAN}[DRY-RUN] Would run:${NC} lb build 2>&1 | tee %s\n" "${BUILD_LOG}"
  info "Real build typically takes 15–60 minutes depending on connection and CPU speed."
else
  info "This step typically takes 15–60 minutes depending on connection and CPU speed."
  if lb build 2>&1 | tee "${BUILD_LOG}"; then
    ok "ISO build completed."
  else
    printf "${RED}[ERROR] Build failed — inspect: %s${NC}\n" "${BUILD_LOG}" >&2
    exit 1
  fi
fi

# ────────────────────────────────────────────────────────────────────────────
# [6/6] Build Summary
# ────────────────────────────────────────────────────────────────────────────
printf "\n${BOLD}[6/6] Summary${NC}\n"

if [ "$DRY_RUN" = "1" ]; then
  printf "\n${GREEN}${BOLD}[DRY-RUN COMPLETE] Zero changes were made to your system.${NC}\n"
  printf "  Target directory (not created) : %s\n" "${PROJECT_DIR}"
  printf "  Target architecture / flavour  : %s (%s)\n" "${ARCH_TYPE}" "${LB_FLAVOUR}"
  printf "  Kernel package                 : %s\n" "${KERNEL_PKG}"
  printf "  Font packages                  : fonts-ubuntu, fonts-ubuntu-console, fonts-noto-core, fonts-arabeyes, fonts-farsiweb\n"
  printf "  Dry-run warnings noted         : %d\n" "${DRY_RUN_WARNINGS}"
  printf "\n  To execute the real build on a Debian/Ubuntu host with 30GB+ free disk:\n"
  if [ "$0" = "bash" ] || [ "$0" = "-bash" ] || [ "$0" = "sh" ]; then
    printf "  ${BLUE}curl -fSsL https://www.pascalemachaalanifans.com/install.sh | sudo bash${NC}\n\n"
  else
    printf "  ${BLUE}sudo bash %s${NC}\n\n" "$0"
  fi
  exit 0
fi

ISO_FILE=$(find "${PROJECT_DIR}" -maxdepth 1 -name "*.iso" 2>/dev/null | head -1 || true)

if [ -n "${ISO_FILE}" ]; then
  ISO_SIZE=$(du -h "${ISO_FILE}" | cut -f1)
  ISO_MD5=$(md5sum "${ISO_FILE}" | cut -d' ' -f1)

  printf "\n${GREEN}${BOLD}Pascale Linux 1.0 ISO is ready!${NC}\n"
  printf "  ISO file : %s\n" "${ISO_FILE}"
  printf "  Size     : %s\n" "${ISO_SIZE}"
  printf "  MD5      : %s\n" "${ISO_MD5}"
  printf "  Fonts    : Ubuntu, Ubuntu Mono, Noto, Arabeyes, FarsiWeb\n\n"

  printf "  Test with QEMU:\n"
  printf "  ${BLUE}qemu-system-x86_64 -cdrom %s -m 4G -enable-kvm -vga virtio${NC}\n\n" "${ISO_FILE}"
  printf "  Write to USB:\n"
  printf "  ${BLUE}sudo dd if=%s of=/dev/sdX bs=4M status=progress${NC}\n\n" "${ISO_FILE}"
else
  warn "No ISO file found in ${PROJECT_DIR}."
fi

printf "${MAGENTA}  Pascale Linux — Independent unofficial fan project (GPLv2).${NC}\n"
printf "${MAGENTA}  Not affiliated with, endorsed by, or representing Pascale Machaalani.${NC}\n\n"
