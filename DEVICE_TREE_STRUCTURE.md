# LineageOS 21 Device Tree for Xiaomi Redmi Note 10 Pro (sweet)

## Overview
This repository contains the foundational device tree skeleton for building LineageOS 21 (Android 16) for the Xiaomi Redmi Note 10 Pro (codename: sweet).

## Structure Created

### Core Files
- **AndroidProducts.mk**: Defines the product makefiles and lunch combos
- **lineage_sweet.mk**: Main product configuration inheriting LineageOS common configs
- **device.mk**: Device-specific configurations and package includes
- **BoardConfig.mk**: Board-level configurations (architecture, kernel, partitions)
- **vendorsetup.sh**: Build environment setup script
- **Android.bp**: Soong namespace definition
- **README.md**: Comprehensive documentation with build instructions

### Property Files
- **vendor.prop**: Vendor-specific system properties
- **system.prop**: System-level properties
- **product.prop**: Product-level properties

### Directory Structure

#### /configs
Configuration files for hardware components:
- `audio_policy_configuration.xml`: Audio policy configuration
- `wifi/wpa_supplicant.conf`: WiFi supplicant configuration

#### /init
Init scripts and fstab:
- `Android.mk`: Build file for init scripts
- `fstab.qcom`: Filesystem table for mounting partitions
- `init.target.rc`: Device-specific init script
- `init.recovery.qcom.rc`: Recovery mode init script

#### /overlays
Android Resource Overlays (RRO):
- `FrameworksResSweet/`: Framework resource overlays
- `SettingsResSweet/`: Settings app resource overlays
- `SystemUIResSweet/`: SystemUI resource overlays

Each overlay includes:
- Android.bp (build definition)
- AndroidManifest.xml (overlay manifest)
- res/ (resource files)

#### /sepolicy
SELinux policy files:
- `vendor/`: Vendor-specific SELinux policies
  - `file_contexts`: File security contexts
- `private/`: Private policy files (placeholder)
- `public/`: Public policy files (placeholder)

#### /proprietary
Directory for proprietary vendor blobs (placeholder with .gitkeep)

#### /recovery
Recovery-specific files (placeholder with .gitkeep)

### Vendor Configuration
Location: `vendor/xiaomi/sweet/`
- **BoardConfigVendor.mk**: Vendor-specific board configuration
- **sweet-vendor.mk**: Vendor-specific product configuration

## Key Features Implemented

### Device Specifications
- **SoC**: Qualcomm SM7150 Snapdragon 732G
- **Architecture**: ARM64 (arm64-v8a primary, armeabi-v7a secondary)
- **CPU**: Kryo 470 cores
- **Platform**: sm7150
- **Display**: 1080x2400, AMOLED, 120Hz

### Build Configuration
- **Product Name**: lineage_sweet
- **Product Device**: sweet
- **Brand**: Xiaomi
- **Model**: Redmi Note 10 Pro
- **Manufacturer**: Xiaomi

### Android Configuration
- **Shipping API Level**: 30 (Android 11)
- **Target API**: Android 16 (LineageOS 21)
- **Dynamic Partitions**: Enabled
- **Super Partition**: 9.1GB
- **A/B Updates**: Disabled (non-A/B device)

### Partition Configuration
Dynamic partition groups:
- system
- system_ext
- product
- vendor

File systems:
- system/product/vendor: ext4
- userdata: f2fs (with encryption)
- cache: ext4

### Lunch Targets Available
- `lineage_sweet-user`: Production build
- `lineage_sweet-userdebug`: Debug build with root (recommended for development)
- `lineage_sweet-eng`: Engineering build with additional tools

## Build Instructions

### Prerequisites
1. Set up LineageOS 21 build environment
2. Sync LineageOS source tree
3. Clone this device tree to `device/xiaomi/sweet`
4. Extract or clone vendor blobs to `vendor/xiaomi/sweet`
5. Set up kernel source at `kernel/xiaomi/sweet`

### Build Commands
```bash
# Setup environment
source build/envsetup.sh

# Select target
lunch lineage_sweet-userdebug

# Start build
mka bacon -j$(nproc --all)
```

## Validation
Run the included validation script:
```bash
./device/xiaomi/sweet/validate_device_tree.sh
```

## Next Steps
The following areas need to be populated for a complete device tree:
1. Kernel source and configuration
2. Proprietary vendor blobs
3. Hardware-specific HAL configurations
4. Audio/Camera/Display/Sensors configurations
5. Complete SELinux policies
6. Recovery configuration (TWRP/OrangeFox)
7. Full resource overlays

## Status
✅ Device tree skeleton is complete and compilable
✅ Product discoverable via `lunch lineage_sweet-userdebug`
✅ All required makefiles and configurations present
✅ Directory structure ready for component integration
⏳ Requires kernel source and vendor blobs for full build

## License
Copyright (C) 2024 The LineageOS Project

Licensed under the Apache License, Version 2.0
