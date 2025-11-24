#!/bin/bash
#
# Device Tree Verification Script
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
echo "    Device Tree Verification"
echo "=========================================="
echo ""

# Test 1: Check core makefiles
echo "[TEST 1] Checking core makefiles..."
REQUIRED_MAKEFILES=(
    "Android.mk"
    "Android.bp"
    "AndroidBoard.mk"
    "AndroidProducts.mk"
    "BoardConfig.mk"
    "device.mk"
    "lineage_device.mk"
)

for file in "${REQUIRED_MAKEFILES[@]}"; do
    if [ -f "${DEVICE_PATH}/${file}" ]; then
        echo "  ✓ ${file}"
    else
        echo "  ✗ Missing: ${file}"
        exit 1
    fi
done
echo ""

# Test 2: Check extraction scripts
echo "[TEST 2] Checking extraction scripts..."
SCRIPTS=(
    "extract-files.sh"
    "setup-makefiles.sh"
)

for script in "${SCRIPTS[@]}"; do
    if [ -f "${DEVICE_PATH}/${script}" ] && [ -x "${DEVICE_PATH}/${script}" ]; then
        echo "  ✓ ${script} (executable)"
        # Syntax check
        if bash -n "${DEVICE_PATH}/${script}"; then
            echo "    └─ Syntax OK"
        else
            echo "    └─ ✗ Syntax error"
            exit 1
        fi
    else
        echo "  ✗ Missing or not executable: ${script}"
        exit 1
    fi
done
echo ""

# Test 3: Check proprietary-files.txt
echo "[TEST 3] Checking proprietary-files.txt..."
if [ -f "${DEVICE_PATH}/proprietary-files.txt" ]; then
    LINE_COUNT=$(grep -v '^#' "${DEVICE_PATH}/proprietary-files.txt" | grep -v '^$' | wc -l)
    echo "  ✓ proprietary-files.txt (${LINE_COUNT} entries)"
else
    echo "  ✗ Missing: proprietary-files.txt"
    exit 1
fi
echo ""

# Test 4: Check recovery configuration
echo "[TEST 4] Checking recovery configuration..."
RECOVERY_FILES=(
    "recovery/root/etc/recovery.fstab"
    "recovery/root/init.recovery.qcom.rc"
)

for file in "${RECOVERY_FILES[@]}"; do
    if [ -f "${DEVICE_PATH}/${file}" ]; then
        echo "  ✓ ${file}"
    else
        echo "  ✗ Missing: ${file}"
        exit 1
    fi
done
echo ""

# Test 5: Check OTA files
echo "[TEST 5] Checking OTA configuration..."
OTA_FILES=(
    "ota/metadata"
    "ota/updater-script"
)

for file in "${OTA_FILES[@]}"; do
    if [ -f "${DEVICE_PATH}/${file}" ]; then
        echo "  ✓ ${file}"
    else
        echo "  ✗ Missing: ${file}"
        exit 1
    fi
done
echo ""

# Test 6: Check AVB signing
echo "[TEST 6] Checking AVB signing support..."
if [ -f "${DEVICE_PATH}/avb_sign.sh" ] && [ -x "${DEVICE_PATH}/avb_sign.sh" ]; then
    echo "  ✓ avb_sign.sh"
    # Check BoardConfig.mk for AVB settings
    if grep -q "BOARD_AVB_ENABLE := true" "${DEVICE_PATH}/BoardConfig.mk"; then
        echo "  ✓ AVB enabled in BoardConfig.mk"
    else
        echo "  ✗ AVB not enabled in BoardConfig.mk"
        exit 1
    fi
else
    echo "  ✗ Missing or not executable: avb_sign.sh"
    exit 1
fi
echo ""

# Test 7: Check A/B OTA support
echo "[TEST 7] Checking A/B OTA support..."
if grep -q "AB_OTA_UPDATER := true" "${DEVICE_PATH}/BoardConfig.mk"; then
    echo "  ✓ A/B OTA updater enabled"
    
    # Check for A/B partitions list
    if grep -q "AB_OTA_PARTITIONS" "${DEVICE_PATH}/BoardConfig.mk"; then
        echo "  ✓ A/B partitions defined"
    else
        echo "  ✗ A/B partitions not defined"
        exit 1
    fi
else
    echo "  ✗ A/B OTA updater not enabled"
    exit 1
fi
echo ""

# Test 8: Check vendor tree structure
echo "[TEST 8] Checking vendor tree structure..."
if [ -d "${DEVICE_PATH}/vendor/vendor/device" ]; then
    echo "  ✓ Vendor directory exists"
    
    VENDOR_FILES=(
        "vendor/vendor/device/BoardConfigVendor.mk"
        "vendor/vendor/device/device-vendor.mk"
    )
    
    for file in "${VENDOR_FILES[@]}"; do
        if [ -f "${DEVICE_PATH}/${file}" ]; then
            echo "  ✓ ${file}"
        else
            echo "  ✗ Missing: ${file}"
            exit 1
        fi
    done
else
    echo "  ✗ Vendor directory not found"
    exit 1
fi
echo ""

# Test 9: Run SEPolicy tests
echo "[TEST 9] Running SEPolicy tests..."
if [ -f "${DEVICE_PATH}/sepolicy_tests.sh" ]; then
    if "${DEVICE_PATH}/sepolicy_tests.sh" > /dev/null 2>&1; then
        echo "  ✓ SEPolicy tests passed"
    else
        echo "  ✗ SEPolicy tests failed"
        exit 1
    fi
else
    echo "  ✗ sepolicy_tests.sh not found"
    exit 1
fi
echo ""

# Test 10: Check property files
echo "[TEST 10] Checking property files..."
PROP_FILES=(
    "system.prop"
    "vendor.prop"
    "product_prop.mk"
)

for file in "${PROP_FILES[@]}"; do
    if [ -f "${DEVICE_PATH}/${file}" ]; then
        echo "  ✓ ${file}"
    else
        echo "  ✗ Missing: ${file}"
        exit 1
    fi
done
echo ""

echo "=========================================="
echo "  All verification tests passed! ✓"
echo "=========================================="
echo ""
echo "Device tree is ready for:"
echo "  ✓ Recovery image builds"
echo "  ✓ OTA updates (A/B)"
echo "  ✓ AVB signing"
echo "  ✓ SELinux policy enforcement"
echo "  ✓ Proprietary file extraction"
echo ""
exit 0
