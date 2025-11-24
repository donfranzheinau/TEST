# Device Tree for Vendor Device

## Device Specifications

Basic device tree for Android device with A/B partition support.

### Features

- **Recovery**: TWRP/LineageOS Recovery support with A/B partition handling
- **OTA Updates**: Full A/B OTA update support with seamless updates
- **SELinux**: Comprehensive security policies for device-specific hardware
- **Vendor Blobs**: Automated extraction and integration of proprietary files

## Building

### Extracting Proprietary Files

To extract proprietary files from a device:

```bash
./extract-files.sh
```

Or from a system dump:

```bash
./extract-files.sh /path/to/system/dump
```

### Building Recovery Image

```bash
source build/envsetup.sh
lunch lineage_device-userdebug
mka recoveryimage
```

### Building Full ROM

```bash
source build/envsetup.sh
lunch lineage_device-userdebug
mka bacon
```

## OTA Updates

This device supports A/B (seamless) system updates. The following partitions are included in OTA updates:

- boot
- system
- vendor
- vbmeta
- dtbo

## SEPolicy

Device-specific SELinux policies are located in:

- `sepolicy/private/` - Private platform policies
- `sepolicy/public/` - Public platform policies
- `sepolicy/vendor/` - Vendor-specific policies

## Directory Structure

```
.
├── AndroidBoard.mk           # Board makefile
├── AndroidProducts.mk        # Product definitions
├── Android.mk               # Device makefile
├── Android.bp               # Soong build file
├── BoardConfig.mk           # Board configuration
├── device.mk                # Device-specific makefiles
├── lineage_device.mk        # LineageOS product config
├── extract-files.sh         # Proprietary file extraction script
├── setup-makefiles.sh       # Vendor makefile generation script
├── proprietary-files.txt    # List of proprietary files
├── system.prop              # System properties
├── vendor.prop              # Vendor properties
├── ota/                     # OTA-specific files
│   ├── metadata            # OTA metadata
│   └── updater-script      # Update script
├── recovery/               # Recovery configuration
│   └── root/
│       ├── etc/
│       │   └── recovery.fstab
│       └── init.recovery.qcom.rc
└── sepolicy/              # SELinux policies
    ├── private/
    ├── public/
    └── vendor/
```

## License

This device tree is licensed under the Apache License 2.0.
