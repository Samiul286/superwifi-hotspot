# Dashboard access

- **Default OpenWrt listen addresses** (configured in `/etc/bago/node.json`):
  - Admin Dashboard: `http://10.10.10.10:443` (or your configured `admin_listen`)
  - Customer Portal: `http://10.10.10.10:80/portal/` (or your configured `portal_listen`)
- **Roles:**
  - `owner` — full access including finance entries, recurring costs, admins, Wi-Fi, allowed devices, and backups
  - `operator` — packages, batches, vouchers, subscribers, live sessions, restrictions, portal settings, family filter
  - `viewer` — read-only dashboard, statistics, and finance views
- **Languages:** Switch between **Arabic (RTL)** and **English (LTR)** in **Settings → Language**.
- **Themes:** Pick from 9 styles (`latte`, `pistachio`, `berry`, `terrace`, `olive`, `pearl`, `lagoon`, `garden`, `lavender`), light or dark, in **Settings → Themes**.
- **Password reset:** Run `sw admins set <username> owner` over SSH.
