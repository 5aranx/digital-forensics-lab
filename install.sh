#!/usr/bin/env bash
set -euo pipefail

# Digital Forensics Lab — Dependency Installer
# Supports: Arch Linux (pacman), Debian/Ubuntu (apt), Fedora (dnf)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "[*] Digital Forensics Lab — Installing dependencies"
echo ""

# Detect WSL — redirect to PowerShell script
if grep -qi microsoft /proc/version 2>/dev/null; then
    echo "[*] WSL detected — use install.ps1 for native Windows tools or continue with Linux tools inside WSL."
    echo "    To install Windows-native tools, open PowerShell as Admin and run:"
    echo "    powershell.exe -ExecutionPolicy Bypass -File \"$(wslpath -w "$SCRIPT_DIR" 2>/dev/null || echo "$SCRIPT_DIR")\\install.ps1\""
    echo ""
    echo "    Continuing with Linux install for WSL environment..."
fi

detect_pkg_manager() {
    if command -v pacman &>/dev/null; then
        echo "pacman"
    elif command -v apt &>/dev/null; then
        echo "apt"
    elif command -v dnf &>/dev/null; then
        echo "dnf"
    else
        echo "unsupported"
    fi
}

install_arch() {
    echo "[*] Detected Arch Linux (pacman)"
    local pkgs=(
        file           # file type identification
        binwalk        # embedded file detection
        hexedit        # hex editor
        vim            # xxd hex dump tool
        perl-image-exiftool  # EXIF metadata extraction
        binutils       # strings
        coreutils      # base64, md5sum, dd
        grep           # pattern matching
    )

    # Check which packages are missing
    local missing=()
    for pkg in "${pkgs[@]}"; do
        if ! pacman -Qi "$pkg" &>/dev/null; then
            missing+=("$pkg")
        fi
    done

    if [ ${#missing[@]} -eq 0 ]; then
        echo "[✓] All packages already installed."
        return 0
    fi

    echo "[*] Installing: ${missing[*]}"
    if command -v sudo &>/dev/null; then
        sudo pacman -S --noconfirm "${missing[@]}"
    else
        pacman -S --noconfirm "${missing[@]}"
    fi
    echo "[✓] Installation complete."
}

install_debian() {
    echo "[*] Detected Debian/Ubuntu (apt)"
    local pkgs=(
        file
        xxd
        exiftool
        binutils
        coreutils
        grep
    )

    # hexedit and binwalk may need alternative handling
    if ! command -v binwalk &>/dev/null; then
        echo "[!] binwalk not in apt repos — installing via pip"
        pip3 install --user binwalk 2>/dev/null || true
    fi

    if ! command -v hexedit &>/dev/null; then
        echo "[!] hexedit not in apt repos — trying bless"
        pkgs+=(bless)
    fi

    local missing=()
    for pkg in "${pkgs[@]}"; do
        if ! dpkg -l "$pkg" &>/dev/null 2>&1; then
            missing+=("$pkg")
        fi
    done

    if [ ${#missing[@]} -gt 0 ]; then
        echo "[*] Installing: ${missing[*]}"
        sudo apt update && sudo apt install -y "${missing[@]}"
    fi

    # Install exiftool if missing
    if ! command -v exiftool &>/dev/null; then
        sudo apt install -y libimage-exiftool-perl
    fi

    echo "[✓] Installation complete."
}

install_fedora() {
    echo "[*] Detected Fedora (dnf)"
    local pkgs=(
        file
        xxd
        perl-Image-ExifTool
        binutils
        coreutils
        grep
        hexedit
    )

    if ! command -v binwalk &>/dev/null; then
        pip3 install --user binwalk 2>/dev/null || true
    fi

    echo "[*] Installing: ${pkgs[*]}"
    sudo dnf install -y "${pkgs[@]}"
    echo "[✓] Installation complete."
}

# --- Main ---
case "$(detect_pkg_manager)" in
    pacman) install_arch ;;
    apt)    install_debian ;;
    dnf)    install_fedora ;;
    *)
        echo "[✗] Unsupported package manager."
        echo "    Please install manually:"
        echo "    - file, xxd, exiftool, binwalk, hexedit"
        echo "    - binutils, coreutils, grep"
        exit 1
        ;;
esac

echo ""
echo "[✓] All tools installed. Run 'ls -la' in each lab directory to start."
