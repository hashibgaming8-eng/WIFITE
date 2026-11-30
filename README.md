# WIFITE — Rooted Android Wi-Fi Lab Toolkit

**A community-built toolkit for diagnosing Android Wi-Fi hardware and auditing networks you own or are explicitly authorized to test.**

> **Status:** Early development. This repository is not yet a port of Wifite2 and does not claim that every Android device supports monitor mode or packet injection.

## Project direction

WIFITE is being developed as a rooted-Android companion for wireless lab work. The first milestone is device and adapter diagnostics; later features will be added only where they can be tested safely and documented accurately.

### Current scope

- Detect Android / Termux environment and root availability
- Report Wi-Fi interfaces and driver information exposed by the device
- Check for common wireless capabilities when the required system tools exist
- Produce a diagnostic report without connecting to, disrupting, or attacking nearby networks

### Planned milestones

1. Android environment and root diagnostics
2. Wireless interface / chipset capability report
3. Authorized lab inventory and passive diagnostics
4. Documentation for compatible external USB Wi-Fi adapters
5. Carefully scoped authorized-audit workflows

## Important hardware limitation

Root access alone does **not** enable monitor mode or packet injection. These depend on the Wi-Fi chipset, kernel driver, firmware, and sometimes an external USB adapter. Android phone internal Wi-Fi support varies by device and ROM.

## Quick start (Termux)

Install Termux from a trusted source, then run:

```sh
pkg update
pkg install git
git clone https://github.com/hashibgaming8-eng/WIFITE.git
cd WIFITE
bash scripts/device-audit.sh
```

The diagnostic script is read-only. It does not scan for targets, capture handshakes, deauthenticate clients, or attempt password recovery.

## Legal and safety boundary

Use this project only on networks you own or where you have explicit permission to perform testing. Do not use it to access, disrupt, or collect credentials from third-party networks.

Never commit Wi-Fi passwords, tokens, private keys, personal data, or sensitive packet captures to this public repository.

## Upstream acknowledgement

This project takes inspiration from [Wifite2](https://github.com/derv82/wifite2), an existing wireless-auditing project distributed under **GNU GPL-2.0**. WIFITE is a separate project at this stage; no Wifite2 source files have been copied into this initial scaffold. If GPL-licensed source is incorporated later, its copyright notices, license text, and modification notices will be preserved.

## Contributing

Please include device model, Android version, chipset, kernel version, and exact command output when reporting compatibility issues. Remove identifying information before posting logs.

## License

The original diagnostic scaffold in this repository is offered under the MIT License. Any future imported or adapted third-party components retain their own applicable licenses. See `THIRD_PARTY_NOTICES.md`.
