#!/bin/bash
#
# Copyright (C) 2024 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#
# Simple validation script to check device tree structure

DEVICE_PATH="device/xiaomi/sweet"

echo "Validating LineageOS device tree for Xiaomi Redmi Note 10 Pro (sweet)..."
echo ""

# Check for required files
REQUIRED_FILES=(
    "$DEVICE_PATH/AndroidProducts.mk"
    "$DEVICE_PATH/lineage_sweet.mk"
    "$DEVICE_PATH/device.mk"
    "$DEVICE_PATH/BoardConfig.mk"
    "$DEVICE_PATH/vendorsetup.sh"
    "$DEVICE_PATH/README.md"
)

echo "Checking required files..."
for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "$file" ]; then
        echo "✓ $file exists"
    else
        echo "✗ $file missing"
        exit 1
    fi
done

echo ""
echo "Checking required directories..."
REQUIRED_DIRS=(
    "$DEVICE_PATH/configs"
    "$DEVICE_PATH/init"
    "$DEVICE_PATH/sepolicy"
    "$DEVICE_PATH/overlays"
    "$DEVICE_PATH/proprietary"
    "$DEVICE_PATH/recovery"
)

for dir in "${REQUIRED_DIRS[@]}"; do
    if [ -d "$dir" ]; then
        echo "✓ $dir exists"
    else
        echo "✗ $dir missing"
        exit 1
    fi
done

echo ""
echo "Checking AndroidProducts.mk content..."
if grep -q "lineage_sweet.mk" "$DEVICE_PATH/AndroidProducts.mk"; then
    echo "✓ AndroidProducts.mk references lineage_sweet.mk"
else
    echo "✗ AndroidProducts.mk missing lineage_sweet.mk reference"
    exit 1
fi

if grep -q "COMMON_LUNCH_CHOICES" "$DEVICE_PATH/AndroidProducts.mk"; then
    echo "✓ AndroidProducts.mk defines COMMON_LUNCH_CHOICES"
else
    echo "✗ AndroidProducts.mk missing COMMON_LUNCH_CHOICES"
    exit 1
fi

echo ""
echo "Checking product makefile content..."
if grep -q "PRODUCT_NAME := lineage_sweet" "$DEVICE_PATH/lineage_sweet.mk"; then
    echo "✓ Product name set correctly"
else
    echo "✗ Product name not set correctly"
    exit 1
fi

if grep -q "PRODUCT_DEVICE := sweet" "$DEVICE_PATH/lineage_sweet.mk"; then
    echo "✓ Product device set correctly"
else
    echo "✗ Product device not set correctly"
    exit 1
fi

if grep -q "PRODUCT_SHIPPING_API_LEVEL" "$DEVICE_PATH/lineage_sweet.mk"; then
    echo "✓ Shipping API level defined"
else
    echo "✗ Shipping API level not defined"
    exit 1
fi

if grep -q "PRODUCT_USE_DYNAMIC_PARTITIONS" "$DEVICE_PATH/lineage_sweet.mk"; then
    echo "✓ Dynamic partitions enabled"
else
    echo "✗ Dynamic partitions not enabled"
    exit 1
fi

echo ""
echo "Checking BoardConfig.mk content..."
if grep -q "TARGET_BOARD_PLATFORM" "$DEVICE_PATH/BoardConfig.mk"; then
    echo "✓ Board platform defined"
else
    echo "✗ Board platform not defined"
    exit 1
fi

if grep -q "BOARD_SUPER_PARTITION_SIZE" "$DEVICE_PATH/BoardConfig.mk"; then
    echo "✓ Super partition size defined"
else
    echo "✗ Super partition size not defined"
    exit 1
fi

echo ""
echo "✓ All validation checks passed!"
echo ""
echo "Device tree is properly structured for:"
echo "  - Device: Xiaomi Redmi Note 10 Pro (sweet)"
echo "  - Platform: LineageOS 21 / Android 16"
echo "  - Target: lineage_sweet-userdebug"
echo ""
echo "To build, run:"
echo "  source build/envsetup.sh"
echo "  lunch lineage_sweet-userdebug"
echo "  mka bacon"
