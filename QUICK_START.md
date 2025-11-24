# Quick Start Guide

## Device Tree Overview

This is a complete Android device tree with recovery, OTA, and SEPolicy support for LineageOS/AOSP builds.

## Prerequisites

- Android build environment (AOSP/LineageOS)
- Device sources synced
- Build dependencies installed

## Quick Validation

Run all tests to verify the device tree:

```bash
./sepolicy_tests.sh      # Validate SELinux policies
./verify_device_tree.sh  # Verify device tree structure
./build_check.sh         # Check build readiness
```

All tests should pass with ✓.

## Extract Vendor Files

From connected device:
```bash
./extract-files.sh
```

From system dump:
```bash
./extract-files.sh /path/to/system/dump
```

## Building

### Setup Environment
```bash
source build/envsetup.sh
lunch lineage_device-userdebug
```

### Build Recovery Image
```bash
mka recoveryimage
```

### Build Full ROM
```bash
mka bacon
```

### Build OTA Package
```bash
mka otapackage
```

## Sign Images (Optional)

Sign boot or recovery image with AVB:
```bash
./avb_sign.sh boot.img boot
./avb_sign.sh recovery.img recovery
```

## Key Features

✅ **A/B Seamless Updates** - No downtime during updates
✅ **AVB Support** - Android Verified Boot 2.0
✅ **Recovery** - LineageOS Recovery + TWRP compatible
✅ **SELinux** - Comprehensive security policies
✅ **Vendor Blobs** - Automated extraction (91+ files)

## File Structure

```
device/vendor/device/
├── recovery/              → Recovery configs (fstab, init)
├── sepolicy/             → SELinux policies
├── ota/                  → OTA metadata & scripts
├── vendor/               → Vendor tree (gitignored)
├── BoardConfig.mk        → Hardware config
├── device.mk             → Device packages
├── extract-files.sh      → Extract vendor blobs
└── setup-makefiles.sh    → Generate vendor makefiles
```

## Customization

Before building for your device, customize:

1. **Device Names**: Replace "device" and "vendor" with actual names
2. **Partition Sizes**: Update in `BoardConfig.mk`
3. **Device Paths**: Update block device paths in recovery fstab
4. **Hardware Specifics**: Update BoardConfig.mk for your SOC/platform
5. **Proprietary Files**: Update `proprietary-files.txt` for your device
6. **Build Fingerprint**: Update in `lineage_device.mk` and `ota/metadata`

## Troubleshooting

### SEPolicy Issues
```bash
# Check policy syntax
./sepolicy_tests.sh

# View detailed errors
adb shell dmesg | grep avc
```

### Recovery Not Booting
- Verify fstab paths match your device
- Check kernel command line in BoardConfig.mk
- Ensure init.recovery.rc has correct USB controller

### OTA Fails
- Verify device assertions in ota/updater-script
- Check A/B partition list in BoardConfig.mk
- Ensure bootctrl HAL is properly configured

## Documentation

- `README.md` - Full documentation
- `IMPLEMENTATION_SUMMARY.md` - Implementation details
- `CHANGELOG.md` - What was implemented

## License

Apache License 2.0

## Support

For device-specific help:
- Check XDA Developers forums
- LineageOS Wiki
- AOSP documentation at source.android.com
