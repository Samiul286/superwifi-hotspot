# Installation

## Requirements

- OpenWrt router with **ARMv7**, **ARM64**, or **x86_64** CPU (`uname -m` → `armv7l`, `aarch64`, `x86_64`)
- 128 MB RAM or more
- SSH access as `root`

## One-line install

```sh
wget -qO- https://raw.githubusercontent.com/Samiul286/superwifi-hotspot/main/install.sh | sh
```

To install a specific release:

```sh
wget -qO- https://raw.githubusercontent.com/Samiul286/superwifi-hotspot/main/install.sh | SW_VERSION=v11.14-replica sh
```

## Manual install

Download `superwifi-linux-<cpu>.tar.gz` and `SHA256SUMS` from [Releases](https://github.com/Samiul286/superwifi-hotspot/releases), verify the checksum, copy to `/tmp/`, and install:

```sh
sha256sum -c SHA256SUMS
tar -xzf superwifi-linux-<cpu>.tar.gz -C /tmp
install -m 755 /tmp/superwifi/bin/superwifid /usr/sbin/superwifid
ln -sf /usr/sbin/superwifid /usr/sbin/sw
cp -r /tmp/superwifi/portal /usr/share/bago/portal
install -m 755 /tmp/superwifi/files/superwifi.init /etc/init.d/superwifi
install -m 755 /tmp/superwifi/files/99-superwifi.hotplug /etc/hotplug.d/iface/99-superwifi
install -m 755 /tmp/superwifi/files/ntp-hotplug /etc/hotplug.d/ntp/20-bago
/etc/init.d/superwifi enable
/etc/init.d/superwifi start
```

## Initialize network & owner account

```sh
sw init "My WiFi" Africa/Cairo EGP
sw admins set owner owner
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
| `/usr/share/bago/portal/` | Customer portal files |
