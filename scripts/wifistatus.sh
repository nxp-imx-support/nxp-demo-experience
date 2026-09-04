#!/bin/bash

#
# Copyright 2026 NXP
# SPDX-License-Identifier: BSD-3-Clause
#
# WiFi Status Script for NXP i.MX boards
#

set -euo pipefail

export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

WIFI_INTERFACE="${1:-mlan0}"

# Check if connected
if [ -f /tmp/wifi_current_ssid ]; then
    SSID=$(cat /tmp/wifi_current_ssid) || true
    IP=$(ip addr show "$WIFI_INTERFACE" 2>/dev/null | grep "inet " | awk '{print $2}' | cut -d/ -f1) || true

    if [ -n "$IP" ]; then
        echo "CONNECTED:$SSID:$IP"
        exit 0
    fi
fi

echo "DISCONNECTED"
exit 1