#!/data/data/com.termux/files/usr/bin/bash
# WIFITE KernelSU-aware Android diagnostics
# Read-only: no scanning, packet capture, AP disruption, or credential operations.
set -u

section() { printf '\n===== %s =====\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }

section "WIFITE — KERNELSU / DEVICE AUDIT"
printf 'Timestamp: '; date 2>/dev/null || echo unavailable

section "DEVICE"
for key in ro.product.manufacturer ro.product.model ro.product.device ro.build.version.release ro.build.version.sdk ro.product.cpu.abi; do
  if have getprop; then printf '%s: %s\n' "$key" "$(getprop "$key")"; fi
done
printf 'Kernel: '; uname -r 2>/dev/null || echo unavailable
printf 'Architecture: '; uname -m 2>/dev/null || echo unavailable

section "ROOT PRIVILEGE"
uid="$(id -u 2>/dev/null || echo unknown)"
printf 'Current UID: %s\n' "$uid"
if [ "$uid" = "0" ]; then
  echo "Current process already has root privileges."
elif have su && su -c id 2>/dev/null | grep -q 'uid=0'; then
  echo "Root command works through su."
else
  echo "No root shell available to this process."
  echo "Open Termux in KernelSU and grant its root request if you intend to run privileged diagnostics."
fi

section "KERNELSU INDICATORS"
ksu_found=0
for path in /data/adb/ksu /data/adb/ksud /data/adb/ksu/bin/ksud /data/adb/modules; do
  if [ -e "$path" ]; then printf 'Found: %s\n' "$path"; ksu_found=1; fi
done
if have ksud; then
  echo "ksud executable: found"
  ksud -V 2>/dev/null || true
fi
if [ "$ksu_found" -eq 0 ] && ! have ksud; then
  echo "KernelSU files were not visible to this shell. This does not prove KernelSU is absent."
fi

section "WIFI INTERFACES"
if have ip; then
  ip -brief link 2>/dev/null | grep -Ei 'wlan|wifi|wl' || echo "No obvious Wi-Fi interface listed."
elif [ -d /sys/class/net ]; then
  found=0
  for p in /sys/class/net/*; do
    n="${p##*/}"
    case "$n" in wlan*|wifi*|wl*) echo "$n"; found=1;; esac
  done
  [ "$found" -eq 1 ] || echo "No obvious Wi-Fi interface found."
else
  echo "Interface information unavailable."
fi

section "WIFI DRIVER HINTS"
for p in /sys/class/net/wlan*/device/uevent /sys/class/net/wlan*/device/modalias /sys/class/net/wlan*/device/driver; do
  if [ -e "$p" ] || [ -L "$p" ]; then
    printf '%s: ' "$p"
    readlink -f "$p" 2>/dev/null || cat "$p" 2>/dev/null || true
  fi
done
if have getprop; then
  for key in vendor.wlan.driver.version wlan.driver.status; do
    val="$(getprop "$key")"
    [ -n "$val" ] && printf '%s: %s\n' "$key" "$val"
  done
fi

section "AVAILABLE DIAGNOSTIC UTILITIES"
for tool in iw ip rfkill lsusb getprop su ksud; do
  if have "$tool"; then printf '%s: available\n' "$tool"; else printf '%s: missing\n' "$tool"; fi
done

section "WIRELESS CAPABILITY (PASSIVE QUERY ONLY)"
if have iw; then
  iw list 2>/dev/null | grep -E 'Supported interface modes|\* monitor|Band ' -A 8 | head -n 40 || \
    echo "Driver did not expose capability details."
else
  echo "'iw' not installed; capability cannot be assessed."
fi

section "IMPORTANT"
echo "KernelSU grants privilege; it does not add monitor mode or packet injection."
echo "Those features require compatible chipset, kernel driver, and firmware."
echo "This audit does not scan nearby networks or perform attack operations."
echo "Do not publish logs containing serial numbers, MAC addresses, or private network details."

echo
echo "WIFITE audit finished."
