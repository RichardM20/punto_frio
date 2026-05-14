---
name: Blue Chip Ledger
colors:
  surface: '#f8f9fc'
  surface-dim: '#d9dadd'
  surface-bright: '#f8f9fc'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f2f3f6'
  surface-container: '#edeef1'
  surface-container-high: '#e7e8eb'
  surface-container-highest: '#e1e2e5'
  on-surface: '#191c1e'
  on-surface-variant: '#444652'
  inverse-surface: '#2e3133'
  inverse-on-surface: '#f0f1f4'
  outline: '#747684'
  outline-variant: '#c4c5d4'
  surface-tint: '#3a58b7'
  primary: '#153998'
  on-primary: '#ffffff'
  primary-container: '#3452b1'
  on-primary-container: '#c3ceff'
  inverse-primary: '#b6c4ff'
  secondary: '#3f5aa9'
  on-secondary: '#ffffff'
  secondary-container: '#8ea8fd'
  on-secondary-container: '#1b3a88'
  tertiary: '#3c4250'
  on-tertiary: '#ffffff'
  tertiary-container: '#535968'
  on-tertiary-container: '#cbd0e1'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#dce1ff'
  primary-fixed-dim: '#b6c4ff'
  on-primary-fixed: '#00164f'
  on-primary-fixed-variant: '#1d3f9e'
  secondary-fixed: '#dbe1ff'
  secondary-fixed-dim: '#b5c4ff'
  on-secondary-fixed: '#00174c'
  on-secondary-fixed-variant: '#254290'
  tertiary-fixed: '#dde2f4'
  tertiary-fixed-dim: '#c1c6d7'
  on-tertiary-fixed: '#161c28'
  on-tertiary-fixed-variant: '#414755'
  background: '#f8f9fc'
  on-background: '#191c1e'
  surface-variant: '#e1e2e5'
typography:
  headline-lg:
    fontFamily: Manrope
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 32px
  headline-md:
    fontFamily: Manrope
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-bold:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
  price-display:
    fontFamily: Manrope
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 32px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 4px
  xs: 4px
  sm: 8px
  md: 16px
  lg: 24px
  xl: 32px
  container-padding: 20px
  gutter: 16px
---

## Brand & Style

The design system is engineered for the high-velocity retail environment, where speed of entry and clarity of data are paramount. The brand personality is authoritative yet helpful, acting as a reliable digital partner for business owners managing complex credit and debt transactions. 

The aesthetic follows a **Corporate Modern** style with a focus on functional minimalism. It prioritizes information density without sacrificing legibility. Every element is designed to feel intentional and precise, utilizing a structured hierarchy that guides the user’s eye from high-level summaries to specific line items. The look is clean and uncluttered, using ample white space and consistent alignment to reduce cognitive load during busy retail shifts.

## Colors

The palette is anchored by a deep, professional blue that signifies stability and trust. This primary blue is used for critical actions and navigation headers to establish a strong brand presence. 

Backgrounds utilize a series of subtle, cool-toned grays to differentiate between different functional zones—such as the main content area versus summary footers. Borders are kept light to maintain an airy feel, while typography uses high-contrast charcoal and slate tones to ensure accessibility. A soft tertiary blue is used for subtle highlights and container fills, indicating interactive or editable regions without overwhelming the visual field.

## Typography

This design system employs a dual-font strategy to balance character with utility. **Manrope** is used for headlines and financial figures to provide a modern, refined touch with its geometric clarity. **Inter** serves as the workhorse for all body text, forms, and labels, chosen for its exceptional readability at small sizes and its neutral, systematic feel.

Visual hierarchy is maintained through strict weight distribution. Section headers are bold and dark, while secondary descriptions and helper text are rendered in a lighter weight and softer gray. Monetary values are given significant visual weight to ensure they are the first thing a user notices in a debt management context.

## Layout & Spacing

The layout utilizes a dynamic content model that adapts to mobile and tablet screen sizes common in POS environments. A consistent 8px-based spacing system ensures a rhythmic vertical flow.

Elements are grouped logically using "safe zones"—inner paddings that prevent content from feeling cramped. For the debtor management module, a single-column stack is preferred for mobile to ensure large touch targets, while tablet views may split into a 2-column layout (debtor info on the left, line items on the right). A sticky footer is reserved for "Total" summaries and primary confirmations to keep them accessible regardless of list length.

## Elevation & Depth

Visual hierarchy in the design system is achieved through **Tonal Layering** and **Soft Ambient Shadows**. 

1.  **Base Surface:** The main background uses the lightest neutral gray.
2.  **Containers:** White cards or containers with very soft, diffused shadows (4px Y-offset, 12px blur, 5% opacity) represent the primary interaction layer.
3.  **Active Elements:** Primary buttons use a slightly deeper shadow to appear "raised" and more tactile.
4.  **Flat Depth:** Inactive or empty states (like an empty product list) use a light gray fill with no shadow and a dashed or thin solid border to indicate a "recessed" or secondary area.

## Shapes

The design system uses a **Rounded** shape language to soften the industrial nature of POS software. A standard radius of 0.5rem (8px) is applied to form fields, buttons, and small cards. 

Larger containers, such as the main product list or bottom sheets, use an increased radius of 1rem to 1.5rem to create a "nested" look that feels friendly and modern. This consistent rounding helps define interactive boundaries clearly, making the touch interface more forgiving and intuitive for the user.

## Components

### Buttons
Primary buttons are high-contrast, utilizing the primary blue with white text and a leading icon for clarity. They feature a slight gradient or subtle shadow to indicate pressability. Secondary buttons use an outlined style or the tertiary blue fill with primary blue text.

### Form Fields
Input fields are highly structured. Labels are permanently visible above the field in a bold, small font. The input area itself has a subtle background fill and a clear 1px border that darkens on focus. Icons (like a chevron for selects or a "user plus" for adding debtors) are placed on the right side to keep the left-aligned text clean.

### Product Chips & Lists
Items added to a debt entry appear as flat cards with a "remove" or "edit" affordance. They use high-contrast typography for the item name and price.

### Data Summary Bars
Located at the bottom of the screen, these components use a separate background tint to distinguish "Calculation" from "Input." The final "Confirm" button spans the full width of its container to maximize hit area.

### Empty States
Empty states use centralized, simplified iconography in a medium gray, paired with a clear instructional headline and a secondary "Call to Action" button nearby.