<div align="center">

# 🔍 Digital Forensics Lab Cluster
### Hands-on Forensic Investigation Scenarios & Threat Artifact Analysis

[![Platform](https://img.shields.io/badge/Platform-Linux_%7C_WSL_%7C_Windows-blue?style=flat&logo=linux&logoColor=white)](https://github.com/5aranx/digital-forensics-lab)
[![Topic](https://img.shields.io/badge/Domain-Digital_Forensics_%26_Incident_Response-red?style=flat&logo=target&logoColor=white)](https://github.com/5aranx/digital-forensics-lab)
[![Toolkit](https://img.shields.io/badge/Toolkit-Binwalk_%7C_ExifTool_%7C_Volatility-success?style=flat&logo=gnubash&logoColor=white)](https://github.com/5aranx/digital-forensics-lab)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

<br/>

<p align="center">
  <b>A structured, four-tier investigative laboratory simulating real-world digital forensics and incident response (DFIR) workflows.</b><br/>
  Spanning covert file-drop extraction, magic byte and file signature reconstruction, LSB steganography, and volatile process dump triage.
</p>

</div>

---

## 📌 Investigation Modules

The cluster is split into four progressive, standalone investigation tiers:

| # | Investigation | Forensic Focus | Key Techniques | Target Artifacts | Difficulty |
|---|---------------|----------------|----------------|------------------|------------|
| **01** | **Operation Dead Drop** | Covert Storage & Hash Triage | Hidden directory discovery, Base64 decoding, MD5 checksum integrity | `.note`, `.cache/payload.b64` | `Beginner` |
| **02** | **Phantom Headers** | File Structure & Signature Repair | Magic byte header/trailer analysis, byte-level hex reconstruction | `corrupted.dat` &rarr; `recovered.png` | `Intermediate` |
| **03** | **Hidden in Plain Sight** | Steganography & Metadata Analysis | EXIF metadata triage, nested file carving, embedded payload extraction | `photo.jpg` | `Intermediate` |
| **04** | **Volatile Memory** | Memory Forensics & Malware Artifacts | Heap/stack memory string carving, pattern matching, credential & IOC extraction | `system.dmp` | `Intermediate` |

---

## 🛠️ Forensic Arsenal

The scenarios rely on industry-standard forensic triage utilities:

| Category | Tools Utilized | Role in Investigation |
|---|---|---|
| **Inspection & Carving** | `file`, `binwalk`, `dd` | Detect embedded archives, inspect headers, carve raw byte offsets |
| **Hex Analysis & Repair** | `xxd`, `hexedit` | Inspect hex structures, repair corrupted magic bytes, compare byte deltas |
| **Metadata Extraction** | `exiftool` | Triage camera data, software tags, geolocation, and hidden comment fields |
| **String & Memory Triage** | `strings`, `grep` | Scan memory dumps for plaintext tokens, URLs, IP addresses, and command traces |
| **Hashing & Integrity** | `md5sum`, `sha256sum`, `base64` | Verify chain of custody, compute artifact hashes, decode obfuscated strings |

---

## 🚀 Environment Setup & Tool Installation

Cross-platform automated dependency installers are provided for Debian/Ubuntu, Arch Linux, Fedora, and Windows PowerShell:

### Linux & WSL Environments

```bash
# Clone the investigation cluster
git clone https://github.com/5aranx/digital-forensics-lab.git
cd digital-forensics-lab

# Run automated dependency setup (supports pacman, apt, and dnf)
chmod +x install.sh
./install.sh
```

### Windows (PowerShell Administrator)

```powershell
# Clone the repository
git clone https://github.com/5aranx/digital-forensics-lab.git
cd digital-forensics-lab

# Execute installer (installs forensic tools via winget / chocolatey)
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\install.ps1
```

---

## 🔬 Lab Walkthroughs & Objectives

### Lab 1: Operation Dead Drop
- **Scenario:** A suspect endpoint was seized with an attempted clean wipe before handover.
- **Objective:** Locate covert hidden artifacts, parse base64 staging caches, and verify artifact integrity against original checksums.
- **Key Commands:**
  ```bash
  cd dead_drop
  ls -la
  cat .note
  cat .cache/payload.b64 | base64 -d
  md5sum decoded_payload
  ```

### Lab 2: Phantom Headers
- **Scenario:** An image containing exfiltrated intelligence had its file header intentionally corrupted to prevent viewing.
- **Objective:** Inspect file signatures (`corrupted.dat`), repair missing PNG magic bytes (`89 50 4E 47 0D 0A 1A 0A`), and restore the visual asset.
- **Key Commands:**
  ```bash
  cd phantom_headers
  file corrupted.dat
  xxd -l 16 corrupted.dat
  hexedit corrupted.dat    # Fix leading magic bytes
  ```

### Lab 3: Hidden in Plain Sight
- **Scenario:** A digital photo shared on an open forum is suspected of carrying covert payload files.
- **Objective:** Extract camera metadata, locate hidden comments, and carve nested payload archives out of the carrier image.
- **Key Commands:**
  ```bash
  cd hidden_in_plain_sight
  exiftool photo.jpg
  binwalk -e photo.jpg
  ```

### Lab 4: Volatile Memory Triage
- **Scenario:** A raw memory dump (`system.dmp`) was acquired during an ongoing intrusion before endpoint disconnection.
- **Objective:** Scan raw memory pages, search for command execution traces, retrieve injected credentials, and build an Indicator of Compromise (IOC) profile.
- **Key Commands:**
  ```bash
  cd volatile_memory
  strings -a system.dmp | grep -iE "(pass|token|secret|http)"
  ```

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

<div align="center">
  <sub>Designed for cyber defense training and incident response skill development.</sub><br/>
  <b>Made by Saransh Singh</b>
</div>
