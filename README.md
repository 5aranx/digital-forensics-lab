# Digital Forensics Lab Cluster

4 hands-on digital forensics labs covering artefact recovery, file signature analysis, steganography, and memory forensics.

## Labs

| # | Lab | Technique | Difficulty |
|---|-----|-----------|------------|
| 1 | Operation Dead Drop | Hidden files, Base64 decoding, hash verification | Beginner |
| 2 | Phantom Headers | Magic byte analysis, hex editing, file repair | Intermediate |
| 3 | Hidden in Plain Sight | EXIF metadata extraction, steganography, embedded files | Intermediate |
| 4 | Volatile Memory | Memory analysis, string extraction, IOC identification | Intermediate |

## Quick Start

```bash
# Clone the repo
git clone https://github.com/Saransh0503/digital-forensics-lab
cd digital-forensics-lab

# Install dependencies
# Linux:  ./install.sh
# Windows: install.ps1 (run as Admin — uses winget/choco)

# Then start investigating — each lab directory has its own artifacts
```

Each lab directory contains the artifacts needed for investigation. Open the README for step-by-step instructions.

## Tools Used

`ls -la` · `base64` · `md5sum` · `file` · `xxd` · `dd` · `exiftool` · `binwalk` · `strings` · `grep` · `hexedit`

## Notes

- Lab 1 (Dead Drop): Look for hidden files with `ls -la`
- Lab 2 (Phantom Headers): Compare hex dumps to spot the corruption
- Lab 3 (Hidden in Plain Sight): Check EXIF data AND scan for embedded files
- Lab 4 (Volatile Memory): `strings | grep` is your best friend
