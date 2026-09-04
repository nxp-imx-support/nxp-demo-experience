#!/bin/bash

#
# Copyright 2026 NXP
# SPDX-License-Identifier: BSD-3-Clause
#
# WiFi Connection Script for NXP i.MX boards
#

set -euo pipefail
umask 077

export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

LOGFILE="/tmp/wificonnect.log"
exec > "$LOGFILE" 2>&1

SSID="${1:-}"
WIFI_PWD="${2:-}"
WIFI_INTERFACE="${3:-mlan0}"  # Default to mlan0, can override

# Private, non-predictable wpa_supplicant config file (may contain key material)
WPA_CONF="$(mktemp /tmp/wifiap.XXXXXX)"
chmod 0600 "$WPA_CONF"
trap 'rm -f "$WPA_CONF"' EXIT INT TERM

echo "=== Wi-Fi Connect Script Started: $(date) ==="
echo "User: $(whoami)"
echo "SSID: $SSID"
echo "Interface: $WIFI_INTERFACE"

# Load WiFi module if not loaded
if ! lsmod | grep -q moal; then
    echo "Loading WiFi module..."
    modprobe moal mod_para=nxp/wifi_mod_para.conf
    sleep 2
fi

# Generate wpa_supplicant config
if [ -n "$WIFI_PWD" ]; then
    echo "Generating WPA config..."
    wpa_passphrase "$SSID" "$WIFI_PWD" > "$WPA_CONF"
else
    echo "Generating open network config..."
    cat > "$WPA_CONF" << EOF
network={
    ssid="$SSID"
    key_mgmt=NONE
}
EOF
fi

# Stop any existing wpa_supplicant
killall wpa_supplicant 2>/dev/null || true
sleep 1

# Start wpa_supplicant
echo "Starting wpa_supplicant..."
wpa_supplicant -B -i "$WIFI_INTERFACE" -c "$WPA_CONF"

# Wait for connection
sleep 10

# Get IP via DHCP
echo "Requesting IP address..."
udhcpc -i "$WIFI_INTERFACE" || true
sleep 3

# Set DNS
echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Check if connected
if ip addr show "$WIFI_INTERFACE" | grep -q "inet "; then
    IP=$(ip addr show "$WIFI_INTERFACE" | grep "inet " | awk '{print $2}' | cut -d/ -f1)
    echo "SUCCESS: Connected to $SSID with IP $IP"
    echo "$SSID" > /tmp/wifi_current_ssid
    exit 0
else
    echo "ERROR: Failed to get IP address"
    exit 1
fi