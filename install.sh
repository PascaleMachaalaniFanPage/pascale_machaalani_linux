#!/usr/bin/env bash
# ============================================================
#  Pascale Linux Builder
#  Built on Debian 13 Trixie — Dedicated to Pascale Machaalani
#  License: GPLv2 — Free & Open Source Forever
# ============================================================

set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; MAGENTA='\033[0;35m'; CYAN='\033[0;36m'
BOLD='\033[1m'; NC='\033[0m'

clear
printf "${MAGENTA}${BOLD}\n"
printf "  ╔══════════════════════════════════════════════════╗\n"
printf "  ║        PASCALE LINUX — باسكال لينكس             ║\n"
printf "  ║   Built on Debian 13 Trixie · GPLv2 Free        ║\n"
printf "  ╚══════════════════════════════════════════════════╝\n"
printf "${NC}\n"

# ─────────────────────────────────────────────────────────────
# [1] Environment & Architecture check
# ─────────────────────────────────────────────────────────────
printf "${BOLD}[1/7] Checking environment and architecture...${NC}\n"
OS_TYPE=$(uname -s)
ARCH_TYPE=$(uname -m)
IS_ANDROID=false
if [ -f /system/bin/app_process ] || [ -n "${TERMUX_VERSION:-}" ]; then
    IS_ANDROID=true
fi

# Detection for unsupported environments
IS_WSL=false
if grep -qi "microsoft" /proc/version 2>/dev/null; then
    IS_WSL=true
fi

if [[ "$OS_TYPE" == "Darwin" ]]; then
    printf "${RED}[ERROR] macOS detected. Pascale Linux requires a Linux environment.${NC}\n"
    exit 1
elif [[ "$IS_ANDROID" == "true" ]]; then
    printf "${RED}[ERROR] Android/Termux detected. Pascale Linux requires a standard Linux environment.${NC}\n"
    exit 1
elif [[ "$IS_WSL" == "true" ]]; then
    printf "${GREEN}[OK] WSL (Windows Subsystem for Linux) detected and supported.${NC}\n"
elif [[ "$OS_TYPE" == *"MINGW"* ]] || [[ "$OS_TYPE" == *"MSYS"* ]] || [[ "$OS_TYPE" == *"CYGWIN"* ]]; then
    printf "${RED}[ERROR] Windows environment detected (PowerShell/CMD/Git Bash). Pascale Linux requires a native Linux environment or WSL.${NC}\n"
    exit 1
fi

# Detection for unsupported architectures
if [[ "$ARCH_TYPE" == *"armv7"* ]] || [[ "$ARCH_TYPE" == "armeabi-v7a" ]]; then
    printf "${RED}[ERROR] Architecture armeabi-v7a (ARMv7) detected. 64-bit (x86_64 or arm64) is required.${NC}\n"
    exit 1
fi

# Set architecture-specific variables
if [[ "$ARCH_TYPE" == "x86_64" ]]; then
    LB_FLAVOUR="amd64"
    KERNEL_PKG="linux-image-amd64"
elif [[ "$ARCH_TYPE" == "aarch64" ]] || [[ "$ARCH_TYPE" == "arm64" ]]; then
    LB_FLAVOUR="arm64"
    KERNEL_PKG="linux-image-arm64"
else
    printf "${RED}[ERROR] Unsupported architecture: %s. 64-bit (x86_64 or arm64) is required.${NC}\n" "$ARCH_TYPE"
    exit 1
fi

printf "${GREEN}[OK] Supported 64-bit architecture detected: %s.${NC}\n" "$ARCH_TYPE"

# ─────────────────────────────────────────────────────────────
# [2] Root check
# ─────────────────────────────────────────────────────────────
if [ "$(id -u)" -ne 0 ]; then
    printf "${RED}[ERROR] Root privileges required. Run: sudo bash %s${NC}\n" "$0"
    exit 1
fi
printf "${GREEN}[OK] Root privileges confirmed.${NC}\n"

# ─────────────────────────────────────────────────────────────
# [3] System requirements check
# ─────────────────────────────────────────────────────────────
printf "\n${BOLD}[2/7] Checking system requirements...${NC}\n"

command -v apt-get &>/dev/null || {
    printf "${RED}[ERROR] Requires a Debian-based system (apt).${NC}\n"; exit 1; }
printf "${GREEN}[OK] Debian/Ubuntu system detected.${NC}\n"

ping -c1 deb.debian.org &>/dev/null || {
    printf "${RED}[ERROR] No internet connection.${NC}\n"; exit 1; }
printf "${GREEN}[OK] Internet connection available.${NC}\n"

AVAIL=$(df -BG / | awk 'NR==2{gsub("G",""); print $4}')
[ "${AVAIL:-0}" -ge 30 ] || {
    printf "${RED}[ERROR] Disk space %sGB < 30GB required.${NC}\n" "$AVAIL"; exit 1; }
printf "${GREEN}[OK] Disk space: %sGB (sufficient).${NC}\n" "$AVAIL"

RAM=$(grep MemTotal /proc/meminfo | awk '{print int($2/1024/1024)}')
[ "${RAM:-0}" -ge 2 ] \
    && printf "${GREEN}[OK] RAM: %sGB.${NC}\n" "$RAM" \
    || printf "${YELLOW}[WARN] RAM less than 2GB — build may be slow.${NC}\n"

# ─────────────────────────────────────────────────────────────
# [4] Install build tools
# ─────────────────────────────────────────────────────────────
printf "\n${BOLD}[3/7] Installing build tools...${NC}\n"

apt-get update -qq
apt-get install -y \
    live-build debootstrap squashfs-tools live-boot \
    live-config live-config-systemd \
    xorriso isolinux syslinux-common syslinux-utils \
    curl wget cpio rsync

printf "${GREEN}[OK] Build tools installed successfully.${NC}\n"

# ─────────────────────────────────────────────────────────────
# [5] Download Pascale Machaalani wallpapers
# ─────────────────────────────────────────────────────────────
printf "\n${BOLD}[4/7] Downloading Pascale Machaalani wallpapers...${NC}\n"

PROJECT_DIR="/opt/pascale-linux-build"
mkdir -p "${PROJECT_DIR}"
cd "${PROJECT_DIR}"
printf "${CYAN}[INFO] Build directory: %s${NC}\n" "${PROJECT_DIR}"

# Clean previous build configuration if exists
if [ -d .build ]; then
    lb clean --all
fi

WALLPAPER_DIR="config/includes.chroot/usr/share/backgrounds/pascale"
mkdir -p "${WALLPAPER_DIR}"

# All 14 wallpapers — stored WITHOUT extensions (as requested)
declare -A WALLPAPERS=(
    ["pascale_2019"]="https://pascale-machaalani-images-mi4874270.pages.dev/pascalemachalani2019.jpg"
    ["pascale_2021"]="https://pascale-machaalani-images-mi4874270.pages.dev/pascalemachalani2021.jpg"
    ["pascale_2022"]="https://pascale-machaalani-images-mi4874270.pages.dev/pascalemachalani2022.webp"
    ["pascale_2023"]="https://pascale-machaalani-images-mi4874270.pages.dev/pascalemachalani2023.jpeg"
    ["pascale_2024"]="https://pascale-machaalani-images-mi4874270.pages.dev/pascalemachalani2024.jpeg"
    ["pascale_2025"]="https://pascale-machaalani-images-mi4874270.pages.dev/pascalemachalani2025.jpeg"
    ["pascale_2022_2"]="https://pascale-machaalani-image-2022-mi4874270.pages.dev/pascalemachalani2022_2.jpeg"
    ["pascale_2023_2"]="https://pascale-machaalani-images-mi4874270-4.pages.dev/pascalemachalani2023_2.jpg"
    ["pascale_2024_2"]="https://pascale-machaalani-images-mi4874270-4.pages.dev/pascalemachalani2024_2.jpg"
    ["pascale_2024_3"]="https://pascale-machaalani-image-2024-mi4874.pages.dev/pascalemachalani2024_3.jpg"
    ["pascale_2025_2"]="https://pascale-machaalani-image-2025-mi4874270.pages.dev/pascalemachalani2025_2.jpg"
    ["pascale_2025_3"]="https://pascale-machaalani-image-2025-2-mi4874.pages.dev/pascalemachalani2025_3.jpg"
    ["pascale_2025_4"]="https://pascale-machaalani-image-2025-3-mi4874.pages.dev/pascalemachalani2025_4.jpg"
    ["pascale_2026"]="https://pascale-machaalani-images-mi4874270-5.pages.dev/pascalemachalani2026.jpg"
)

DOWNLOADED=0
FAILED=0
FIRST_WALLPAPER=""

for FILENAME in "${!WALLPAPERS[@]}"; do
    URL="${WALLPAPERS[$FILENAME]}"
    DEST="${WALLPAPER_DIR}/${FILENAME}"   # No extension!
    printf "${CYAN}  Downloading %s ...${NC}\n" "${FILENAME}"

    if curl -fsSL \
            --retry 3 --retry-delay 2 \
            --connect-timeout 30 --max-time 120 \
            -A "Mozilla/5.0 (X11; Linux x86_64) Pascale-Linux-Builder/1.0" \
            -o "${DEST}" \
            "${URL}" 2>/dev/null; then
        FSIZE=$(wc -c < "${DEST}")
        printf "${GREEN}  [OK] %s — %s bytes (no extension)${NC}\n" "${FILENAME}" "${FSIZE}"
        DOWNLOADED=$((DOWNLOADED + 1))
        # Use pascale_2026 as default wallpaper, fallback to first downloaded
        if [ "${FILENAME}" = "pascale_2026" ] || [ -z "${FIRST_WALLPAPER}" ]; then
            FIRST_WALLPAPER="${DEST}"
        fi
    else
        printf "${YELLOW}  [WARN] Failed to download %s — skipping.${NC}\n" "${FILENAME}"
        FAILED=$((FAILED + 1))
    fi
done

printf "\n${GREEN}[OK] Wallpapers: %s downloaded, %s failed.${NC}\n" "${DOWNLOADED}" "${FAILED}"

# Fallback: if no wallpaper downloaded, create SVG placeholder
if [ "${DOWNLOADED}" -eq 0 ]; then
    printf "${YELLOW}[WARN] No wallpapers downloaded. Creating SVG fallback...${NC}\n"
    FIRST_WALLPAPER="${WALLPAPER_DIR}/pascale_fallback"
    cat > "${FIRST_WALLPAPER}" << 'SVGEOF'
<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080">
  <defs>
    <radialGradient id="bg" cx="50%" cy="45%" r="75%">
      <stop offset="0%" stop-color="#3d0015"/>
      <stop offset="100%" stop-color="#080006"/>
    </radialGradient>
    <radialGradient id="glow" cx="50%" cy="42%" r="38%">
      <stop offset="0%" stop-color="#c8102e" stop-opacity="0.25"/>
      <stop offset="100%" stop-color="transparent"/>
    </radialGradient>
  </defs>
  <rect width="1920" height="1080" fill="url(#bg)"/>
  <rect width="1920" height="1080" fill="url(#glow)"/>
  <circle cx="180"  cy="120" r="1.5" fill="white" opacity="0.7"/>
  <circle cx="680"  cy="190" r="2"   fill="white" opacity="0.8"/>
  <circle cx="1420" cy="150" r="1"   fill="white" opacity="0.5"/>
  <circle cx="1720" cy="85"  r="2"   fill="white" opacity="0.8"/>
  <text x="960" y="490"
        font-family="Georgia,Times New Roman,serif"
        font-size="112" font-style="italic"
        fill="#c8102e" text-anchor="middle"
        letter-spacing="6" opacity="0.95">Pascale</text>
  <text x="960" y="595"
        font-family="Arial,sans-serif" font-size="52" font-weight="300"
        fill="white" text-anchor="middle" letter-spacing="18" opacity="0.65">LINUX</text>
  <text x="960" y="710" font-family="serif" font-size="70"
        fill="#2d7a2d" text-anchor="middle" opacity="0.75">🌲</text>
  <text x="960" y="820" font-family="Arial,sans-serif" font-size="20"
        fill="white" text-anchor="middle" letter-spacing="3" opacity="0.30">
    Built on Debian 13 Trixie — Licensed under GPLv2</text>
</svg>
SVGEOF
    printf "${GREEN}[OK] SVG fallback wallpaper created.${NC}\n"
fi

DEFAULT_WALLPAPER="${FIRST_WALLPAPER}"
printf "${CYAN}[INFO] Default wallpaper set to: %s${NC}\n" "$(basename "${DEFAULT_WALLPAPER}")"

# ─────────────────────────────────────────────────────────────
# [6] Configure live-build project
# ─────────────────────────────────────────────────────────────
printf "\n${BOLD}[5/7] Configuring live-build project (Debian 13 Trixie)...${NC}\n"

lb config \
    --mode                    "debian" \
    --distribution            "trixie" \
    --parent-mirror-bootstrap  "https://deb.debian.org/debian/" \
    --parent-mirror-chroot     "https://deb.debian.org/debian/" \
    --parent-mirror-binary     "https://deb.debian.org/debian/" \
    --mirror-bootstrap        "https://deb.debian.org/debian/" \
    --mirror-chroot           "https://deb.debian.org/debian/" \
    --mirror-binary           "https://deb.debian.org/debian/" \
    --mirror-debian-installer "https://deb.debian.org/debian/" \
    --security                false \
    --backports               false \
    --architectures           "${LB_FLAVOUR}" \
    --archive-areas           "main contrib non-free non-free-firmware" \
    --debian-installer        false \
    --initramfs               "live-boot" \
    --initsystem              "systemd" \
    --cache                   true \
    --cache-packages          true \
    --cache-stages            "bootstrap chroot" \
    --cache-indices           false \
    --bootappend-live         "boot=live components locales=en_US.UTF-8 keyboard-layouts=us,ara username=pascale user-fullname=Pascale" \
    --iso-volume              "Pascale Linux 1.0" \
    --iso-publisher           "Pascale Linux Project" \
    --iso-application         "Pascale Linux 1.0 — Built on Debian 13 Trixie" \
    --binary-images           "iso" \
    --bootloader              "syslinux" \
    --win32-loader            false \
    --linux-packages          "linux-image" \
    --linux-flavours          "${LB_FLAVOUR}"

printf "${GREEN}[OK] live-build configured on Debian 13 Trixie.${NC}\n"

# ──── Package list ────────────────────────────────────────────
mkdir -p config/package-lists
cat > config/package-lists/pascale-desktop.list.chroot << PKGLIST
# ============================================================
# Pascale Linux — Package List
# Desktop: GNOME
# ============================================================

# GNOME Desktop Environment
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

# Browser as real .deb package — NO Snap here!
firefox-esr

# Productivity
libreoffice
libreoffice-l10n-ar

# Multimedia
vlc
rhythmbox
totem

# Ubuntu & Ubuntu Mono fonts (Latin)
fonts-ubuntu
fonts-ubuntu-console

# Arabic fonts
fonts-noto-core
fonts-arabeyes
fonts-farsiweb

# Network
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

printf "${GREEN}[OK] Package list ready (includes Ubuntu & Ubuntu Mono fonts).${NC}\n"

# ──── GNOME wallpaper & settings hook ─────────────────────────
mkdir -p config/hooks/normal
cat > config/hooks/normal/0099-pascale-wallpaper.hook.chroot << HOOKEOF
#!/bin/bash
# ============================================================
# Pascale Linux — Apply wallpapers & GNOME defaults
# ============================================================

WALLPAPER_DIR="/usr/share/backgrounds/pascale"
DEFAULT_WALLPAPER="${DEFAULT_WALLPAPER##*/}"  # filename only
DEFAULT_WALLPAPER_PATH="\${WALLPAPER_DIR}/\${DEFAULT_WALLPAPER}"

# Build GNOME wallpaper XML listing all downloaded wallpapers
mkdir -p /usr/share/gnome-background-properties
XMLFILE="/usr/share/gnome-background-properties/pascale.xml"

echo '<?xml version="1.0" encoding="UTF-8"?>' > "\${XMLFILE}"
echo '<!DOCTYPE wallpapers SYSTEM "gnome-wp-list.dtd">' >> "\${XMLFILE}"
echo '<wallpapers>' >> "\${XMLFILE}"


for WP in "\${WALLPAPER_DIR}"/*; do
    WPNAME=\$(basename "\${WP}")
    LABEL=\$(echo "\${WPNAME}" | sed 's/pascale_/Pascale /g; s/_/ /g')
    cat >> "\${XMLFILE}" << ENTRY
  <wallpaper deleted="false">
    <name>Pascale Linux — \${LABEL}</name>
    <filename>\${WP}</filename>
    <options>zoom</options>
    <pcolor>#1a0a1a</pcolor>
    <scolor>#1a0a1a</scolor>
  </wallpaper>
ENTRY
done

echo '</wallpapers>' >> "\${XMLFILE}"

# Apply default wallpaper and GNOME settings via dconf
mkdir -p /etc/dconf/profile
cat > /etc/dconf/profile/user << PROFILEEOF
user-db:user
system-db:local
PROFILEEOF

mkdir -p /etc/dconf/db/local.d
cat > /etc/dconf/db/local.d/00-pascale << DCONFEOF

[org/gnome/desktop/background]
picture-uri='file://\${DEFAULT_WALLPAPER_PATH}'
picture-uri-dark='file://\${DEFAULT_WALLPAPER_PATH}'
picture-options='zoom'
primary-color='#1a0a1a'

[org/gnome/desktop/screensaver]
picture-uri='file://\${DEFAULT_WALLPAPER_PATH}'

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
echo "[OK] Pascale Linux: all wallpapers registered, GNOME defaults applied."
echo "[OK] Default wallpaper: \${DEFAULT_WALLPAPER_PATH}"
echo "[OK] Fonts: Ubuntu (UI) + Ubuntu Mono (terminal)"
HOOKEOF

chmod +x config/hooks/normal/0099-pascale-wallpaper.hook.chroot

# ──── os-release ──────────────────────────────────────────────
mkdir -p config/includes.chroot/etc
cat > config/includes.chroot/etc/os-release << 'OSREL'
PRETTY_NAME="Pascale Linux 1.0 (Machaalani)"
NAME="Pascale Linux"
VERSION_ID="1.0"
VERSION="1.0 (Machaalani)"
VERSION_CODENAME=machaalani
ID=pascale
ID_LIKE=debian
HOME_URL="https://github.com/mi4874270/pascale_machaalani_linux"
SUPPORT_URL="https://github.com/mi4874270/pascale_machaalani_linux/issues"
BUG_REPORT_URL="https://github.com/mi4874270/pascale_machaalani_linux/issues"
LOGO=pascale-linux-logo
OSREL

cat > config/includes.chroot/etc/pascale-release << 'PLREL'
PASCALE_LINUX_VERSION="1.0"
PASCALE_LINUX_CODENAME="Machaalani"
PASCALE_LINUX_BASE="Debian 13 Trixie"
PASCALE_LINUX_BUILD_DATE="2026"
PASCALE_LINUX_WALLPAPERS="14"
PASCALE_LINUX_FONTS="Ubuntu + Ubuntu Mono (Latin)"
PASCALE_LINUX_HOMEPAGE="https://github.com/mi4874270/pascale_machaalani_linux"
PASCALE_LINUX_DESCRIPTION="A Linux distro dedicated to Lebanese artist Pascale Machaalani"
PASCALE_LINUX_LICENSE="GPLv2 — Free & Open Source Forever — No Snap, No closed servers!"
PLREL

printf "${GREEN}[OK] Distro identity files and hook ready.${NC}\n"

# ─────────────────────────────────────────────────────────────
# [7] Build ISO
# ─────────────────────────────────────────────────────────────
printf "\n${BOLD}[6/7] Building Pascale Linux ISO...${NC}\n"
printf "${YELLOW}[INFO] This step may take 15–60 minutes depending on your internet speed.${NC}\n\n"

if lb build 2>&1 | tee /tmp/pascale-build.log; then
    printf "\n${GREEN}${BOLD}[OK] Build completed successfully!${NC}\n"
else
    printf "\n${RED}[ERROR] Build failed — check: /tmp/pascale-build.log${NC}\n"
    exit 1
fi

# ─────────────────────────────────────────────────────────────
# [8] Final output
# ─────────────────────────────────────────────────────────────
printf "\n${BOLD}[7/7] Build results...${NC}\n"


ISO_FILE=$(find "${PROJECT_DIR}" -maxdepth 1 -name "*.iso" 2>/dev/null | head -1)

if [ -n "${ISO_FILE}" ]; then
    ISO_SIZE=$(du -h "${ISO_FILE}" | cut -f1)
    ISO_MD5=$(md5sum "${ISO_FILE}" | cut -d' ' -f1)

    printf "\n${GREEN}${BOLD}"
    printf "╔══════════════════════════════════════════════════════════╗\n"
    printf "║    ✅  Pascale Linux 1.0 is ready!                      ║\n"
    printf "╚══════════════════════════════════════════════════════════╝\n"
    printf "${NC}"
    printf "${CYAN}  ISO file  : %s${NC}\n"   "${ISO_FILE}"
    printf "${CYAN}  Size      : %s${NC}\n"   "${ISO_SIZE}"
    printf "${CYAN}  MD5       : %s${NC}\n"   "${ISO_MD5}"
    printf "${CYAN}  Wallpapers: 14 files (no extensions)${NC}\n"
    printf "${CYAN}  Fonts     : Ubuntu + Ubuntu Mono (Latin)${NC}\n\n"

    printf "${YELLOW}  🖥️  Test in a virtual machine (QEMU):${NC}\n"
    printf "${BLUE}  qemu-system-x86_64 -cdrom %s -m 4G -enable-kvm -vga virtio${NC}\n\n" "${ISO_FILE}"

    printf "${YELLOW}  💾  Burn to USB flash drive:${NC}\n"
    printf "${BLUE}  sudo dd if=%s of=/dev/sdX bs=4M status=progress${NC}\n" "${ISO_FILE}"
else
    printf "${YELLOW}[WARN] No ISO found in: %s${NC}\n" "${PROJECT_DIR}"
fi

printf "\n${MAGENTA}  🌹 Pascale Linux — Dedicated to Lebanese artist Pascale Machaalani${NC}\n"
printf "${GREEN}  🔓 GPLv2 — No Snap, No closed-source servers, No restrictions!${NC}\n\n"
