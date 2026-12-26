#!/bin/sh
# SuperWiFi Replica installer for OpenWrt.
#
#   wget -qO- https://raw.githubusercontent.com/Samiul286/superwifi-hotspot/main/install.sh | sh
#
# It downloads the build, verifies SHA-256, installs required OpenWrt packages
# and files without changing your network settings until you run:
#   sw setup
#
# Options:
#   SW_VERSION=v11.14-replica   install a specific release instead of latest
# Uninstall:
#   ... | sh -s -- --uninstall          (keeps your data in /etc/bago)
#   ... | sh -s -- --uninstall --purge  (also deletes /etc/bago)
set -eu
# Everything runs inside main() so a piped script is read completely before it starts.
main() {
REPO=${SW_REPO:-Samiul286/superwifi-hotspot}
VERSION=${SW_VERSION:-latest}
if [ -n "${SW_BASE_URL:-}" ]; then BASE=$SW_BASE_URL
elif [ "$VERSION" = latest ]; then BASE="https://github.com/$REPO/releases/latest/download"
else BASE="https://github.com/$REPO/releases/download/$VERSION"; fi

say() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31mxx\033[0m %s\n' "$*" >&2; exit 1; }

put_exec() {
	cp "$1" "$2.new"
	chmod 755 "$2.new"
	mv -f "$2.new" "$2"
}

[ "$(id -u)" = 0 ] || die "run this as root on the router"
[ -f /etc/openwrt_release ] || die "this installer is for OpenWrt routers"

if [ "${1:-}" = --uninstall ]; then
	shift
	say "Stopping and removing SuperWiFi"
	if [ -x /usr/sbin/sw ]; then
		/usr/sbin/sw setup off >/dev/null 2>&1 || true
	fi
	/etc/init.d/superwifi stop 2>/dev/null || true
	/etc/init.d/superwifi disable 2>/dev/null || true
	nft delete table inet superwifi 2>/dev/null || true
	nft delete table inet superwifi_dns 2>/dev/null || true
	nft delete table inet superwifi_boot 2>/dev/null || true
	rm -f /etc/dnsmasq.d/superwifi-captive.conf /etc/dnsmasq.d/superwifi-family.conf
	/etc/init.d/dnsmasq restart >/dev/null 2>&1 || true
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

install_pkgs() {
	PKGS="tc-full ip-full conntrack kmod-ifb kmod-sched-core kmod-sched"
	MISSING=""
	for p in $PKGS; do
		if command -v apk >/dev/null 2>&1; then
			apk info -e "$p" >/dev/null 2>&1 || MISSING="$MISSING $p"
		elif command -v opkg >/dev/null 2>&1; then
			opkg status "$p" 2>/dev/null | grep -q "Status:.*installed" || MISSING="$MISSING $p"
		fi
	done
	if [ -n "$MISSING" ]; then
		say "Installing OpenWrt packages:$MISSING"
		if command -v apk >/dev/null 2>&1; then
			apk update >/dev/null 2>&1 || true
			# shellcheck disable=SC2086
			apk add $MISSING || say "warning: some packages failed to install ($MISSING); shaping/conntrack may need manual install"
		elif command -v opkg >/dev/null 2>&1; then
			opkg update >/dev/null 2>&1 || true
			# shellcheck disable=SC2086
			opkg install $MISSING || say "warning: some packages failed to install ($MISSING); shaping/conntrack may need manual install"
		fi
	fi
}

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
FILE=superwifi-linux-$ARCH.tar.gz

say "Downloading $FILE ($VERSION)"
fetch "$BASE/$FILE" "$TMP/$FILE" || die "download failed: $BASE/$FILE"
fetch "$BASE/SHA256SUMS" "$TMP/SHA256SUMS" || die "download failed: SHA256SUMS"
(cd "$TMP" && grep " $FILE\$" SHA256SUMS | sha256sum -c - >/dev/null) || die "checksum mismatch: download corrupted"

install_pkgs

say "Extracting and installing"
tar -xzf "$TMP/$FILE" -C "$TMP"
mkdir -p /usr/sbin /etc/bago/data /usr/share/bago /etc/hotplug.d/iface /etc/hotplug.d/ntp /etc/dnsmasq.d /var/run/bago
put_exec "$TMP/superwifi/bin/superwifid" /usr/sbin/superwifid
ln -sf /usr/sbin/superwifid /usr/sbin/sw
if [ -d "$TMP/superwifi/portal" ]; then
	rm -rf /usr/share/bago/portal.new /usr/share/bago/portal
	cp -r "$TMP/superwifi/portal" /usr/share/bago/portal.new
	mv -f /usr/share/bago/portal.new /usr/share/bago/portal
fi
[ -f "$TMP/superwifi/files/superwifi.init" ] && put_exec "$TMP/superwifi/files/superwifi.init" /etc/init.d/superwifi
[ -f "$TMP/superwifi/files/99-superwifi.hotplug" ] && put_exec "$TMP/superwifi/files/99-superwifi.hotplug" /etc/hotplug.d/iface/99-superwifi
[ -f "$TMP/superwifi/files/ntp-hotplug" ] && put_exec "$TMP/superwifi/files/ntp-hotplug" /etc/hotplug.d/ntp/20-bago
if [ ! -f /var/run/bago/ntp-synced ]; then
	/etc/init.d/sysntpd restart >/dev/null 2>&1 || true
fi

say "Installed! Nothing about your network has changed yet."
say "Next step: run  sw setup"
}
main "$@"
