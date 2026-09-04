#!/bin/bash

#
# Copyright 2026 NXP
# SPDX-License-Identifier: BSD-3-Clause
#
# WiFi Disconnect Script for NXP i.MX boards
#

set -euo pipefail

export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

WIFI_INTERFACE="${1:-mlan0}"

echo "Disconnecting WiFi..."

# Stop wpa_supplicant
killall wpa_supplicant 2>/dev/null || true

# Stop DHCP client
killall udhcpc 2>/dev/null || true

# Bring interface down and up
ip link set "$WIFI_INTERFACE" down || true
sleep 1
ip link set "$WIFI_INTERFACE" up || true

# Clear current SSID
rm -f /tmp/wifi_current_ssid

echo "Disconnected"