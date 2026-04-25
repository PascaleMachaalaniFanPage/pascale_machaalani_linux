# 🌹 Pascale Linux — باسكال لينكس

Pascale Linux is a custom Linux distribution built on **Debian 13 Trixie**, dedicated to the legendary Lebanese artist **Pascale Machaalani**. It features a refined GNOME desktop environment with a curated collection of 14 high-quality wallpapers spanning her career, custom branding, and a focus on simplicity and elegance.

## ✨ Features
- **Base:** Debian 13 Trixie (Stable-to-be).
- **Desktop:** GNOME (Customized with dark mode and Ubuntu fonts).
- **Branding:** Custom `os-release`, wallpapers, and system identity.
- **Arabic Support:** Full RTL support and pre-installed Arabic fonts.
- **Pure Experience:** No Snap, no closed-source servers, 100% GPLv2.
- **Wallpapers:** 14 exclusive backgrounds (2019–2026).

## 🛠️ Build Requirements
- A Debian-based system (Ubuntu/Debian/Mint).
- At least 30GB of free disk space.
- 2GB+ RAM (4GB+ recommended).
- Internet connection (to download ~2GB of packages and wallpapers).
- Root privileges.

## 🚀 How to Build

### 1. Automated Build
The project includes a unified build script `install.sh` that handles dependency installation, wallpaper fetching, and ISO generation.

```bash
sudo bash install.sh
```

### 2. Manual Build Steps
If you prefer to build manually, follow these steps:

1. **Install Build Tools:**
   ```bash
   sudo apt-get update
   sudo apt-get install live-build debootstrap squashfs-tools xorriso
   ```

2. **Configure:**
   The `index.sh` script sets up the `live-build` configuration in `/opt/pascale-linux-build`.

3. **Build ISO:**
   ```bash
   cd /opt/pascale-linux-build
   sudo lb build
   ```

## 💾 Test the ISO
You can test the generated ISO using QEMU:
```bash
qemu-system-x86_64 -cdrom /opt/pascale-linux-build/binary.iso -m 4G -enable-kvm -vga virtio
```

## 📜 License
Pascale Linux is licensed under the **GPLv2**. It is free and open-source forever.

---
*Dedicated to Pascale Machaalani — Built with love by the [Pascale Linux Project](https://github.com/mi4874270/pascale_machaalani_linux) (2026).*
