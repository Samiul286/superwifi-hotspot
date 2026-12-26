# Installation

## Requirements

- OpenWrt router with **ARMv7**, **ARM64**, or **x86_64** CPU (`uname -m` → `armv7l`, `aarch64`, `x86_64`)
- 128 MB RAM or more
- Internet on WAN (to install `tc-full`, `ip-full`, `conntrack`, `kmod-ifb`, `kmod-sched-core`, `kmod-sched`)
- SSH access as `root` from your management phone or laptop

## 1. Install (One-line)

```sh
wget -qO- https://raw.githubusercontent.com/Samiul286/superwifi-hotspot/main/install.sh | sh
```

To install a specific release:

```sh
wget -qO- https://raw.githubusercontent.com/Samiul286/superwifi-hotspot/main/install.sh | SW_VERSION=v11.14-replica sh
```

Uses BusyBox-compatible `mkdir -p`, `cp`, `chmod`, and atomic `mv` (no `coreutils-install` required). Nothing about your network changes until you run `sw setup`.

## 2. Set up & start hotspot

```sh
sw setup
```

`sw setup`:
- Auto-detects `br-lan`, router IP, subnet, and your management MAC (from `$SSH_CLIENT` + `/proc/net/arp`).
- Prompts for your **network name**, **owner username**, and **password** (8–72 chars).
- Writes `/etc/bago/node.json`, creates your network & owner account (**no demo data**), and generates a local ECDSA CA + TLS cert (`admin-ca.crt`, `admin-tls.crt`).
- Disables `flow_offloading` so `tc` HTB shaping & byte counters see every packet.
- Loads `nftables` (`superwifi`, `forward_guard`, `dns_guard`, `captive_http`, `admin_guard`), `tc` HTB + `ifb4<lan>` shaping, and `/etc/dnsmasq.d/superwifi-captive.conf` (Option 114 + `login.net`).
- Enables and starts `/etc/init.d/superwifi` (rolls back automatically if startup fails).

Non-interactive setup:

```sh
printf '%s\n' 'a-long-password' | sw setup --yes --name "Sunrise WiFi" --admin-user owner --admin-mac aa:bb:cc:dd:ee:ff
```

Pause hotspot (allow everyone without cards, keep data):

```sh
sw setup off
```

## Manual install

Download `superwifi-linux-<cpu>.tar.gz` and `SHA256SUMS` from [Releases](https://github.com/Samiul286/superwifi-hotspot/releases):

```sh
sha256sum -c SHA256SUMS
tar -xzf superwifi-linux-<cpu>.tar.gz -C /tmp
mkdir -p /usr/sbin /etc/bago/data /usr/share/bago /etc/hotplug.d/iface /etc/hotplug.d/ntp /etc/dnsmasq.d /var/run/bago
cp /tmp/superwifi/bin/superwifid /usr/sbin/superwifid && chmod 755 /usr/sbin/superwifid
ln -sf /usr/sbin/superwifid /usr/sbin/sw
rm -rf /usr/share/bago/portal && cp -r /tmp/superwifi/portal /usr/share/bago/portal
cp /tmp/superwifi/files/superwifi.init /etc/init.d/superwifi && chmod 755 /etc/init.d/superwifi
cp /tmp/superwifi/files/99-superwifi.hotplug /etc/hotplug.d/iface/99-superwifi && chmod 755 /etc/hotplug.d/iface/99-superwifi
cp /tmp/superwifi/files/ntp-hotplug /etc/hotplug.d/ntp/20-bago && chmod 755 /etc/hotplug.d/ntp/20-bago
sw setup
```

## Uninstall

```sh
wget -qO- https://raw.githubusercontent.com/Samiul286/superwifi-hotspot/main/install.sh | sh -s -- --uninstall
```

To also delete `/etc/bago` data:

```sh
wget -qO- https://raw.githubusercontent.com/Samiul286/superwifi-hotspot/main/install.sh | sh -s -- --uninstall --purge
```

## Installed paths

| Path | Purpose |
|---|---|
| `/usr/sbin/superwifid` | Main daemon |
| `/usr/sbin/sw` | CLI symlink to `superwifid` |
| `/etc/init.d/superwifi` | OpenWrt `procd` init script |
| `/etc/bago/node.json` | Node configuration |
| `/etc/bago/data/runtime.db` | SQLite database |
| `/etc/bago/data/admin-ca.crt` / `admin-tls.crt` | Local CA & HTTPS dashboard certificate |
| `/etc/dnsmasq.d/superwifi-captive.conf` | Option 114 & `login.net` discovery |
| `/etc/dnsmasq.d/superwifi-family.conf` | Family filter DNS rules (when enabled) |
| `/usr/share/bago/portal/` | Customer portal files |
