#!/bin/bash
#
# AVB (Android Verified Boot) signing helper script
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

ANDROID_ROOT="${ANDROID_ROOT:-$PWD/../../..}"
AVB_TOOL="${ANDROID_ROOT}/external/avb/avbtool.py"
KEY_PATH="${ANDROID_ROOT}/external/avb/test/data/testkey_rsa4096.pem"
ALGORITHM="SHA256_RSA4096"

if [ "$#" -lt 2 ]; then
    echo "Usage: $0 <image_file> <partition_name>"
    echo "Example: $0 boot.img boot"
    exit 1
fi

IMAGE_FILE="$1"
PARTITION_NAME="$2"

if [ ! -f "${IMAGE_FILE}" ]; then
    echo "Error: Image file ${IMAGE_FILE} not found"
    exit 1
fi

if [ ! -f "${AVB_TOOL}" ]; then
    echo "Error: avbtool not found at ${AVB_TOOL}"
    exit 1
fi

echo "Signing ${IMAGE_FILE} for partition ${PARTITION_NAME}..."

python "${AVB_TOOL}" add_hash_footer \
    --image "${IMAGE_FILE}" \
    --partition_name "${PARTITION_NAME}" \
    --key "${KEY_PATH}" \
    --algorithm "${ALGORITHM}"

echo "Successfully signed ${IMAGE_FILE}"
