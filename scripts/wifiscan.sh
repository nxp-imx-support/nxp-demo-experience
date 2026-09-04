#!/bin/bash

#
# Copyright 2026 NXP
# SPDX-License-Identifier: BSD-3-Clause
#
# WiFi Scan Script for NXP i.MX boards
#

set -euo pipefail

export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

WIFI_INTERFACE="${1:-mlan0}"
LOGFILE="/tmp/wifiscan.log"
exec 2>"$LOGFILE"

echo "=== WiFi Scan Started: $(date) ===" >&2
echo "Interface: $WIFI_INTERFACE" >&2

# Load WiFi module if not loaded
if ! lsmod | grep -q moal; then
    echo "Loading WiFi module..." >&2
    modprobe moal mod_para=nxp/wifi_mod_para.conf 2>&1 >&2 || true
    sleep 2
fi

# Bring interface up
ip link set "$WIFI_INTERFACE" up 2>&1 >&2 || true
sleep 1

# Check if iw is available
if ! which iw > /dev/null 2>&1; then
    echo "ERROR: iw command not found" >&2
    exit 1
fi

# Scan using iw
echo "Scanning..." >&2
EXIT_CODE=0
SCAN_OUTPUT="$(iw dev "$WIFI_INTERFACE" scan 2>&1)" || EXIT_CODE=$?
printf '%s\n' "$SCAN_OUTPUT"

echo "Scan completed with exit code: $EXIT_CODE" >&2
exit $EXIT_CODE
