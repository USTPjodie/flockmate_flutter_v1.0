# Environmental Monitoring Mobile App - Design Guidelines

## Design Approach

**Selected Approach:** Mobile-First Utility Design with Material Design 3 principles, optimized for field use and outdoor conditions.

**Rationale:** This is a professional data collection tool requiring maximum efficiency, reliability, and usability in challenging field environments. The design prioritizes quick data access, efficient input, and clear visual hierarchy over aesthetic flourishes.

**Key Design Principles:**
1. **Field-First Functionality** - Large touch targets (min 48px), high contrast for outdoor visibility, one-handed operation where possible
2. **Immediate Clarity** - Critical metrics visible at a glance, color-coded status with instant recognition
3. **Efficient Input** - Minimize taps, optimize form flows, leverage device capabilities (voice, camera, GPS)
4. **Offline Resilience** - Clear sync status, confident offline mode, visible data state

---

## Core Design Elements

### A. Color Palette

**Light Mode Primary:**
- Primary: 142 71% 45% (Environmental green - trust, growth, nature)
- Primary Variant: 142 71% 35% (Darker green for active states)
- Background: 0 0% 98% (Soft white for reduced eye strain)
- Surface: 0 0% 100% (Pure white cards)
- Surface Variant: 142 20% 96% (Subtle green tint)

**Dark Mode Primary:**
- Primary: 142 60% 55% (Lighter green for OLED)
- Primary Variant: 142 60% 65%
- Background: 0 0% 8% (True black for OLED efficiency)
- Surface: 0 0% 12% (Elevated surface)
- Surface Variant: 142 15% 14%

**Semantic Colors (Both Modes):**
- Success: 142 71% 45% (Green - same as primary)
- Warning: 38 92% 50% (Amber - threshold warnings)
- Error: 0 84% 60% (Red - critical alerts)
- Info: 207 90% 54% (Blue - system notifications)

**Metric Status Colors:**
- Optimal: 142 65% 45%
- Warning: 38 85% 50%
- Critical: 0 80% 55%
- Offline: 220 10% 50%

**Text Colors:**
- Light mode: Primary text 0 0% 13%, Secondary 0 0% 38%
- Dark mode: Primary text 0 0% 95%, Secondary 0 0% 70%

### B. Typography

**Font Stack:**
- Primary: Inter (Google Fonts) - exceptional readability on mobile screens
- Monospace: JetBrains Mono - for numeric data and readings

**Type Scale (Mobile Optimized):**
- Display: 32px/38px, weight 700 (Dashboard headers)
- H1: 28px/34px, weight 600 (Screen titles)
- H2: 24px/30px, weight 600 (Section headers)
- H3: 20px/26px, weight 600 (Card titles)
- Body Large: 18px/26px, weight 400 (Primary content)
- Body: 16px/24px, weight 400 (Standard content)
- Body Small: 14px/20px, weight 400 (Supporting text)
- Caption: 12px/16px, weight 500 (Labels, timestamps)
- Button: 16px, weight 600 (Action text)
- Metric Display: 36px/42px, weight 700, JetBrains Mono (Live readings)

### C. Layout System

**Spacing Scale (Tailwind):**
- Core units: 2, 4, 6, 8, 12, 16, 20, 24
- Container padding: 4 (16px) mobile, 6 (24px) tablet
- Card spacing: Internal p-4, External gap-4
- Form fields: gap-4 between fields, gap-6 between sections
- Bottom sheet: pt-6 handle area, p-4 content

**Grid System:**
- Mobile (base): Single column, max-w-full
- Tablet (md:): 2-column for cards, single for forms
- Metric Cards: grid-cols-2 mobile, grid-cols-3 tablet
- Always use gap-4 for consistent spacing

**Safe Areas:**
- Top: pt-safe + pt-4 (status bar + padding)
- Bottom: pb-safe + pb-4 (home indicator + padding)
- Floating Action Button: bottom-safe + 16px offset

### D. Component Library

**Navigation:**
- Bottom Tab Bar: 5 tabs max, 64px height, active state with primary color fill
- Top App Bar: 56px height, elevation-1, with back button left, actions right
- Side Sheet: 320px width, swipe-to-open from left on tablets

**Metric Cards:**
- Compact Card: 160px height, rounded-2xl, p-4
  - Metric icon (32px) top-left with colored background
  - Large value display (36px) center
  - Trend indicator (+/-% with arrow) top-right
  - Timestamp caption bottom
- Detailed Card: Full-width, expandable accordion
  - Header same as compact
  - Chart area (200px height) when expanded
  - Min/max/avg stats row

**Data Entry:**
- Input Fields: h-14 (56px), rounded-xl, text-lg, with floating labels
- Numeric Keypad: Full custom keypad overlay for measurements
- Quick Actions: Floating speed dial (56px FAB) bottom-right
- Voice Input: Mic button inline with text inputs
- Camera Capture: Full-screen overlay with guide frame

**Forms:**
- Grouped sections with section headers (text-sm, font-semibold, mb-2)
- Field validation: Inline error text (text-sm, error color) below field
- Submit buttons: Full-width, h-14, rounded-xl, bottom-safe sticky

**Data Visualization:**
- Line Charts: 240px height, rounded corners, tooltips on touch
- Status Rings: 120px diameter, 12px stroke, animated fill
- Mini Sparklines: 48px height, subtle gray, in metric cards

**Alerts & Notifications:**
- Toast: 56px min-height, rounded-2xl, shadow-lg, 4s duration
- Alert Banner: Full-width, p-4, colored left border (4px)
- Bottom Sheet: Slide-up modal, 60% viewport max, drag handle
- Critical Alert: Full-screen modal, backdrop blur, requires action

**Lists & Data:**
- List Items: h-16, border-b, tap highlight
- Reading History: Timeline view with left accent line
- Photo Grid: grid-cols-3, aspect-square, gap-1

**Overlays:**
- Modal: max-w-md, rounded-t-3xl, slide-up animation
- Action Sheet: Bottom-aligned, rounded-t-2xl, options list
- Loading: Full-screen backdrop with centered spinner
- Offline Banner: Sticky top, amber background, icon + text

### E. Interaction Patterns

**Touch Targets:**
- Minimum: 48px × 48px (Apple HIG / Material)
- Preferred: 56px × 56px for primary actions
- Spacing: 8px minimum between adjacent targets

**Gestures:**
- Pull-to-refresh: On dashboard and lists
- Swipe-to-delete: On list items (history, alerts)
- Long-press: For additional options/context menus
- Pinch-to-zoom: On charts and photos
- Swipe navigation: Between metric details

**Animations:**
- Micro-interactions only: Button press (scale 0.96), toggle switches, checkbox marks
- Loading states: Skeleton screens (pulse animation)
- Transitions: 200ms ease-in-out for most, 150ms for touch feedback
- Page transitions: Slide (native feel) 300ms
- NO decorative animations, scroll effects, or complex motion

**Feedback:**
- Haptic: Light impact on button press, medium on success, heavy on error
- Visual: Primary color flash on success actions
- Toast confirmation: On background sync complete

---

## Mobile-Specific Patterns

**Home Dashboard:**
- Status bar: Sync status (cloud icon), connection indicator, time
- Metric cards grid: 2 columns, swipe for more
- Quick add FAB: Bottom-right, always visible
- Pull-to-refresh: Update all metrics

**Data Entry Flow:**
- Full-screen form with progressive disclosure
- Large numeric inputs with custom keypad
- Camera/GPS/Barcode buttons always visible
- Auto-save draft every 10 seconds
- Bottom CTA bar: Cancel (text) | Submit (primary button)

**Offline Mode:**
- Amber banner at top: "Offline - data will sync when connected"
- Queued items badge on sync icon
- Gray overlay on cloud-dependent features
- Clear "Last updated" timestamps

**Settings Hierarchy:**
- Grouped lists with section headers
- Toggle switches for binary options
- Chevron right for sub-menus
- Destructive actions in red at bottom

---

## Platform Adaptations

**iOS Specific:**
- SF Symbols for system icons
- Native iOS switches and pickers
- Swipe-back navigation
- Haptic feedback patterns

**Android Specific:**
- Material Icons
- Material switches and pickers
- System back button support
- Material ripple effects

**Cross-Platform:**
- Use Capacitor native UI where possible
- Consistent color scheme across platforms
- Shared component logic with platform-specific styling

---

## Images & Media

**Hero/Dashboard:**
- NO hero image - dashboard is data-first, metrics take priority
- Profile avatar: 40px circle in top app bar
- Site images: 16:9 aspect ratio cards in site selector

**Data Entry:**
- Photo attachments: Square thumbnails, 80px, rounded-lg
- Camera preview: Full-screen with guide overlay
- Barcode scanner: Full-screen with focus frame

**Empty States:**
- Illustration: Simple line art, 200px, centered, primary color
- Supporting text below explaining action needed
- Primary CTA button centered

**Icons:**
- Use Heroicons (outline for inactive, solid for active states)
- Metric icons: 24px in cards, 32px in headers
- Status icons: 16px inline with text
- Tab bar icons: 24px

This design system creates a professional, efficient mobile experience optimized for field use, with clear data hierarchy, touch-friendly interactions, and reliable offline functionality.