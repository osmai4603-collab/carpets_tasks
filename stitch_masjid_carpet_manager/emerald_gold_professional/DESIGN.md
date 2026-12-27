---
name: Emerald & Gold Professional
colors:
  surface: '#f8f9fa'
  surface-dim: '#d9dadb'
  surface-bright: '#f8f9fa'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f3f4f5'
  surface-container: '#edeeef'
  surface-container-high: '#e7e8e9'
  surface-container-highest: '#e1e3e4'
  on-surface: '#191c1d'
  on-surface-variant: '#3f4944'
  inverse-surface: '#2e3132'
  inverse-on-surface: '#f0f1f2'
  outline: '#6f7973'
  outline-variant: '#bec9c2'
  surface-tint: '#1b6b51'
  primary: '#004532'
  on-primary: '#ffffff'
  primary-container: '#065f46'
  on-primary-container: '#8bd6b7'
  inverse-primary: '#8bd6b6'
  secondary: '#775a1c'
  on-secondary: '#ffffff'
  secondary-container: '#fdd48a'
  on-secondary-container: '#785a1c'
  tertiary: '#323d50'
  on-tertiary: '#ffffff'
  tertiary-container: '#495468'
  on-tertiary-container: '#bdc8e0'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#a6f2d1'
  primary-fixed-dim: '#8bd6b6'
  on-primary-fixed: '#002116'
  on-primary-fixed-variant: '#00513b'
  secondary-fixed: '#ffdea5'
  secondary-fixed-dim: '#e8c179'
  on-secondary-fixed: '#261900'
  on-secondary-fixed-variant: '#5d4203'
  tertiary-fixed: '#d8e3fb'
  tertiary-fixed-dim: '#bcc7de'
  on-tertiary-fixed: '#111c2d'
  on-tertiary-fixed-variant: '#3c475a'
  background: '#f8f9fa'
  on-background: '#191c1d'
  surface-variant: '#e1e3e4'
typography:
  headline-lg:
    fontFamily: Noto Serif
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: 0px
  headline-md:
    fontFamily: Noto Serif
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
    letterSpacing: 0px
  headline-sm:
    fontFamily: Noto Serif
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
    letterSpacing: 0px
  body-lg:
    fontFamily: IBM Plex Sans
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 26px
    letterSpacing: 0px
  body-md:
    fontFamily: IBM Plex Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
    letterSpacing: 0px
  body-sm:
    fontFamily: IBM Plex Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
    letterSpacing: 0px
  label-lg:
    fontFamily: IBM Plex Sans
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: IBM Plex Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.5px
  numeral-data:
    fontFamily: IBM Plex Sans
    fontSize: 18px
    fontWeight: '700'
    lineHeight: 24px
    letterSpacing: 0px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 8px
  margin-mobile: 20px
  gutter-mobile: 12px
  touch-target-min: 48px
  stack-sm: 8px
  stack-md: 16px
  stack-lg: 24px
---

## Brand & Style
This design system is crafted for high-utility professional environments within an Islamic context. It balances spiritual dignity with the rigorous demands of field operations. The aesthetic is **Corporate Modern**, prioritizing clarity, speed of recognition, and rhythmic balance. 

The target audience consists of professional field workers who require an interface that feels both culturally resonant and technically dependable. The emotional response should be one of "Trustworthy Serenity"—reducing cognitive load through structured layouts while maintaining a premium, respectful atmosphere through the use of emerald and gold accents.

## Colors
The palette is anchored by **Emerald Green**, symbolizing growth and life, used primarily for action buttons, headers, and "Completed" states. **Sand Gold** is used sparingly as a secondary accent for highlights, iconography, and subtle borders to evoke quality and heritage without sacrificing legibility.

- **Backgrounds:** A crisp Off-white (#F9FAFB) is used to minimize glare during outdoor field use.
- **Semantic Logic:** 
    - **Green:** Success, Completion, and "Due" items.
    - **Orange/Amber:** Active "In Progress" states.
    - **Red:** High-priority "Debt" or "Important" alerts.
    - **Grey:** Drafts, inactive states, and secondary metadata.

## Typography
The system uses a dual-font approach. **Noto Serif** provides an authoritative and elegant feel for headlines, echoing traditional calligraphy styles. **IBM Plex Sans** is used for all body text, inputs, and labels to ensure maximum technical legibility for field workers.

- **RTL Orientation:** All text is Right-to-Left (Arabic) as the primary direction.
- **Numerals:** Financial data, quantities, and technical measurements must use Western Arabic numerals (123) for clarity and to prevent ambiguity in professional reporting.
- **Scale:** Body sizes are slightly enlarged (16px base) to accommodate outdoor viewing and rapid scanning.

## Layout & Spacing
This design system follows a **Fixed Grid** model optimized for mobile devices. 

- **Grid:** A 4-column grid for mobile with 20px outer margins and 12px gutters. 
- **RTL Logic:** Layouts flow from right to left. The primary action (e.g., "Submit" or "Forward") should be placed on the left side of a bottom bar (the "end" of the flow), while "Back" or "Cancel" sits on the right.
- **Field Ergonomics:** All interactive elements maintain a minimum touch target of 48x48px. Vertical spacing between form fields is a consistent 24px (stack-lg) to prevent accidental taps.

## Elevation & Depth
The system utilizes **Tonal Layers** rather than heavy shadows to maintain a clean, professional look. 

- **Surface 0:** Main background (Off-white).
- **Surface 1:** Cards and input containers. These use a subtle 1px border in a light grey or sand-gold tint rather than a shadow.
- **Surface 2:** Floating Action Buttons (FAB) and Modals. These use a soft, wide-spread ambient shadow (Color: Emerald-tinted Dark, Alpha: 8%, Blur: 12px) to signify priority.
- **Visual Depth:** Active states are indicated by a subtle inner glow or a fill color change to the Secondary (Gold) color.

## Shapes
The shape language is **Rounded**, reflecting the soft geometry often found in Islamic architecture (arches and domes). 

- **Buttons & Inputs:** 0.5rem (8px) corner radius. This provides a modern, accessible feel that is friendlier than sharp corners but more professional than pill shapes.
- **Cards:** 1rem (16px) corner radius to clearly encapsulate grouped information.
- **Progress Indicators:** Linear indicators use rounded caps for a smoother visual transition.

## Components
- **Buttons:** Large (minimum 56px height for primary actions). Primary buttons use Emerald Green with White text. Secondary buttons use an Off-white fill with Emerald borders.
- **Status Chips:** Small, high-contrast labels. "Completed" chips use Emerald green backgrounds with white text; "Debt/Urgent" use Red backgrounds.
- **Input Fields:** Outlined style with a 1px border. When focused, the border thickens to 2px and changes to Sand Gold. Labels must remain visible (Floating Label style).
- **Cards:** Used for data summaries. Cards should have a subtle 4px top-border color-coded to the status of the item (e.g., an "In Progress" task card has an Orange top-border).
- **Navigation:** A Bottom Navigation Bar with 4-5 icons. Labels are mandatory. The active state is indicated by an Emerald icon and a Sand Gold underline.
- **RTL Adaptations:** Icons that show direction (arrows, progress bars) must be flipped. Icons that are symmetrical or represent tools (camera, search) remain unflipped.