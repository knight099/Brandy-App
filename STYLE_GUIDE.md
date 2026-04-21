# OddCreator Design System — Style Guide

> A warm, editorial aesthetic that feels premium without being cold.
> Think luxury stationery meets modern SaaS.

---

## Color Palette

| Token | Hex | Usage |
|---|---|---|
| `cream` | `#FAF7F2` | Primary scaffold / page background |
| `offWhite` | `#F5F0E8` | Input fills, secondary surfaces, chip backgrounds |
| `cardBackground` | `#FFFFFF` | Card surfaces |
| `navBar` | `#2D2D2D` | Bottom navigation bar, primary buttons |
| `navBarSurface` | `#383838` | Navigation bar hover/press states |
| `navInactive` | `#8A8A8A` | Inactive navigation icons & labels |
| `mintGreen` | `#B8E6C8` | Active nav indicator, success badge backgrounds |
| `mintGreenDark` | `#6BBF8A` | Active nav icons, focus borders, positive accents |
| `textPrimary` | `#3D3329` | Headlines, primary body text |
| `textSecondary` | `#7A6E5D` | Subtitles, secondary body text |
| `textMuted` | `#A89C8C` | Hints, captions, tertiary labels |
| `brownTan` | `#C4A882` | Icon accents, badge colors |
| `brownTanLight` | `#E8D9C5` | Icon badge backgrounds |
| `cardBorder` | `#E0D5C7` | Card & input outlines |
| `divider` | `#EDE6DB` | Horizontal rules, separators |
| `error` | `#CD5C5C` | Error states, destructive actions |
| `success` | `#6BBF8A` | Success states (alias of mintGreenDark) |
| `chartLine` | `#6BBF8A` | Chart primary stroke |
| `chartFill` | `#6BBF8A33` | Chart gradient area fill |

---

## Typography

Three font families form the type stack, each with a distinct role:

### 1. Display — Playfair Display (Rounded Serif)
Used for **AppBar titles** and **hero headings** exclusively.
Provides warmth, editorial authority, and brand personality.

| Style | Size | Weight | Use Case |
|---|---|---|---|
| `displayLarge` | 28 | Bold (700) | Login welcome heading |
| `displayMedium` | 22 | Semi (600) | AppBar titles throughout the app |

### 2. Titles — DM Sans (Geometric Sans-Serif)
Used for **card headers**, **section labels**, and **stat numbers**.
Provides geometric clarity and modern precision.

| Style | Size | Weight | Use Case |
|---|---|---|---|
| `titleLarge` | 18 | Bold (700) | Section headers ("Brand Health") |
| `titleMedium` | 16 | Semi (600) | Card titles, row labels |
| `titleSmall` | 14 | Semi (600) | Input field labels, chip labels |
| `stat` | 28 | Extra Bold (800) | Large metric numbers |

### 3. Body — Inter (Modern Sans-Serif)
Used for **all body copy**, **buttons**, and **UI labels**.
Exceptional readability at small sizes.

| Style | Size | Weight | Use Case |
|---|---|---|---|
| `bodyLarge` | 16 | Regular (400) | Primary body text, input values |
| `bodyMedium` | 14 | Regular (400) | Descriptions, secondary text |
| `bodySmall` | 12 | Regular (400) | Captions, hints, badge labels |
| `buttonText` | 15 | Semi (600) | All button labels |

---

## Components

### Cards
- Background: `#FFFFFF` (pure white)
- Border: 1px solid `cardBorder` (`#E0D5C7`)
- Border radius: **16px**
- Elevation: **0** (flat, border-defined)
- Padding: 20px (standard), 28px (featured cards)

### Inputs
- Fill: `offWhite` (`#F5F0E8`)
- Border: 1px solid `cardBorder`, **14px** radius
- Focus border: 2px solid `mintGreenDark`
- Content padding: 20px horizontal, 18px vertical
- Prefix icons: `textMuted` color

### Buttons
- **Primary (Elevated):** `navBar` background, white text, 14px radius, 0 elevation
- **Secondary (Outlined):** Transparent, `cardBorder` stroke, `textPrimary` text
- **Tertiary (Text):** `mintGreenDark` text, no background
- Padding: 32px horizontal, 18px vertical

### Bottom Navigation Bar
- Background: `navBar` (`#2D2D2D`)
- Top corners: **24px** radius (rounded)
- Height: **72px**
- Inactive icons/labels: `navInactive` (`#8A8A8A`)
- Active icons: `mintGreen` (`#B8E6C8`)
- Active indicator: `mintGreen` at 20% opacity

### Chips (Time Range Selectors)
- Inactive: `offWhite` fill, `cardBorder` stroke
- Active: `navBar` fill, white text
- Border radius: **12px**
- Transition: 200ms ease

### Icon Badges
- Container: Rounded rect (10–14px radius)
- Background: Related color at 10–20% opacity
- Icon: Full-saturation color at 20–26px

---

## Spacing System

| Token | Value |
|---|---|
| `xs` | 4px |
| `sm` | 8px |
| `md` | 12px |
| `lg` | 16px |
| `xl` | 20px |
| `2xl` | 28px |
| `3xl` | 32px |
| `4xl` | 40px |

Page padding: **20px** horizontal, content starts at **8px** from AppBar.

---

## States & Feedback

### Error States
- Background: `error` at 10% opacity
- Border: `error` at 30% opacity
- Icon: `error_outline` at full `error` color
- Text: `bodySmall` in `error` color
- Border radius: 12px

### Loading States
- Use the themed `CircularProgressIndicator` (`mintGreenDark`)
- Wrap in a circular container with `mintGreen` 15% background for emphasis
- Always pair with descriptive text below

### Success States
- Badge: `mintGreen` 20% background, `mintGreenDark` text
- Include a `check_circle` icon at 16px
- Label: "Linked", "Connected", "Saved"

### SnackBars
- Background: `navBar` (deep gray)
- Text: white
- Border radius: 12px
- Behavior: floating

---

## Layout Hierarchy

```
Scaffold (cream background)
├── AppBar (cream, no elevation, Playfair Display title)
├── Body
│   └── ListView / SingleChildScrollView
│       ├── Greeting text (bodyMedium + titleLarge)
│       ├── Featured Card (28px padding, icon badge header)
│       │   └── Key metric with circular indicator
│       ├── Stat Cards Row (20px padding, icon badge + stat number)
│       └── Action Cards (platform items, insight items)
└── BottomNavigationBar (deep gray, rounded top corners)
```

---

## File Reference

| File | Purpose |
|---|---|
| `lib/core/theme/oddcreator_theme.dart` | `OddCreatorColors`, `OddCreatorTypography`, `OddCreatorTheme.light` |
| `lib/main.dart` | Applies `OddCreatorTheme.light` to `MaterialApp` |
| `lib/presentation/app_shell.dart` | Bottom nav shell with `IndexedStack` |

---

## Rules for Contributors

1. **Never use hardcoded colors.** Always reference `OddCreatorColors.*`.
2. **Never use default `TextStyle`.** Always reference `OddCreatorTypography.*`.
3. **Cards are flat.** Zero elevation, single-pixel border in `cardBorder`.
4. **Icons in context.** Wrap icons in a colored badge container, never use bare icons in cards.
5. **Consistent radius.** Cards = 16px, Inputs = 14px, Chips/Badges = 10–12px.
6. **Loading = spinner + text.** Never show a bare spinner without context.
