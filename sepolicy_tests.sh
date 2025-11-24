#!/bin/bash
#
# SEPolicy validation and testing script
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
SEPOLICY_DIRS=(
    "${DEVICE_PATH}/sepolicy/private"
    "${DEVICE_PATH}/sepolicy/public"
    "${DEVICE_PATH}/sepolicy/vendor"
)

echo "=========================================="
echo "    SEPolicy Validation Tests"
echo "=========================================="
echo ""

# Test 1: Check if sepolicy directories exist
echo "[TEST 1] Checking SEPolicy directory structure..."
for dir in "${SEPOLICY_DIRS[@]}"; do
    if [ -d "$dir" ]; then
        echo "  ✓ Found: $dir"
    else
        echo "  ✗ Missing: $dir"
        exit 1
    fi
done
echo ""

# Test 2: Check for required SEPolicy files
echo "[TEST 2] Checking required SEPolicy files..."
REQUIRED_FILES=(
    "sepolicy/private/file_contexts"
    "sepolicy/private/genfs_contexts"
    "sepolicy/private/service_contexts"
)

for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "${DEVICE_PATH}/${file}" ]; then
        echo "  ✓ Found: ${file}"
    else
        echo "  ✗ Missing: ${file}"
        exit 1
    fi
done
echo ""

# Test 3: Validate file_contexts syntax
echo "[TEST 3] Validating file_contexts syntax..."
for dir in "${SEPOLICY_DIRS[@]}"; do
    if [ -f "${dir}/file_contexts" ]; then
        # Basic syntax check: each line should have at least 2 fields
        while IFS= read -r line; do
            # Skip empty lines and comments
            [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue
            
            # Check if line has at least path and context
            if ! echo "$line" | grep -qE '^[^[:space:]]+[[:space:]]+u:object_r:[^:]+:s0'; then
                echo "  ✗ Invalid line in ${dir}/file_contexts: $line"
                exit 1
            fi
        done < "${dir}/file_contexts"
        echo "  ✓ ${dir}/file_contexts syntax OK"
    fi
done
echo ""

# Test 4: Check for .te files in public directory
echo "[TEST 4] Checking type enforcement files..."
TE_COUNT=$(find "${DEVICE_PATH}/sepolicy/public" -name "*.te" | wc -l)
if [ "$TE_COUNT" -gt 0 ]; then
    echo "  ✓ Found $TE_COUNT .te files in sepolicy/public"
    find "${DEVICE_PATH}/sepolicy/public" -name "*.te" -exec echo "    - {}" \;
else
    echo "  ⚠ No .te files found in sepolicy/public (this may be intentional)"
fi
echo ""

# Test 5: Validate genfs_contexts syntax
echo "[TEST 5] Validating genfs_contexts syntax..."
if [ -f "${DEVICE_PATH}/sepolicy/private/genfs_contexts" ]; then
    while IFS= read -r line; do
        # Skip empty lines and comments
        [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue
        
        # Check if line starts with genfscon
        if ! echo "$line" | grep -qE '^genfscon[[:space:]]'; then
            echo "  ✗ Invalid line in genfs_contexts: $line"
            exit 1
        fi
    done < "${DEVICE_PATH}/sepolicy/private/genfs_contexts"
    echo "  ✓ genfs_contexts syntax OK"
fi
echo ""

# Test 6: Check for context overlaps (basic check)
echo "[TEST 6] Checking for obvious context issues..."
CONTEXT_FILES=$(find "${DEVICE_PATH}/sepolicy" -name "*_contexts")
for file in $CONTEXT_FILES; do
    # Check for duplicate lines (which might indicate conflicts)
    DUPLICATES=$(sort "$file" | grep -v '^#' | grep -v '^[[:space:]]*$' | uniq -d)
    if [ -n "$DUPLICATES" ]; then
        echo "  ⚠ Potential duplicate entries in $file:"
        echo "$DUPLICATES" | sed 's/^/    /'
    else
        echo "  ✓ No obvious duplicates in $(basename $file)"
    fi
done
echo ""

echo "=========================================="
echo "  All SEPolicy tests passed! ✓"
echo "=========================================="
exit 0
