---
name: Executive Heritage
colors:
  surface: '#f8faf6'
  surface-dim: '#d8dbd7'
  surface-bright: '#f8faf6'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f2f4f1'
  surface-container: '#eceeeb'
  surface-container-high: '#e7e9e5'
  surface-container-highest: '#e1e3e0'
  on-surface: '#191c1a'
  on-surface-variant: '#404944'
  inverse-surface: '#2e312f'
  inverse-on-surface: '#eff1ee'
  outline: '#707974'
  outline-variant: '#bfc9c2'
  surface-tint: '#2d6953'
  primary: '#003223'
  on-primary: '#ffffff'
  primary-container: '#044a36'
  on-primary-container: '#7db99f'
  inverse-primary: '#96d3b8'
  secondary: '#855300'
  on-secondary: '#ffffff'
  secondary-container: '#fea619'
  on-secondary-container: '#684000'
  tertiary: '#4b1c17'
  on-tertiary: '#ffffff'
  tertiary-container: '#66312b'
  on-tertiary-container: '#e49a90'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#b2f0d4'
  primary-fixed-dim: '#96d3b8'
  on-primary-fixed: '#002116'
  on-primary-fixed-variant: '#0f503c'
  secondary-fixed: '#ffddb8'
  secondary-fixed-dim: '#ffb95f'
  on-secondary-fixed: '#2a1700'
  on-secondary-fixed-variant: '#653e00'
  tertiary-fixed: '#ffdad5'
  tertiary-fixed-dim: '#ffb4aa'
  on-tertiary-fixed: '#370d09'
  on-tertiary-fixed-variant: '#6e3731'
  background: '#f8faf6'
  on-background: '#191c1a'
  surface-variant: '#e1e3e0'
typography:
  display-lg:
    fontFamily: Hanken Grotesk
    fontSize: 48px
    fontWeight: '700'
    lineHeight: 56px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Hanken Grotesk
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
    letterSpacing: -0.01em
  headline-lg-mobile:
    fontFamily: Hanken Grotesk
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 36px
  body-md:
    fontFamily: Work Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-sm:
    fontFamily: Work Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-caps:
    fontFamily: Work Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.05em
rounded:
  sm: 0.125rem
  DEFAULT: 0.25rem
  md: 0.375rem
  lg: 0.5rem
  xl: 0.75rem
  full: 9999px
spacing:
  unit: 8px
  gutter: 24px
  margin-mobile: 16px
  margin-desktop: 64px
  container-max: 1280px
---

## Brand & Style

The design system is anchored in a philosophy of **Modern Heritage**. It targets a high-end, professional audience that values stability, precision, and executive-level authority. The UI is designed to evoke a sense of "digital craftsmanship"—where every element feels intentional, weighted, and premium.

We employ a **High-Contrast Corporate** style. This balances the raw power of deep, saturated tones with the refined elegance of minimalist layouts. By combining heavy whitespace with high-impact metallic accents, we create a space that feels both institutional and cutting-edge. The emotional response should be one of absolute trust and exclusivity.

## Colors

The palette is defined by its depth and contrast. The **Deep Emerald** (#044a36) serves as the foundation, providing a professional and calming anchor that replaces traditional corporate blues. It is used for primary surfaces, headers, and key branding moments.

The **Vibrant Gold** (#f59e0b) is the system’s "metallic" spark. It must be used sparingly for high-priority calls to action, active states, and critical highlights. To maintain a metallic feel, use it in conjunction with subtle gradients or as a fine-line accent against the emerald background.

For typography, we utilize a Slate-based neutral scale to ensure legibility. On dark backgrounds, use high-transparency whites (90%+) for body text to maintain a soft but high-contrast reading experience.

## Typography

This design system uses a dual-type approach to balance modernity with readability. **Hanken Grotesk** is the voice of the system—it is sharp, contemporary, and carries a geometric precision that feels "engineered." It is reserved for headlines and display text.

**Work Sans** provides the functional backbone. Its grounded, neutral characteristics ensure that long-form data and professional reports remain highly legible. We use a generous line-height (1.5x) for body text to prevent visual fatigue. All labels and overlines should utilize `label-caps` to provide a clear structural hierarchy without adding visual bulk.

## Layout & Spacing

The design system follows a **Fixed Grid** model on desktop and a **Fluid Grid** on mobile. We utilize an 8pt spacing system to ensure mathematical harmony across all components.

- **Desktop:** A 12-column grid with a maximum container width of 1280px. Gutters are fixed at 24px to provide "breathing room" between content blocks.
- **Mobile:** A 4-column fluid grid with 16px side margins. 
- **Reflow:** Components should stack vertically on mobile, but padding within cards should decrease by one scale unit (e.g., from 24px to 16px) to maximize screen real estate.

## Elevation & Depth

Hierarchy is established through **Tonal Layering** and **Ambient Shadows**. Instead of traditional gray shadows, we use "tinted depth"—shadows on emerald surfaces should contain a hint of green (#022c22) to feel more integrated and natural.

- **Level 0 (Base):** The main background color.
- **Level 1 (Cards):** Subtle 1px borders in a lighter emerald tint or a very soft, diffused shadow (blur 12px, 5% opacity).
- **Level 2 (Dropdowns/Modals):** High-contrast outlines using the secondary Gold color for the top border only, creating a "gold-leaf" edge effect that signifies a premium overlay.

## Shapes

The shape language is **Soft and Disciplined**. We avoid the playfulness of hyper-rounded corners, opting instead for a professional 4px (0.25rem) radius on most UI elements. This keeps the interface feeling "architectural" and sturdy.

Larger containers like cards or modals may scale up to 8px, but never beyond. Buttons remain strictly rectangular with the base 4px radius to maintain a serious, executive tone.

## Components

### Buttons
- **Primary:** Deep Emerald background with White text. For a "High Performance" state, use a 1px Gold bottom border.
- **Secondary:** Transparent background with a 1px Deep Emerald border.
- **Action:** Solid Gold background with Deep Emerald text (used only for the single most important action on a page).

### Input Fields
Inputs use a "Ghost" style: 1px Slate-300 borders that transition to a 2px Deep Emerald border on focus. Labels are always positioned above the field in `label-caps`.

### Cards
Cards are flat with a subtle 1px border (#e2e8f0). For "Featured" content, the card should have a 4px Deep Emerald top-border "accent strip."

### Chips & Tags
Use a semi-transparent version of the primary color (Emerald at 10% opacity) with solid Emerald text. This keeps the interface clean and prevents "label soup" in data-heavy views.

### Lists
Lists use generous vertical padding (16px) and thin, 1px horizontal dividers. Interactive list items should have a Gold left-border highlight on hover.