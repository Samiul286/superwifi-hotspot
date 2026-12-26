<div align="center">

# SuperWiFi (`v11.14-replica`)

**Self-hosted WiFi hotspot management, prepaid voucher billing, subscriber accounts, live monitoring, statistics & finance, and printable card designer for OpenWrt routers.**

[Install](#install-in-one-line) · [Features](#features) · [sw CLI](docs/SW_CLI.md) · [Dashboard](docs/DASHBOARD.md) · [Releases](https://github.com/Samiul286/superwifi-hotspot/releases)

</div>

---

## Install in one line

SSH into your OpenWrt router as `root`, then run:

```sh
wget -qO- https://raw.githubusercontent.com/Samiul286/superwifi-hotspot/main/install.sh | sh
```

The installer detects your CPU architecture (`armv7`, `arm64`, or `x86_64`), verifies the SHA-256 checksum against `SHA256SUMS`, installs `superwifid` + `sw` CLI + portal assets + `procd` init & hotplug scripts, and enables the service.

| | |
|---|---|
| **Routers** | OpenWrt (ARMv7, ARM64, x86_64), 128 MB RAM or more |
| **Builds** | `superwifi-linux-armv7.tar.gz`, `superwifi-linux-arm64.tar.gz`, `superwifi-linux-x86_64.tar.gz` |
| **Not yet** | 32-bit MIPS routers |

> [!NOTE]
> This repository hosts compiled OpenWrt builds, installer script, and documentation for the **`v11.14-replica`** build.
> Source code is maintained separately in a private repository.

> [!TIP]
> **`install.sh` is BusyBox-safe** (uses `mkdir -p`, `cp`, `chmod`, atomic `mv`, and installs `tc-full`, `ip-full`, `conntrack`, `kmod-ifb`, `kmod-sched-core`, `kmod-sched` via `apk` or `opkg`). After installing, run **`sw setup`** to configure your LAN, generate HTTPS certs, load `nftables` (`superwifi`, `forward_guard`, `dns_guard`, `captive_http`, `admin_guard`) + `tc` HTB/`ifb4<lan>` shaping + `dnsmasq` Option 114/family filter, and start the service.

---

## Features

- **Prepaid Cards & Batches:** Create up to 1,000 cards per batch with 4–16 digit codes, single-device MAC lock, pause/revoke/reset-device, and batch cost/profit tracking.
- **Card Designer & Printing:** A4 layouts (10 to 50 cards per sheet), custom frames, colors, background image/logo, browser print & PDF export.
- **Subscribers & Multi-Device Binding:** Username/password accounts, multiple quota grants (earliest-expiry-first deduction), primary/secondary device roles, 4-digit binding codes, encrypted password copy for WhatsApp sharing.
- **Packages & Weekly Schedules:** Data quota, validity, download/upload limits, price, and allow-list day/time schedules.
- **Live Monitoring & Restrictions:** Active sessions, one-tap kick, MAC/card/subscriber bans with expiry and reason.
- **Statistics & Finance:** Today / 7d / 30d / Month reports, daily charts, usage by package, peak hours heatmap, top users, recurring fixed monthly costs, immutable `money_entry` double-entry ledger, and net profit.
- **9 Light & Dark Themes + Arabic/English RTL:** `latte`, `pistachio`, `berry`, `terrace`, `olive`, `pearl`, `lagoon`, `garden`, `lavender`.
- **Team Roles (RBAC):** `owner`, `operator`, and `viewer` accounts with bcrypt passwords, cookie sessions, and CSRF protection.
- **Customer Captive Portal:** One-tap return for remembered devices, live data/time SVG rings, devices & quotas tabs, scrolling reminder ticker, Taafi breathing page, RFC 8908 `/api/capport`.

---

## Documentation

- [Installation, upgrade and removal](docs/INSTALL.md)
- [The `sw` command-line tool](docs/SW_CLI.md)
- [Dashboard access & features](docs/DASHBOARD.md)

## Quick commands

```sh
sw status                       # service state & active sessions
sw doctor                       # check database, clock, platform & admins
sw admins set <username> owner  # add a dashboard owner or reset password
sw flush                        # checkpoint SQLite WAL immediately
sw backup on                    # enable daily database backup
/etc/init.d/superwifi restart   # restart the service
```
