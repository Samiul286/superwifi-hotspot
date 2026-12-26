# The `sw` command-line tool

`sw` talks to the running `superwifid` service over the private root-only Unix socket **`/var/run/bago/control.sock`** (`0600`), falling back to offline mode when the daemon is stopped. Add `--json` to any command for JSON output.

```text
sw [status]                              show live service state (default)
sw setup [flags]                         configure & start hotspot (no demo data)
sw setup off                             pause hotspot, remove rules, keep data
sw update [check]                        check GitHub for a newer release
sw update apply [--tag vX.Y] [--force]   download, verify SHA-256, swap & auto-rollback
sw doctor                                check packages, socket, nftables, tc, DNS, TLS & DB
sw doctor fix                            repair nftables, tc, captive DNS, TLS & flow offloading
sw init "<network name>" [time_zone] [currency]
sw admins set <username> [owner|operator|viewer]
sw sessions                              list active sessions
sw kick <session-id|mac>                 disconnect a session immediately
sw reload        (or: sw r)              re-apply nftables/tc & reconcile online sessions
sw flush                                 checkpoint SQLite WAL now
sw backup [on | off]                     create backup or toggle daily backup
sw sync                                  trigger sync (offline mode no-op)
sw version                               print version
```

Global flags: `--json`, `--socket PATH`.

## `sw setup` flags

```sh
sw setup \
  --yes \
  --name "Sunrise WiFi" \
  --admin-user owner \
  --admin-mac aa:bb:cc:dd:ee:ff \
  --lan-iface br-lan \
  --lan-subnet 10.10.10.0/24 \
  --portal-addr 0.0.0.0:8080 \
  --admin-addr 10.10.10.10:443 \
  --tz Africa/Cairo \
  --currency EGP
```

## Examples

```sh
sw status --json
sw update check --json
sw update apply --force
sw doctor --json
sw doctor fix
printf '%s\n' 'a-long-password' | sw setup --yes --name "My WiFi" --admin-user owner
sw admins set owner owner
sw flush
sw backup on
```

## Service control

```sh
/etc/init.d/superwifi status
/etc/init.d/superwifi start
/etc/init.d/superwifi restart
/etc/init.d/superwifi stop
logread -f -e superwifid
```
