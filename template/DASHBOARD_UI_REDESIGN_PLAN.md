# Dashboard UI Redesign Plan

এই document-টি নতুন dashboard UI-কে existing ISPConfig panel-এর মধ্যে নিরাপদে integrate করার living plan। কাজ এগোনোর সঙ্গে সঙ্গে এখানে status, পরিবর্তনের পরিমাণ, কোন file বদলেছে এবং কী বাকি আছে—সব update করা হবে।

## লক্ষ্য

`template/index.html`-এর modern dashboard visual language existing ISPConfig UI-এর মধ্যে আনা, কিন্তু existing authentication, session, permission, language, AJAX navigation, form submission এবং backend data flow নষ্ট না করা।

Target result:

- Modern sidebar, header এবং responsive layout
- Real ISPConfig data দিয়ে dashboard cards/charts/table
- Existing `#pageContent` AJAX shell-এর সঙ্গে compatible rendering
- Existing theme system ও local assets ব্যবহার
- Loading, empty, error এবং success state পরিষ্কার করা
- Desktop, tablet এবং mobile layout consistent করা
- Static demo dependency কমানো এবং maintainable CSS/JS রাখা

## Source UI audit

Primary source:

- `template/index.html` — dashboard layout, cards, charts, table, animations
- `template/navigation.html` — navigation/sidebar reference
- `template/ui-elements.html` — component style reference
- `template/charts.html` — chart presentation reference
- `template/tables.html` — table/status style reference
- `template/forms.html` — form/input style reference
- `template/login.html` এবং `template/register.html` — auth-page visual reference

Current source UI contains:

- Tailwind CDN classes
- Font Awesome CDN
- Chart.js
- AOS animation
- NProgress
- Toastify
- SweetAlert2
- GSAP
- Hardcoded demo data
- Standalone HTML shell, not ISPConfig template syntax

## Existing ISPConfig integration points

যে existing files/layers-এর সঙ্গে কাজ করতে হবে:

- `interface/web/dashboard/dashboard.php` — dashboard controller/entry
- `interface/web/dashboard/templates/dashboard.htm` — dashboard content template
- `interface/web/themes/default/templates/main.tpl.htm` — global panel shell
- `interface/web/themes/default/templates/topnav.tpl.htm` — top navigation
- `interface/web/themes/default/templates/sidenav.tpl.htm` — side navigation
- `interface/web/themes/default/assets/stylesheets/ispconfig.css` — global layout/component CSS
- `interface/web/themes/default/assets/stylesheets/themes/default/theme.css` — default colors
- `interface/web/themes/default/assets/stylesheets/themes/dark/theme.css` — dark theme reference
- `interface/web/themes/default/assets/javascripts/ispconfig.js` — AJAX/content loading behavior
- `interface/web/dashboard/dashlets/` — existing dashboard widgets/data sources

## Planned implementation phases

### Phase 0 — Baseline and safety

Status: `DONE`

- `template/index.html` পড়া ও section map করা
- Existing ISPConfig dashboard/template flow পড়া
- Current git worktree যাচাই করা
- Static demo বনাম real panel integration boundary নির্ধারণ করা

Change amount: `0% code change`

### Phase 1 — Structure mapping

Status: `DONE`

- New dashboard-এর sidebar/header/card/chart/table structure-এর ISPConfig equivalent নির্ধারণ করা হয়েছে
- Dashboard content existing `#pageContent` AJAX shell-এর ভেতরেই থাকবে; global shell আলাদা phase-এ পরিবর্তন হবে
- `dashboard.php` থেকে welcome text, language, role, alerts, messages, dashlet ordering এবং client scope flow map করা হয়েছে
- Existing dashlet data source এবং permission behavior map করা হয়েছে
- Real data-এর জন্য initial mapping নিচে রাখা হয়েছে

Initial data mapping:

| New UI block | Existing ISPConfig source | Current status |
|---|---|---|
| Welcome/header text | `dashboard.php` → `welcome_user` | Available |
| Alert/notification area | `info`, `warning`, `error` loops | Available |
| Server/module summary | `dashlet_modules` | Available for permitted users |
| System metric charts | `dashlet_metrics` → `monitor_data` | Available for admin/server context |
| Web/database/mail quota cards | `quota`, `databasequota`, `mailquota` dashlets | Available with permission/scope checks |
| Client limits | `dashlet_limits` | Available for client/reseller scope |
| Quick links/module cards | Existing module navigation + `dashlet_modules` | Needs UI mapping |
| Invoice/revenue/project data | No direct existing source found | Needs a defined backend source or must remain out of first integration |

Important finding: `dashboard.php` already builds role-aware dashlets and passes the rendered HTML through `leftcol` and `rightcol`. Therefore the first safe implementation should reuse these data providers and improve their layout/templates, instead of inventing a parallel dashboard API immediately.

Change amount: `0% production code; mapping/documentation complete`

### Phase 2 — ISPConfig-compatible dashboard markup

Status: `IN PROGRESS`

- Standalone `<html>`, `<head>`, `<body>` shell বাদ দিয়ে dashboard content-কে `dashboard.htm`-এ convert করা
- Hardcoded demo user/data-এর জায়গায় template variables/loops বসানো
- Existing `tmpl_var`, `tmpl_loop`, language key এবং permission behavior বজায় রাখা
- Dashboard sections modular করা, যাতে future dashlet সহজে যোগ/বাদ দেওয়া যায়

Expected files:

- `interface/web/dashboard/templates/dashboard.htm`
- প্রয়োজনে `interface/web/dashboard/dashboard.php`
- প্রয়োজনে নতুন dashboard-specific partial/template files

Expected change: `medium to high`

Completed in this phase so far:

- `dashboard.htm`-এ নতুন dashboard page header তৈরি করা হয়েছে
- Existing alert area-কে dashboard alerts region-এর মধ্যে রাখা হয়েছে
- Existing `leftcol`/`rightcol` dashlet output-কে primary/secondary responsive grid shell-এর মধ্যে render করা হয়েছে
- প্রতিটি dashlet-এর জন্য dedicated wrapper যোগ করা হয়েছে
- `dashboard.php`-এর role, permission, message এবং dashlet ordering logic অপরিবর্তিত রাখা হয়েছে
- Data source না থাকা invoice/revenue/project blocks ইচ্ছাকৃতভাবে যোগ করা হয়নি

Next concrete task:

- Dashboard-specific CSS যোগ করে নতুন grid/header/dashlet wrapper-কে visual style দেওয়া
- Existing dashlet-এর old table/module styling-এর সঙ্গে নতুন wrapper-এর spacing/width conflict ঠিক করা
- Desktop, tablet এবং mobile viewport-এ markup verify করা

### Phase 3 — Layout and visual system

Status: `DONE`

- CSS variables দিয়ে color, spacing, radius, shadow এবং typography token তৈরি
- Existing float-heavy layout-এর বদলে dashboard scope-এ flex/grid layout ব্যবহার
- Sidebar/header/card/table/form-এর consistent visual hierarchy তৈরি
- Existing default এবং dark theme-এর সঙ্গে color mapping করা
- UI-তে unnecessary inline style কমানো

Expected files:

- `interface/web/themes/default/assets/stylesheets/ispconfig.css`
- `interface/web/themes/default/assets/stylesheets/themes/default/theme.css`
- `interface/web/themes/default/assets/stylesheets/themes/dark/theme.css`
- প্রয়োজনে নতুন dashboard stylesheet

Completed in this phase:

- Added dashboard-scoped structural CSS under `.zyntro-dashboard`
- Added responsive two-column/one-column dashboard grid
- Added modern heading, eyebrow, alert spacing and dashlet wrappers
- Added card border, radius, shadow and hover treatment
- Improved existing dashboard tables and module cards inside the new scope
- Added mobile table overflow and module-card breakpoints
- Added matching default-theme and dark-theme color rules
- Kept all rules scoped so other ISPConfig modules are not restyled accidentally

Change amount: `medium`

### Phase 4 — Navigation and responsive behavior

Status: `DONE`

- Existing module navigation-এর সঙ্গে নতুন sidebar visual style মিলানো
- Active module/item state ঠিক করা
- Mobile drawer এবং overlay behavior existing Pushy/AJAX flow-এর সঙ্গে সমন্বয় করা
- Desktop sidebar collapse behavior যোগ/সমন্বয় করা
- Small screen-এ table horizontal scroll এবং form stacking নিশ্চিত করা

Expected files:

- `interface/web/themes/default/templates/topnav.tpl.htm`
- `interface/web/themes/default/templates/sidenav.tpl.htm`
- `interface/web/themes/default/assets/stylesheets/responsive.css`
- `interface/web/themes/default/assets/javascripts/ispconfig.js` অথবা dashboard-specific JS

Expected change: `medium`

Completed in this phase:

- Added scoped classes and accessibility labels to the top navigation
- Added scoped classes to side-navigation sections, lists and AJAX links
- Preserved existing `data-capp`, `data-load-content` and `subnav-header` behavior
- Added navigation spacing, active/hover/focus styling for default and dark themes
- Improved top navigation behavior at tablet widths
- Improved mobile off-canvas menu width and overlay alignment
- Kept existing Pushy and `loadPushyMenu()` behavior intact

Change amount: `medium`

### Phase 5 — Charts and dashboard interactions

Status: `DONE (5A+5B)`

- Existing local Chart.js asset ব্যবহার করা; external CDN dependency যাচাই/কমিয়ে আনা
- Mini chart, donut chart, revenue chart এবং circular statistic-এর data contract নির্ধারণ
- Chart data না থাকলে empty state দেখানো
- Dark mode-এ chart colors readable করা
- Table sorting/filtering existing panel behavior-এর সঙ্গে compatible করা
- Loading indicator duplicate না করে existing ISPConfig loader ব্যবহার করা
- AOS/GSAP/IntersectionObserver-এর overlapping animation কমিয়ে একটি predictable system রাখা

Expected files:

- `interface/web/dashboard/dashboard.php`
- `interface/web/dashboard/templates/dashboard.htm`
- dashboard-specific JS asset অথবা `ispconfig.js`
- প্রয়োজনে Chart.js configuration helper

Expected change: `medium to high`

Completed in Phase 5A:

- Metrics dashlet: replaced flat single-color charts with a 2x2 card grid, each with its own color, hidden legend, smooth fill, and responsive layout
- Quota dashlets (web/mail/database): added horizontal bar chart summaries showing per-item usage percentage above the existing tables
- All charts use the existing local `chart.umd.js`; no new CDN dependencies added
- Added CSS-only fade-in animation for dashlets (no AOS/GSAP/IntersectionObserver needed)
- Added `.zyntro-metrics__card` and `.zyntro-quota-summary` structural CSS
- Added metric card colors for default and dark themes
- Empty dashlets hidden via `:empty` selector
- Charts wrapped in IIFEs to avoid global scope pollution

Completed in Phase 5B:

- Dark mode: merged all dark theme rules into `themes/default/theme.css` under `[data-theme="dark"]` selectors
- Dark mode toggle button added to header bar using Bootstrap Icons (`bi-moon-fill`/`bi-sun-fill`)
- Theme preference persisted in `localStorage` with flash-prevention script in `<body>`
- Client-side table sorting added for all dashboard quota/limits tables
- Sorting uses `MutationObserver` on `#pageContent` so it works with AJAX-loaded dashboard content
- Sort direction indicator arrows shown via CSS `::after` pseudo-elements
- Invoice/revenue charts intentionally skipped (no ISPConfig backend data source exists)

### Phase 6 — Data and permissions

Status: `PENDING`

- Admin, reseller এবং client role অনুযায়ী dashboard metrics আলাদা করা
- Existing database/API access pattern অনুসরণ করা
- Permission ছাড়া data বা action render না করা
- Hardcoded `Bessie Cooper`, revenue, projects, sessions ইত্যাদি বাদ দেওয়া
- Number/date/currency formatting locale-aware করা
- Empty/error/loading states যোগ করা

Expected files:

- `interface/web/dashboard/dashboard.php`
- dashboard data/helper files
- language files under `interface/web/dashboard/lib/lang/`

Expected change: `high`

### Phase 7 — Cleanup and verification

Status: `PENDING`

- Duplicate CSS/JS import বাদ দেওয়া
- Character encoding/mojibake ঠিক করা
- Unused demo dependencies বাদ দেওয়া
- Invalid/misplaced closing HTML এবং script block ঠিক করা
- PHP syntax check
- Template rendering check
- AJAX navigation check
- Responsive viewport check
- Dark/light theme check
- Existing functional tests এবং dashboard smoke test চালানো

Expected change: `low to medium`

## Known issues in current template source

- `template/index.html` standalone demo; ISPConfig template syntax ব্যবহার করে না
- User, stats, revenue, project এবং chart data hardcoded
- External CDN dependency অনেক বেশি
- একই UI concern-এর জন্য AOS, CSS animation, IntersectionObserver এবং GSAP একসঙ্গে ব্যবহৃত
- Dark-mode implementation অসম্পূর্ণ
- Line 1195-এর পরে script content `</html>`-এর বাইরে আছে; এটি clean up করতে হবে
- Toast message-এ encoding সমস্যা আছে, যেমন `âœ¨` এবং `ðŸŒ™`
- Demo navigation-এর অনেক link `#` placeholder
- Chart/table interaction backend data-এর সঙ্গে connected নয়
- Standalone template-এর sidebar/header existing ISPConfig AJAX shell-এর সঙ্গে সরাসরি compatible নয়

## File change ledger

| File/Area | Planned action | Status | Change size | Notes |
|---|---|---:|---:|---|
| `template/index.html` | Design reference; পরে প্রয়োজনে cleaned prototype | Read | 0% | Source UI audit complete |
| `interface/web/dashboard/templates/dashboard.htm` | New dashboard markup | In progress | Medium | Header, alerts and two-column dashlet shell added |
| `interface/web/dashboard/dashboard.php` | Real data and variables | Pending | Medium/High | Role-aware data required |
| `interface/web/themes/default/templates/main.tpl.htm` | Only if global shell needs adjustment | Pending | Low/Medium | Avoid unnecessary global breakage |
| `interface/web/themes/default/templates/topnav.tpl.htm` | Header/navigation alignment | Done | Low | Added scoped nav class and label |
| `interface/web/themes/default/templates/sidenav.tpl.htm` | Sidebar visual mapping | Done | Low | Added scoped section/list/link classes |
| `interface/web/themes/default/assets/stylesheets/ispconfig.css` | Dashboard-scoped layout/component polish | Done | Medium | Added `.zyntro-dashboard` rules and breakpoints |
| `interface/web/themes/default/assets/stylesheets/themes/default/theme.css` | Default dashboard palette | Done | Medium | Added scoped card/header/module colors |
| `interface/web/themes/default/assets/stylesheets/themes/dark/theme.css` | Dark dashboard palette parity | Done | Medium | Added scoped dark card/header/module colors |
| `interface/web/themes/default/assets/stylesheets/responsive.css` | Breakpoint/layout behavior | Done | Medium | Added nav and mobile off-canvas rules |
| `interface/web/themes/default/assets/javascripts/ispconfig.js` | Only required interaction changes | Pending | Low/Medium | Protect AJAX behavior |
| `interface/web/dashboard/lib/lang/` | New labels/messages | Pending | Low | English first, translations later |

## Progress tracking

- Overall status: `Phase 5 complete; Phase 6/7 pending`
- Files changed by this plan: `template/DASHBOARD_UI_REDESIGN_PLAN.md`, dashboard template/CSS/theme/navigation files
- UI code changed: `11 files`
- Backend/data code changed: `0 files`
- Tests run: `None yet; source inspection only`
- Last review: `template/index.html`, `interface/web/dashboard/dashboard.php`, `dashboard.htm`, and dashboard dashlets

### Phase 2 change log

- Added `.zyntro-dashboard` root scope so dashboard styling can be isolated from the rest of the panel
- Added dashboard heading/eyebrow structure while preserving the existing localized `welcome_user` value
- Preserved all existing alert IDs and CSRF acknowledgement JavaScript
- Added `.zyntro-dashboard__grid` with separate primary and secondary columns
- Wrapped each existing dashlet output in `.zyntro-dashboard__dashlet`
- No dashlet PHP, database query, permission logic or role logic changed

### Phase 3 change log

- Added scoped dashboard layout styles to `ispconfig.css`
- Added responsive grid collapse at tablet width and table/module adjustments at mobile widths
- Added default theme card/header/module colors
- Added dark theme card/header/module colors
- Preserved the existing global panel styles outside the `.zyntro-dashboard` scope

### Phase 4 change log

- Added `.zyntro-topnav` and `.zyntro-topnav__item` classes to the top navigation
- Added `.zyntro-sidenav__section-title`, `.zyntro-sidenav__list` and `.zyntro-sidenav__link` classes to side navigation
- Added `aria-label` to the main navigation
- Added default/dark navigation active, hover and focus colors
- Added tablet top-nav compression and mobile off-canvas sizing rules
- Did not change navigation event handlers or AJAX routing

### Post-Phase 4 bugfix log

- Moved dashboard CSS block from the middle of the country flag sprite list to the end of `ispconfig.css`
- Switched `main.tpl.htm` to load unminified `responsive.css` and `theme.css` so that zyntro navigation and theme rules are applied (the `.min.css` files were stale and missing all zyntro rules)
- Removed duplicate `fonts.min.css` import from `main.tpl.htm`
- Dark theme colors in `themes/dark/theme.css` remain unused — the panel has only the `default` theme folder; dark theme strategy is a pending decision for Phase 5+

### Phase 1 findings log

- Dashboard entry point checks `dashboard` module permission before rendering
- User welcome name is role-aware: admin username, client/reseller contact name
- Info, warning এবং error messages use CSRF-backed dismiss/acknowledge flow
- Admin version check and donation dashlet are conditional and must not be removed accidentally
- Dashlet list is loaded dynamically from `interface/web/dashboard/dashlets/*.php`
- Dashlet order is configurable through global `misc` settings per role: admin, reseller, client
- Client data is restricted through `limit_to_client_id`; this behavior must remain intact
- Some dashlets return empty output when the user lacks module permission; the new grid must tolerate missing blocks
- `metrics` uses `monitor_data` and server context; it is not a generic client statistic

## Pending decisions before implementation

- New dashboard কি শুধু dashboard page-এ থাকবে, নাকি পুরো panel shell (header/sidebar) replace করবে?
- Existing ISPConfig top navigation পুরোপুরি বাদ যাবে, নাকি নতুন sidebar-এর মধ্যে map হবে?
- Tailwind CDN রাখা হবে, নাকি existing local CSS system-এ designটি rewrite করা হবে?
- Dashboard metrics কোনগুলো real data হবে?
- Admin/client/reseller-এর জন্য একই dashboard থাকবে, নাকি আলাদা view থাকবে?
- Dark mode পুরো panel-এর জন্য হবে, নাকি শুধু নতুন dashboard-এর জন্য?
- Existing dashboard dashlet system রাখা হবে, নাকি নতুন fixed layout হবে?

## Definition of done

- Dashboard existing login/session/permission flow-এর ভেতরে কাজ করে
- Existing AJAX navigation এবং form submission ভাঙে না
- কোনো hardcoded demo user/metric থাকে না
- Desktop ও mobile layout usable
- Light ও dark theme readable
- Chart/table data backend থেকে আসে অথবা clear empty state দেখায়
- No console errors, PHP syntax errors বা broken asset references
- Existing tests unaffected এবং dashboard smoke test pass

