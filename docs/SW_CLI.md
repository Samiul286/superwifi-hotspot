# The `sw` command-line tool

`sw` is a symlink to `/usr/sbin/superwifid`. Add `--json` to any command for JSON output.

```text
sw [status]                              show service state (default)
sw setup                                 initialize config and seed data
sw setup off                             pause hotspot (keep data)
sw doctor                                check database, clock, platform & admins
sw init "<network name>" [time_zone] [currency]
sw admins set <username> [owner|operator|viewer]
sw reload        (or: sw r)              reconcile online sessions
sw flush                                 checkpoint SQLite WAL now
sw backup [on | off]                     create backup or toggle daily backup
sw sync                                  trigger sync (offline mode no-op)
sw version                               print version
```

## Examples

```sh
sw status --json
sw doctor --json
sw init "Sunrise WiFi" Africa/Cairo EGP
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
