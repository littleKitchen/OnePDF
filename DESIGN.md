# OnePDF Design System

OnePDF v1 is a native iPhone utility. It should feel like a system action: open, scan, verify, share, leave no history behind.

## Product Posture
- OnePDF is not a PDF manager, file browser, or marketing surface.
- The fastest correct path is always first: scan, then share.
- Thumbnails are evidence and correction controls, not a document library.
- No accounts, plans, cloud, history, onboarding carousel, decorative hero, or feature grid.

## Visual Language
- Use native SwiftUI and UIKit surfaces.
- Use system background and grouped background colors.
- Use one accent color for primary actions.
- Use SF Symbols only for functional meaning.
- Avoid gradients, decorative cards, illustrations, emoji, blobs, and marketing copy.

## Typography
- Use native Dynamic Type text styles.
- Recommended hierarchy:
  - `.title2.weight(.semibold)` for state titles.
  - `.headline` for compact section labels.
  - `.body` for context and recovery messages.
  - `.caption.weight(.semibold)` for page labels.
- Do not shrink important text to fit. Let content scroll.

## Spacing
- Use 16pt outer padding.
- Use 12pt spacing for related controls.
- Use 8pt spacing for tight label relationships.
- Keep one primary action per screen visually dominant.

## Components
- Empty state: short title, one sentence, one primary `Scan again` button.
- Result state: `Share PDF` first, page count second, thumbnails third.
- Recovery state: short title, one sentence, one recovery action.
- Thumbnail: stable slot, page label, delete control with at least 44pt target.

## Accessibility
- Touch targets are at least 44pt.
- Support Dynamic Type through accessibility sizes.
- VoiceOver must identify page number, delete actions, PDF readiness, and recovery actions.
- Body text contrast must meet at least 4.5:1.
- Visual order and accessibility order should match.

## Destructive Actions
- Deleting a non-final page is immediate.
- Deleting the final page requires confirmation because it clears the scan.
