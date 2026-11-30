#!/data/data/com.termux/files/usr/bin/bash
# WIFITE device-audit.sh
# Read-only Android / Termux diagnostics. No network scanning or attack actions.

set -u

section() { printf '\n===== %s =====\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }

section "WIFITE — DEVICE AUDIT"
printf 'Date: '; date 2>/dev/null || echo "unavailable"

section "ANDROID"
for key in ro.product.manufacturer ro.product.model ro.build.version.release ro.build.version.sdk ro.product.cpu.abi; do
  if have getprop; then
    printf '%s: ' "$key"
    getprop "$key"
  fi
done

section "ROOT"
if [ "$(id -u 2>/dev/null || echo 99999)" = "0" ]; then
  echo "Current shell: root"
elif have su && su -c id >/dev/null 2>&1; then
  echo "su is available (root command succeeded)"
else
  echo "No working root shell detected"
fi

section "KERNEL"
uname -a 2>/dev/null || echo "Kernel information unavailable"

section "WIRELESS INTERFACES"
if have ip; then
  ip -brief link 2>/dev/null | grep -Ei 'wlan|wifi|wl' || echo "No obvious Wi-Fi interface listed by ip"
elif [ -d /sys/class/net ]; then
  found=0
  for iface in /sys/class/net/*; do
    name="${iface##*/}"
    case "$name" in
      wlan*|wifi*|wl*) echo "$name"; found=1 ;;
    esac
  done
  [ "$found" -eq 1 ] || echo "No obvious Wi-Fi interface found"
else
  echo "Interface listing unavailable"
fi

section "WIRELESS TOOLS"
for tool in iw iwconfig rfkill lsusb getprop su; do
  if have "$tool"; then
    printf '%s: found\n' "$tool"
  else
    printf '%s: not found\n' "$tool"
  fi
done

section "DRIVER / MODULE HINTS"
if [ -d /sys/module ]; then
  find /sys/module -maxdepth 1 -mindepth 1 -type d 2>/dev/null \
    | sed 's#^.*/##' | grep -Ei 'wlan|wifi|wmt|cfg80211|mac80211|mtk|mediatek|ath|brcm|rtl' \
    | sort -u || echo "No matching loaded module names exposed"
else
  echo "/sys/module unavailable"
fi

section "CAPABILITY CHECK"
if have iw; then
  echo "iw exists. Interface capability details depend on driver permissions and support."
  iw list 2>/dev/null | grep -E 'Supported interface modes|\* monitor|Band ' -A 8 | head -n 40 || \
    echo "Driver did not expose capability details to this shell"
else
  echo "iw is not installed; monitor-mode capability cannot be assessed here."
fi

section "LIMITATIONS"
echo "Root access does not guarantee monitor mode or packet injection."
echo "Chipset, kernel driver, firmware, and adapter support determine those capabilities."
echo "This script is read-only and does not interact with nearby access points."

echo
echo "Audit complete."
