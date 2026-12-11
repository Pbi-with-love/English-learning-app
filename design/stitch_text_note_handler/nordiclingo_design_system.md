---
name: "NordicLingo"
description: "Calm, Nordic-inspired iOS language learning system for English ↔ Finnish with generous whitespace, soft 16px rounded cards, and clear target-language hierarchy."
---

## Overview

NordicLingo is an English ↔ Finnish iOS language learning experience designed to feel friendly, calm, and focused—inspired by the clarity of modern language apps without visual noise or loud gamification. Generous Nordic whitespace, soft 16px rounded cards, and subtle elevation keep attention on the words being learned.

The interface follows Apple Human Interface Guidelines for iPhone (393×852), supporting both light and dark appearances. Target-language text (the language being learned) is visually emphasized with slightly larger, semibold type, while translations sit quietly beneath in secondary muted tones.

## Colors

The palette pairs a deep **Nordic Blue** (`#1F4E8C`) and **Nordic Sky** (`#3B7BC8`) for trust, focus, and subtle gradients on primary actions, active unit banners, and path nodes, over an airy **Ice Blue** (`#EBF3FF`) tinted canvas. **Warm Yellow** (`#F2C14E`) highlights streaks, progress, and due-card counts, while **Success Green** (`#3BA55C`) and **Error Red** (`#D9534F`) are reserved strictly for answer feedback and status states.

```yaml
colors:
  nordic-blue: "#1F4E8C"
  nordic-sky: "#2B6CB0"
  ice-blue: "#EBF3FF"
  nordic-teal: "#1B7A78"
  teal-tint: "#E3F6F5"
  warm-yellow: "#F2C14E"
  warm-amber: "#D97706"
  success-green: "#3BA55C"
  error-red: "#D9534F"
  light:
    primary: "#1F4E8C"
    on-primary: "#FFFFFF"
    primary-container: "#D6E7FF"
    on-primary-container: "#001B3D"
    secondary: "#785A00"
    on-secondary: "#FFFFFF"
    secondary-container: "#FFEFD4"
    on-secondary-container: "#251A00"
    tertiary: "#582C00"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#FFDCC3"
    on-tertiary-container: "#2F1500"
    error: "#AC3231"
    on-error: "#FFFFFF"
    error-container: "#FFDAD7"
    on-error-container: "#410004"
    success: "#006D33"
    on-success: "#FFFFFF"
    success-container: "#C4FFCB"
    on-success-container: "#00210B"
    surface: "#F4F8FF"
    surface-dim: "#D5E0F0"
    surface-bright: "#FFFFFF"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#EBF3FF"
    surface-container: "#E2ECFC"
    surface-container-high: "#DAE6F8"
    surface-container-highest: "#D1DFF4"
    on-surface: "#1A1C20"
    on-surface-variant: "#434750"
    outline: "#707785"
    outline-variant: "#C0D1EB"
  dark:
    primary: "#A9C7FF"
    on-primary: "#003063"
    primary-container: "#1F4E8C"
    on-primary-container: "#D6E3FF"
    secondary: "#F0C04D"
    on-secondary: "#3F2E00"
    secondary-container: "#5B4300"
    on-secondary-container: "#FFDF9D"
    tertiary: "#FFB77E"
    on-tertiary: "#4D2600"
    tertiary-container: "#793F00"
    on-tertiary-container: "#FFDCC3"
    error: "#FFB3AE"
    on-error: "#68000B"
    error-container: "#8B191D"
    on-error-container: "#FFDAD7"
    success: "#73DC8C"
    on-success: "#003917"
    success-container: "#005224"
    on-success-container: "#C4FFCB"
    surface: "#111317"
    surface-dim: "#111317"
    surface-bright: "#37393E"
    surface-container-lowest: "#0C0E12"
    surface-container-low: "#1A1C20"
    surface-container: "#1E2024"
    surface-container-high: "#282A2E"
    surface-container-highest: "#333539"
    on-surface: "#E2E2E8"
    on-surface-variant: "#C3C6D2"
    outline: "#8D919B"
    outline-variant: "#434750"
```

## Typography

SF Pro is requested for native iOS; for web-rendered mockups, **Instrument Sans** is substituted as the closest Neo-Grotesque Google Font for both headlines and body copy, paired with **Spline Sans Mono** for CEFR level codes and numeric counters. Target-language phrases use `target-lg` or `target-md` (slightly larger, semibold) while translations use `body-sm` in `on-surface-variant`.

```yaml
typography:
  display-lg:
    fontFamily: "Instrument Sans"
    fontSize: 34px
    fontWeight: 700
    lineHeight: 41px
    letterSpacing: -0.4px
  display-lg-mobile:
    fontFamily: "Instrument Sans"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.3px
  headline-lg:
    fontFamily: "Instrument Sans"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: -0.2px
  headline-md:
    fontFamily: "Instrument Sans"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: -0.1px
  title-md:
    fontFamily: "Instrument Sans"
    fontSize: 17px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  target-lg:
    fontFamily: "Instrument Sans"
    fontSize: 19px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Instrument Sans"
    fontSize: 17px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Instrument Sans"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Instrument Sans"
    fontSize: 13px
    fontWeight: 400
    lineHeight: 18px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Instrument Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  label-md:
    fontFamily: "Instrument Sans"
    fontSize: 13px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0.1px
  label-sm:
    fontFamily: "Instrument Sans"
    fontSize: 11px
    fontWeight: 600
    lineHeight: 14px
    letterSpacing: 0.2px
  mono-sm:
    fontFamily: "Spline Sans Mono"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.3px
```

## Layout & Spacing

Designed mobile-first for iPhone (393×852) with a single-column fluid layout, 16px horizontal page margins, and generous vertical breathing room. A strict 4px/8px grid governs all spacing. Primary actions sit anchored at the bottom within thumb reach.

```yaml
spacing:
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 24px
  2xl: 32px
  section: 40px
```

## Elevation & Depth

Hierarchy relies on tonal surface stepping (`surface` → `surface-container-lowest` cards) and subtle, diffused ambient shadows (`0 2px 10px rgba(26, 28, 32, 0.05)`) rather than heavy borders or gradients. Interactive nodes and primary cards lift gently off the cool Nordic canvas.

## Shapes

Soft, approachable rounded corners define the Nordic feel. Cards and unit banners use `16px` (`lg`), primary buttons use `14px` (`md`), chips and badges use `full` pills, and lesson path nodes are true circles.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 14px
  lg: 16px
  xl: 20px
  full: 9999px
```

## Motion & Micro-interaction

Motion is calm, tactile, and responsive—never frantic. Button presses and option selections respond immediately, while lesson popovers and feedback sheets ease in smoothly.

```yaml
motion:
  tap-feedback:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  sheet-enter:
    duration: 240ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  node-pulse:
    duration: 1800ms
    delay: 0ms
    timingFunction: ease-in-out
```

## Voice & Content Strategy

- **Tone:** Warm, encouraging, and unhurried. Praise feels genuine ("Great!", "Hyvä!") without exclamation overload.
- **Capitalisation:** Sentence case across headings, buttons, and labels.
- **Language emphasis:** Target-language words (Finnish or English depending on direction) are always primary and semibold; known-language translations are secondary and muted.
- **Action labels:** Clear, concise verbs ("Start lesson", "Check", "Review all", "Add to flashcards").
- **Numbers:** Tabular numerals for streaks, due counts, timers, and CEFR badges.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Tabs** → `@components/tabs.html` — `tabs-horizontal`, `tabs-with-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
