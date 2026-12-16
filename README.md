# Zyntro Panel

A modern dashboard redesign for [ISPConfig 3](https://www.ispconfig.org/) — the open-source hosting control panel.

Zyntro Panel replaces ISPConfig's default dashboard with a clean, modern interface while keeping full backward compatibility with the rest of the panel.

![License](https://img.shields.io/badge/license-BSD-blue.svg)

---

## What's Changed

- **Redesigned Dashboard** — Card-based layout with a clean two-column grid replacing the legacy table design
- **System Metrics Charts** — CPU, memory, disk, and swap visualized with Chart.js line charts
- **Quota Visualizations** — Horizontal bar charts for web, mail, and database quota dashlets
- **Dark Mode** — Full dark theme toggle with one click, persisted in localStorage. Covers the entire panel: navigation, sidebar, tables, forms, buttons, tabs, alerts, and all dashboard components
- **Sortable Tables** — Click any table header to sort ascending/descending, works across all AJAX-loaded pages
- **Scoped CSS** — All new styles use `.zyntro-dashboard`, `.zyntro-topnav`, `.zyntro-sidenav__*` BEM-style classes, so nothing bleeds into existing ISPConfig pages
- **Responsive** — Dashboard cards stack on mobile, navigation collapses properly
- **Role-Aware** — Admin, reseller, and client dashlets are filtered server-side. Empty dashlets are automatically hidden

## Screenshots

### Light Mode Dashboard
![Light Mode Dashboard](docs/screenshots/dashboard-light.png)

### Dark Mode Dashboard
![Dark Mode Dashboard](docs/screenshots/dashboard-dark.png)

### System Metrics Charts
![System Metrics](docs/screenshots/metrics-charts.png)

### Quota Visualizations
![Quota Charts](docs/screenshots/quota-charts.png)

### Dark Mode Navigation
![Dark Mode Nav](docs/screenshots/dark-mode-nav.png)

## Installation

### Fresh Server (no ISPConfig yet)

This installs ISPConfig via the official auto-installer, then applies the Zyntro theme:

```bash
curl -sSL https://raw.githubusercontent.com/shuvo-halder/zyntro-panel/main/install-zyntro.sh | bash
```

### Existing ISPConfig Installation

Apply the Zyntro theme on top of your current ISPConfig:

```bash
curl -sSL https://raw.githubusercontent.com/shuvo-halder/zyntro-panel/main/install-zyntro.sh | bash -s -- --theme-only
```

The script automatically creates a timestamped backup of your web interface before making any changes.

### Rollback

If you want to revert to the original ISPConfig dashboard:

```bash
cp -a /usr/local/ispconfig/interface/web-backup-<TIMESTAMP>/* /usr/local/ispconfig/interface/web/
chown -R ispconfig:ispconfig /usr/local/ispconfig/interface/web/
```

## Modified Files

Only these files are changed — the rest of ISPConfig stays untouched:

| Path | What Changed |
|------|-------------|
| `dashboard/dashboard.php` | Empty dashlet filtering |
| `dashboard/templates/dashboard.htm` | New card-based layout |
| `dashboard/lib/lang/en.lng` | Localized dashboard label |
| `dashboard/dashlets/databasequota.php` | Template variable for chart guard |
| `dashboard/dashlets/templates/metrics.htm` | Chart.js system metric cards |
| `dashboard/dashlets/templates/quota.htm` | Web quota bar chart |
| `dashboard/dashlets/templates/mailquota.htm` | Mail quota bar chart |
| `dashboard/dashlets/templates/databasequota.htm` | Database quota bar chart |
| `themes/default/templates/main.tpl.htm` | Dark mode toggle, table sorting JS |
| `themes/default/templates/topnav.tpl.htm` | Scoped nav classes |
| `themes/default/templates/sidenav.tpl.htm` | Scoped sidebar classes |
| `themes/default/assets/stylesheets/ispconfig.css` | Dashboard component styles |
| `themes/default/assets/stylesheets/responsive.css` | Nav and sidebar responsive rules |
| `themes/default/assets/stylesheets/themes/default/theme.css` | Light + dark theme colors |

All paths are relative to `/usr/local/ispconfig/interface/web/`.

## Tech Stack

- **Backend**: PHP (ISPConfig's template engine — `tmpl_var`, `tmpl_loop`, `tmpl_if`)
- **Charts**: [Chart.js](https://www.chartjs.org/) (bundled locally, no CDN)
- **Dark Mode**: CSS `[data-theme="dark"]` attribute selector + localStorage persistence
- **Table Sorting**: Vanilla JS with MutationObserver for AJAX content
- **No build step** — everything is plain CSS and vanilla JS

## ISPConfig Compatibility

Zyntro Panel is built on top of ISPConfig 3 and maintains full compatibility:

- All ISPConfig features (web, mail, DNS, FTP, database management) work as before
- Only the dashboard and global shell are restyled
- Admin, reseller, and client roles are respected
- ISPConfig updates won't break Zyntro — just re-run the install script after updating

## Supported Platforms

Same as ISPConfig 3:

- Debian 11 – 13
- Ubuntu 22.04 – 24.04
- AlmaLinux / Rocky Linux 8 – 10

## Credits

Based on [ISPConfig 3](https://www.ispconfig.org/) by Till Brehm / projektfarm GmbH, licensed under the [BSD License](LICENSE).

## License

[BSD License](LICENSE) — same as ISPConfig.
