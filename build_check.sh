#!/bin/bash
#
# Build readiness check script
# Simulates checks that would be performed during actual Android build
#
# Copyright (C) 2024 The LineageOS Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

set -e

DEVICE_PATH="$(dirname "$(readlink -f "$0")")"

echo "=========================================="
echo "    Build Readiness Check"
echo "=========================================="
echo ""

ERRORS=0
WARNINGS=0

# Check 1: Verify BoardConfig.mk has required variables
echo "[CHECK 1] BoardConfig.mk variables..."
REQUIRED_VARS=(
    "TARGET_ARCH"
    "TARGET_BOARD_PLATFORM"
    "BOARD_KERNEL_CMDLINE"
    "TARGET_RECOVERY_FSTAB"
    "AB_OTA_UPDATER"
    "BOARD_AVB_ENABLE"
)

for var in "${REQUIRED_VARS[@]}"; do
    if grep -q "^${var} :=" "${DEVICE_PATH}/BoardConfig.mk" || \
       grep -q "^${var} +=" "${DEVICE_PATH}/BoardConfig.mk"; then
        echo "  ✓ ${var} is set"
    else
        echo "  ✗ ${var} is not set"
        ((ERRORS++))
    fi
done
echo ""

# Check 2: Verify recovery fstab has required mount points
echo "[CHECK 2] Recovery fstab mount points..."
REQUIRED_MOUNTS=(
    "/boot"
    "/recovery"
    "/system"
    "/vendor"
    "/data"
)

for mount in "${REQUIRED_MOUNTS[@]}"; do
    if grep -q "^${mount}[[:space:]]" "${DEVICE_PATH}/recovery/root/etc/recovery.fstab"; then
        echo "  ✓ ${mount} mount point defined"
    else
        echo "  ⚠ ${mount} mount point not found"
        ((WARNINGS++))
    fi
done
echo ""

# Check 3: Verify A/B partition configuration
echo "[CHECK 3] A/B partition configuration..."
if grep -q "AB_OTA_UPDATER := true" "${DEVICE_PATH}/BoardConfig.mk"; then
    echo "  ✓ A/B OTA updater enabled"
    
    # Check for required A/B partitions
    AB_PARTITIONS=("boot" "system" "vendor")
    for part in "${AB_PARTITIONS[@]}"; do
        if grep -A10 "AB_OTA_PARTITIONS" "${DEVICE_PATH}/BoardConfig.mk" | grep -q "${part}"; then
            echo "  ✓ ${part} in A/B partition list"
        else
            echo "  ✗ ${part} not in A/B partition list"
            ((ERRORS++))
        fi
    done
    
    # Check for slotselect flag in fstab
    FSTAB="${DEVICE_PATH}/recovery/root/etc/recovery.fstab"
    if grep -q "slotselect" "$FSTAB"; then
        echo "  ✓ Slotselect flag found in fstab"
    else
        echo "  ⚠ No slotselect flags in fstab"
        ((WARNINGS++))
    fi
else
    echo "  ✗ A/B OTA updater not enabled"
    ((ERRORS++))
fi
echo ""

# Check 4: Verify SEPolicy integration
echo "[CHECK 4] SEPolicy integration..."
if grep -q "BOARD_VENDOR_SEPOLICY_DIRS" "${DEVICE_PATH}/BoardConfig.mk"; then
    echo "  ✓ Vendor SEPolicy dirs configured"
else
    echo "  ✗ Vendor SEPolicy dirs not configured"
    ((ERRORS++))
fi

if grep -q "BOARD_PLAT_PRIVATE_SEPOLICY_DIR" "${DEVICE_PATH}/BoardConfig.mk"; then
    echo "  ✓ Platform private SEPolicy dir configured"
else
    echo "  ✗ Platform private SEPolicy dir not configured"
    ((ERRORS++))
fi
echo ""

# Check 5: Verify device.mk inheritance
echo "[CHECK 5] device.mk inheritance..."
if grep -q "inherit-product.*full_base_telephony" "${DEVICE_PATH}/device.mk"; then
    echo "  ✓ Base telephony inherited"
else
    echo "  ⚠ Base telephony not inherited"
    ((WARNINGS++))
fi

if grep -q "inherit-product.*device-vendor.mk" "${DEVICE_PATH}/device.mk"; then
    echo "  ✓ Vendor makefile inherited"
else
    echo "  ✗ Vendor makefile not inherited"
    ((ERRORS++))
fi
echo ""

# Check 6: Verify OTA metadata
echo "[CHECK 6] OTA metadata..."
if [ -f "${DEVICE_PATH}/ota/metadata" ]; then
    if grep -q "ota-type=AB" "${DEVICE_PATH}/ota/metadata"; then
        echo "  ✓ OTA type set to A/B"
    else
        echo "  ✗ OTA type not set to A/B"
        ((ERRORS++))
    fi
    
    if grep -q "pre-device=" "${DEVICE_PATH}/ota/metadata"; then
        echo "  ✓ Pre-device assertion exists"
    else
        echo "  ⚠ Pre-device assertion missing"
        ((WARNINGS++))
    fi
else
    echo "  ✗ OTA metadata file not found"
    ((ERRORS++))
fi
echo ""

# Check 7: Verify updater-script has assertions
echo "[CHECK 7] Updater-script assertions..."
if [ -f "${DEVICE_PATH}/ota/updater-script" ]; then
    if grep -q "ro.product.device" "${DEVICE_PATH}/ota/updater-script"; then
        echo "  ✓ Device assertion exists"
    else
        echo "  ⚠ Device assertion missing"
        ((WARNINGS++))
    fi
    
    if grep -q "ro.product.model" "${DEVICE_PATH}/ota/updater-script"; then
        echo "  ✓ Model assertion exists"
    else
        echo "  ⚠ Model assertion missing"
        ((WARNINGS++))
    fi
else
    echo "  ✗ Updater-script not found"
    ((ERRORS++))
fi
echo ""

# Check 8: Verify AVB configuration
echo "[CHECK 8] AVB configuration..."
if grep -q "BOARD_AVB_ENABLE := true" "${DEVICE_PATH}/BoardConfig.mk"; then
    echo "  ✓ AVB enabled"
    
    if grep -q "BOARD_AVB_RECOVERY_KEY_PATH" "${DEVICE_PATH}/BoardConfig.mk"; then
        echo "  ✓ AVB recovery key configured"
    else
        echo "  ⚠ AVB recovery key not configured"
        ((WARNINGS++))
    fi
    
    if grep -q "BOARD_AVB_RECOVERY_ALGORITHM" "${DEVICE_PATH}/BoardConfig.mk"; then
        echo "  ✓ AVB algorithm configured"
    else
        echo "  ⚠ AVB algorithm not configured"
        ((WARNINGS++))
    fi
else
    echo "  ✗ AVB not enabled"
    ((ERRORS++))
fi
echo ""

# Summary
echo "=========================================="
if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo "  ✓ All checks passed!"
    echo "=========================================="
    echo ""
    echo "Device tree is ready for building:"
    echo "  • Recovery image"
    echo "  • OTA packages"
    echo "  • Full ROM"
    echo ""
    exit 0
elif [ $ERRORS -eq 0 ]; then
    echo "  ⚠ Checks passed with ${WARNINGS} warnings"
    echo "=========================================="
    echo ""
    echo "Device tree is functional but has minor issues."
    echo "Review warnings above."
    echo ""
    exit 0
else
    echo "  ✗ Checks failed: ${ERRORS} errors, ${WARNINGS} warnings"
    echo "=========================================="
    echo ""
    echo "Device tree has issues that must be fixed."
    echo "Review errors above."
    echo ""
    exit 1
fi
