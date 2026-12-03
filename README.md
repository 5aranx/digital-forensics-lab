<div align="center">

# 🔍 Digital Forensics Lab Cluster
### Hands-on Forensic Investigation Scenarios & Threat Artifact Analysis

[![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-5391FE?style=flat&logo=powershell&logoColor=white)](https://learn.microsoft.com/powershell/)
[![Bash](https://img.shields.io/badge/Bash-install.sh-4EAA25?style=flat&logo=gnubash&logoColor=white)](https://www.gnu.org/software/bash/)
[![Platform](https://img.shields.io/badge/Platform-Linux_%7C_WSL_%7C_Windows-blue?style=flat&logo=linux&logoColor=white)](#-quick-start-guide)
[![Toolkit](https://img.shields.io/badge/Toolkit-ExifTool_%7C_binwalk_%7C_xxd_%7C_strings-success?style=flat)](#-forensic-toolkit)

<br/>

<p align="center">
  <b>Four standalone digital forensics and incident response (DFIR) exercises, each built around small, purpose-made evidence files.</b><br/>
  Recover and verify a hidden Base64 cache, repair a PNG with a damaged file signature, pull metadata and an embedded file out of a JPEG, and triage a memory dump for indicators of compromise.
</p>

</div>

---

## 📌 Executive Summary

The cluster packages four investigation scenarios as plain directories of evidence, with no virtual machines or disk images to download. Every artifact is under 4 KB, and each lab targets one skill area: hidden-file discovery with Base64 decoding and MD5 verification, magic-byte analysis and hex repair, EXIF/XMP metadata review with embedded-file carving, and string triage of a synthetic Windows 10 memory dump. All analysis uses standard command-line utilities. Two installers set up the toolchain: `install.sh` for Arch, Debian/Ubuntu, Fedora and WSL, and `install.ps1` for Windows.

---

## 🧩 Investigation Modules

| # | Investigation | Forensic Focus | Key Techniques | Evidence | Difficulty |
|---|---|---|---|---|---|
| **01** | **Operation Dead Drop** | Covert storage & hash triage | Hidden-file discovery, Base64 decoding, MD5 integrity check | `.note`, `.cache/payload.b64`, `.cache/checksum.md5` | `Beginner` |
| **02** | **Phantom Headers** | File structure & signature repair | Magic-byte analysis, hex comparison and editing | `corrupted.dat` (+ reference `original.png`, `recovered.png`) | `Intermediate` |
| **03** | **Hidden in Plain Sight** | Steganography & metadata analysis | EXIF/XMP review (including GPS), embedded-file detection and extraction | `photo.jpg` | `Intermediate` |
| **04** | **Volatile Memory** | Memory forensics & IOC triage | String extraction, pattern matching, credential and IOC identification | `system.dmp` | `Intermediate` |

---

## 🧰 Forensic Toolkit

| Category | Tools | Lab | Role in Investigation |
|---|---|---|---|
| **Discovery & decoding** | `ls -la`, `base64` | 1 | Reveal dot-files, decode the staged payload |
| **Integrity** | `md5sum` | 1 | Check the payload against its recorded MD5 |
| **Signature & hex analysis** | `file`, `xxd`, `hexedit` | 2 | Identify a file by its content, compare and patch header bytes |
| **Metadata & carving** | `exiftool`, `binwalk`, `dd` | 3 | Read EXIF/XMP fields, detect and extract embedded data, carve raw byte ranges |
| **String triage** | `strings`, `grep` | 4 | Pull printable strings and filter them for credentials, hosts and commands |

---

## 🔬 Lab Walkthroughs & Objectives

### Lab 1: Operation Dead Drop
- **Scenario:** A suspect's laptop reached investigators before a planned clean-up; a leftover note flags a hidden cache as sensitive.
- **Objective:** Locate the hidden artifacts, decode the Base64 staging cache and verify its integrity against the recorded checksum.

```bash
cd dead_drop
ls -la                                  # reveals .note and .cache/
cat .note
base64 -d .cache/payload.b64            # decode the staged payload
(cd .cache && md5sum -c checksum.md5)   # checksum.md5 records the MD5 of payload.b64
```

### Lab 2: Phantom Headers
- **Scenario:** An image recovered as `corrupted.dat` has a deliberately damaged header, so it no longer opens as an image.
- **Objective:** Identify the file from its structure, restore the PNG signature (`89 50 4E 47 0D 0A 1A 0A`) and confirm the repair.
- **Answer key:** `original.png` and `recovered.png` are byte-identical reference copies. Work on a copy so the committed files stay intact.

```bash
cd phantom_headers
file corrupted.dat                      # reports plain "data": no known signature
xxd -l 16 corrupted.dat                 # compare with: xxd -l 16 original.png
cp corrupted.dat repaired.png
hexedit repaired.png                    # fix the leading magic bytes, then save
cmp repaired.png original.png && echo "signature restored"
```

### Lab 3: Hidden in Plain Sight
- **Scenario:** A digital photo shared on an open forum is suspected of carrying a covert payload.
- **Objective:** Triage the EXIF/XMP metadata (authorship fields, description, GPS position), then detect and extract the file embedded in the carrier image.

```bash
cd hidden_in_plain_sight
exiftool photo.jpg                      # EXIF / XMP fields, including GPS
binwalk photo.jpg                       # list embedded file signatures
binwalk -e photo.jpg                    # extract what binwalk finds
```

### Lab 4: Volatile Memory Triage
- **Scenario:** A memory dump (`system.dmp`) was captured from a Windows 10 host during an ongoing intrusion, before the endpoint was disconnected.
- **Objective:** Carve printable strings, trace process, network and command-execution activity, recover exposed credentials and build an indicator of compromise (IOC) profile.
- **Format:** a compact synthetic dump (~3 KB) of text tables and strings with null-byte padding, sized for `strings` and `grep` rather than a memory-analysis framework.

```bash
cd volatile_memory
strings -a system.dmp | less                                              # survey the dump
strings -a system.dmp | grep -iE "(pass|token|secret|http)"               # credential and web-traffic hits
strings -a system.dmp | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' | sort -u  # candidate IP indicators
```

---

## 🗂️ Repository Structure

```
digital-forensics-lab/
├── dead_drop/                  # Lab 1: Operation Dead Drop
│   ├── .note                   # Hidden note left on the suspect's laptop
│   └── .cache/
│       ├── payload.b64         # Base64-encoded staged payload
│       └── checksum.md5        # MD5 manifest for payload.b64
├── phantom_headers/            # Lab 2: Phantom Headers
│   ├── corrupted.dat           # PNG with a damaged signature
│   ├── original.png            # Reference image (answer key)
│   └── recovered.png           # Repaired reference, identical to original.png
├── hidden_in_plain_sight/      # Lab 3: Hidden in Plain Sight
│   └── photo.jpg               # JPEG carrier with EXIF/XMP metadata and an embedded file
├── volatile_memory/            # Lab 4: Volatile Memory
│   └── system.dmp              # Synthetic Windows 10 memory dump
├── install.sh                  # Linux / WSL installer (pacman, apt, dnf)
├── install.ps1                 # Windows installer (winget, Chocolatey fallback)
└── README.md
```

---

## 🚀 Quick Start Guide

### 1. Clone the Repository

```bash
git clone https://github.com/5aranx/digital-forensics-lab.git
cd digital-forensics-lab
```

### 2. Install Tools: Linux & WSL

```bash
chmod +x install.sh
./install.sh
```

`install.sh` detects the package manager and installs packages through `sudo`, so run it from an account with sudo rights. Under WSL it first prints the command for the native Windows installer, then continues with the Linux install. Unsupported package managers exit with a list of tools to install manually.

| Distro | Package Manager | Installs |
|---|---|---|
| **Arch Linux** | `pacman` | `file`, `binwalk`, `hexedit`, `vim` (for `xxd`), `perl-image-exiftool`, `binutils`, `coreutils`, `grep` (missing packages only) |
| **Debian / Ubuntu** | `apt` | `file`, `xxd`, `exiftool`, `binutils`, `coreutils`, `grep`; `bless` when `hexedit` is absent; `binwalk` via `pip3 install --user` |
| **Fedora** | `dnf` | `file`, `xxd`, `perl-Image-ExifTool`, `binutils`, `coreutils`, `grep`, `hexedit`; `binwalk` via `pip3 install --user` |

The `pip3` step suppresses its own errors, so confirm `binwalk` in step 4.

### 3. Install Tools: Windows (Administrator PowerShell)

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\install.ps1
```

Run it from an elevated PowerShell 5.1+ session. The script:
- installs **ExifTool** and **Sysinternals** (`strings`) with `winget`, falling back to **Chocolatey** when winget is unavailable;
- installs **binwalk** with `pip install --user` when Python 3 is on `PATH`;
- appends the Sysinternals folder to the user `PATH` when `strings64.exe` is found there;
- recommends HxD or 010 Editor in place of `hexedit`, and prints PowerShell equivalents for the Linux commands:

| Linux | PowerShell |
|---|---|
| `base64 -d file` | `[Convert]::FromBase64String((Get-Content file -Raw))` |
| `md5sum file` | `Get-FileHash file -Algorithm MD5` |
| `strings` / `grep` | `Select-String -Path file -Pattern 'regex'` |
| `xxd` | `Format-Hex file` |

### 4. Verify and Start

```bash
command -v file xxd exiftool binwalk hexedit strings   # prints a path for each installed tool
cd dead_drop && ls -la
```

On Windows, `install.ps1` runs its own check for `exiftool` and `strings`. Continue with the [Lab Walkthroughs](#-lab-walkthroughs--objectives).

---

## ⚠️ Legal & Responsible Use

The evidence files are purpose-built training artifacts. The credentials, hostnames and IP addresses inside them exist only for the exercises; never use them against, or connect to, any real system. Apply these techniques only to devices and evidence you own or are explicitly authorized to examine, and work on copies so originals keep their recorded hashes.

---

<div align="center">
  <sub>Designed for cyber defense training and incident response skill development.</sub><br/>
  <b>Made by Saransh Singh</b>
</div>
