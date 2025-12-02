# Device Tree for Xiaomi Redmi Note 10 Pro (sweet)

## Device Specifications

| Feature                  | Specification                                    |
| :----------------------- | :----------------------------------------------- |
| SoC                      | Qualcomm SM7150 Snapdragon 732G (8 nm)          |
| CPU                      | Octa-core (2x2.3 GHz Kryo 470 & 6x1.8 GHz)     |
| GPU                      | Adreno 618                                       |
| Memory                   | 6/8 GB RAM (LPDDR4X)                            |
| Shipped Android Version  | Android 11 (MIUI 12)                            |
| Storage                  | 64/128 GB (UFS 2.2)                             |
| Battery                  | Li-Po 5020 mAh, non-removable                   |
| Display                  | 6.67 inches, 1080 x 2400 pixels, AMOLED, 120Hz |
| Camera (Rear - Main)     | 64 MP, f/1.9, 26mm (wide), 1/1.97", PDAF       |
| Camera (Front)           | 16 MP, f/2.5, (wide)                            |

## Build Prerequisites

### System Requirements
- Linux-based operating system (Ubuntu 20.04+ or equivalent recommended)
- At least 300GB of free disk space
- Minimum 16GB RAM (32GB recommended)
- 64-bit processor

### Required Software
- Git
- Python 3.x
- JDK 11 or newer
- Android SDK Platform Tools
- repo tool

### Initialize LineageOS Source
```bash
repo init -u https://github.com/LineageOS/android.git -b lineage-21.0 --git-lfs
repo sync -c -j$(nproc --all) --force-sync --no-clone-bundle --no-tags
```

### Clone Device Tree
```bash
git clone https://github.com/LineageOS/android_device_xiaomi_sweet device/xiaomi/sweet
```

### Extract Vendor Blobs
Vendor files are required for a complete build. You'll need to extract proprietary blobs from your device or use pre-extracted vendor repositories.

## Build Instructions

### Setup Environment
```bash
source build/envsetup.sh
```

### Select Build Target
```bash
lunch lineage_sweet-userdebug
```

### Start Build
```bash
mka bacon -j$(nproc --all)
```

## Build Variants
- **userdebug**: Debug build with root access (recommended for development)
- **user**: Production build without root access
- **eng**: Engineering build with additional debugging tools

## Device Tree Structure
```
device/xiaomi/sweet/
├── configs/           # Hardware configuration files
├── init/              # Init scripts and rc files
├── overlays/          # Android resource overlays
├── proprietary/       # Proprietary blobs
├── recovery/          # Recovery-specific files
├── sepolicy/          # SELinux policy files
├── AndroidProducts.mk # Product definitions
├── lineage_sweet.mk   # Main product makefile
├── vendorsetup.sh     # Build environment setup
└── README.md          # This file
```

## Notes
- This is a LineageOS 21 device tree targeting Android 16
- Dynamic partitions are enabled
- Device shipped with Android 11 (API level 30)

## Contributing
Please follow LineageOS contribution guidelines when submitting patches.

## Support
For issues and questions, please refer to the LineageOS wiki and community forums.
