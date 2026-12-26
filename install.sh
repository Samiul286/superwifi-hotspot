#!/bin/sh
# SuperWiFi Replica installer for OpenWrt.
#
#   wget -qO- https://raw.githubusercontent.com/Samiul286/superwifi-hotspot/main/install.sh | sh
#
# Options:
#   SW_VERSION=v11.14-replica   install a specific release instead of latest
# Uninstall:
#   ... | sh -s -- --uninstall          (keeps your data in /etc/bago)
#   ... | sh -s -- --uninstall --purge  (also deletes /etc/bago)
set -eu
main() {
REPO=${SW_REPO:-Samiul286/superwifi-hotspot}
VERSION=${SW_VERSION:-latest}
if [ -n "${SW_BASE_URL:-}" ]; then BASE=$SW_BASE_URL
elif [ "$VERSION" = latest ]; then BASE="https://github.com/$REPO/releases/latest/download"
else BASE="https://github.com/$REPO/releases/download/$VERSION"; fi

say() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31mxx\033[0m %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" = 0 ] || die "run this as root on the router"
[ -f /etc/openwrt_release ] || die "this installer is for OpenWrt routers"

if [ "${1:-}" = --uninstall ]; then
	shift
	say "Stopping and removing SuperWiFi"
	/etc/init.d/superwifi stop 2>/dev/null || true
	/etc/init.d/superwifi disable 2>/dev/null || true
	rm -f /usr/sbin/superwifid /usr/sbin/sw /etc/init.d/superwifi /etc/hotplug.d/iface/99-superwifi /etc/hotplug.d/ntp/20-bago
	rm -rf /usr/share/bago/portal
	if [ "${1:-}" = --purge ]; then
		rm -rf /etc/bago
		say "Removed data in /etc/bago."
	else
		say "Data kept in /etc/bago."
	fi
	say "SuperWiFi is removed."
	exit 0
fi

case "$(uname -m)" in
	armv7*) ARCH=armv7 ;;
	aarch64|arm64) ARCH=arm64 ;;
	x86_64|amd64) ARCH=x86_64 ;;
	mips*) die "MIPS routers are not supported yet (ARMv7, ARM64 and x86_64 are)." ;;
	*) die "unsupported CPU: $(uname -m)" ;;
esac

MEM=$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo)
[ "$MEM" -ge 100 ] || say "only ${MEM} MiB RAM: 128 MiB or more is recommended"

fetch() {
	if command -v curl >/dev/null 2>&1; then curl -fsSL -o "$2" "$1"
	else wget -q -O "$2" "$1"; fi
}

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
FILE=superwifi-linux-$ARCH.tar.gz

say "Downloading $FILE ($VERSION)"
fetch "$BASE/$FILE" "$TMP/$FILE" || die "download failed: $BASE/$FILE"
fetch "$BASE/SHA256SUMS" "$TMP/SHA256SUMS" || die "download failed: SHA256SUMS"
(cd "$TMP" && grep " $FILE\$" SHA256SUMS | sha256sum -c - >/dev/null) || die "checksum mismatch: download corrupted"

say "Extracting and installing"
tar -xzf "$TMP/$FILE" -C "$TMP"
install -d /usr/sbin /etc/bago/data /usr/share/bago/portal /etc/hotplug.d/iface /etc/hotplug.d/ntp /var/run/bago
install -m 755 "$TMP/superwifi/bin/superwifid" /usr/sbin/superwifid
ln -sf /usr/sbin/superwifid /usr/sbin/sw
if [ -d "$TMP/superwifi/portal" ]; then
	rm -rf /usr/share/bago/portal
	cp -r "$TMP/superwifi/portal" /usr/share/bago/portal
fi
[ -f "$TMP/superwifi/files/superwifi.init" ] && install -m 755 "$TMP/superwifi/files/superwifi.init" /etc/init.d/superwifi
[ -f "$TMP/superwifi/files/99-superwifi.hotplug" ] && install -m 755 "$TMP/superwifi/files/99-superwifi.hotplug" /etc/hotplug.d/iface/99-superwifi
[ -f "$TMP/superwifi/files/ntp-hotplug" ] && install -m 755 "$TMP/superwifi/files/ntp-hotplug" /etc/hotplug.d/ntp/20-bago

/etc/init.d/superwifi enable 2>/dev/null || true
say "Installed! Run: sw status"
}
main "$@"
