# Coffee Store — Unified Light & Dark Design System Specification

> **Single-App Architecture:** Coffee Store is a single unified application supporting both **Light** and **Dark** appearance modes (`ThemeMode.system`, `ThemeMode.light`, `ThemeMode.dark`).

---

## 1. Core Color Palette (6 Base Tokens)

| Token | Light Mode | Dark Mode | Role & Usage |
|---|---|---|---|
| `color/primary` | `#A15E17` | `#D99B52` | Primary CTAs, active tabs, selected states, brand highlights |
| `color/accent` | `#B84A24` | `#C85A32` | Promotional accents, unread dot indicators, warm terracotta badges |
| `color/background` | `#F7F3ED` | `#111010` | Warm Oat Cream (Light) / Espresso Charcoal (Dark) scaffold & canvas |
| `color/surface` | `#FFFFFF` | `#1C1A19` | Porcelain White (Light) / Dark Roast (Dark) cards, sheets, dialogs |
| `color/on-surface` | `#1C1917` | `#F5F2EE` | Primary foreground text & active icons |
| `color/on-primary` | `#FFFFFF` | `#111010` | Text & icons placed on `color/primary` backgrounds |

### WCAG 2.1 Contrast Verification
- **Light Mode:**
  - `color/primary` (`#A15E17`) on `color/surface` (`#FFFFFF`): **5.09:1** (AA Normal Text & UI)
  - `color/primary` (`#A15E17`) on `color/background` (`#F7F3ED`): **4.60:1** (AA Normal Text & UI)
  - `color/on-primary` (`#FFFFFF`) on `color/primary` (`#A15E17`): **5.09:1** (AA Normal Text)
  - `color/accent` (`#B84A24`) on `color/surface` (`#FFFFFF`): **5.19:1** / on `color/background` (`#F7F3ED`): **4.70:1**
  - `color/on-surface` (`#1C1917`) on `color/surface` (`#FFFFFF`): **17.49:1** / on `color/background` (`#F7F3ED`): **15.82:1** (AAA)
- **Dark Mode:**
  - `color/primary` (`#D99B52`) on `color/surface` (`#1C1A19`): **7.23:1** / on `color/background` (`#111010`): **7.93:1** (AAA)
  - `color/on-primary` (`#111010`) on `color/primary` (`#D99B52`): **7.93:1** (AAA)
  - `color/on-surface` (`#F5F2EE`) on `color/surface` (`#1C1A19`): **15.54:1** / on `color/background` (`#111010`): **17.02:1** (AAA)

---

## 2. Opacity-Derived Shades (12 Semantic Tokens)

All secondary shades are derived strictly via opacity multipliers from the 6 base tokens in both modes:

| Token | Formula | Light Mode Resolved | Dark Mode Resolved |
|---|---|---|---|
| `text/primary` | `on-surface @ 100%` | `#1C1917` (100%) | `#F5F2EE` (100%) |
| `text/secondary` | `on-surface @ 64%` | `#1C1917` (64%) | `#F5F2EE` (64%) |
| `text/hint` | `on-surface @ 40%` | `#1C1917` (40%) | `#F5F2EE` (40%) |
| `icon/inactive` | `on-surface @ 40%` | `#1C1917` (40%) | `#F5F2EE` (40%) |
| `border/default` | `on-surface @ 12%` | `#1C1917` (12%) | `#F5F2EE` (12%) |
| `divider/default` | `on-surface @ 12%` | `#1C1917` (12%) | `#F5F2EE` (12%) |
| `fill/subtle` | `on-surface @ 6%` | `#1C1917` (6%) | `#F5F2EE` (6%) |
| `primary/soft` | `primary @ 12%` | `#A15E17` (12%) | `#D99B52` (12%) |
| `primary/disabled` | `primary @ 38%` | `#A15E17` (38%) | `#D99B52` (38%) |
| `accent/soft` | `accent @ 16%` | `#B84A24` (16%) | `#C85A32` (16%) |
| `on-primary/muted` | `on-primary @ 72%` | `#FFFFFF` (72%) | `#111010` (72%) |
| `bar/translucent` | `background @ 90%` | `#F7F3ED` (90%) | `#111010` (90%) |

---

## 3. Fixed Platform Status Colors (Shared Across Light & Dark)

| Token | Hex | Soft Tint (`@ 14%`) |
|---|---|---|
| `status/success` | `#2E7D5B` | `#2E7D5B` @ 14% (`status/success-soft`) |
| `status/warning` | `#D97706` | `#D97706` @ 14% (`status/warning-soft`) |
| `status/danger` | `#C53B3B` | `#C53B3B` @ 14% (`status/danger-soft`) |

---

## 4. Unified Typography & Radii

| Token | Value | Notes |
|---|---|---|
| `typography/display-family` | `Fraunces` | Display headings, brand wordmark, numerical hero balances |
| `typography/body-family` | `Plus Jakarta Sans` | UI body text, labels, buttons, captions |
| `radius/card` | `16` | Standard card & input border radius (`dp` / `px`) |
| `radius/button` | `999` | Full pill CTA buttons |
| `radius/chip` | `999` | Full pill filter & status chips |

---

## 5. Figma Variable Collection Structure & Migration Guide

The Figma file should contain a single **`Theme`** variable collection with two modes:
1. **`Dark`** (Mode 0)
2. **`Light`** (Mode 1)

### How to Apply `figma_migrate_light_dark.js` in Figma

Because Figma MCP writes are blocked when the Starter plan tool-call limit is reached, you can run [figma_migrate_light_dark.js](file:///Users/edgarharutyunyan/Documents/MyFiles/coffee_store/docs/design_system/figma_migrate_light_dark.js) directly inside Figma Desktop in ~30 seconds:

1. **Option A — Figma Scripter Plugin (Fastest):**
   - Open your **Coffee Store** Figma file in Figma Desktop.
   - Run the **Scripter** community plugin.
   - Paste the contents of `docs/design_system/figma_migrate_light_dark.js`.
   - (Optional) Change `const DRY_RUN = false;` to `true` first to preview changes in the console, then set back to `false` and run.
2. **Option B — Temporary Local Development Plugin:**
   - In Figma Desktop: **Plugins → Development → New Plugin...** → choose **Figma design** → **Run once**.
   - Replace the generated `code.js` with the contents of `docs/design_system/figma_migrate_light_dark.js`.
   - Run the plugin from **Plugins → Development**.
3. **Option C — Automated via Figma MCP (`use_figma`):**
   - Once your Figma MCP quota resets or the team plan is upgraded, ask Antigravity to execute `docs/design_system/figma_migrate_light_dark.js` directly against the file via `use_figma`.

### What the Script Preserves
- Existing variable IDs and mode IDs are **renamed and updated in-place**, so every frame, component, and text/fill binding across your Figma pages updates cleanly without breaking references.
