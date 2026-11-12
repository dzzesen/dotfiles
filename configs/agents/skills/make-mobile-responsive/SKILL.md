---
name: make-mobile-responsive
description: "Post-implementation pass that makes newly built web pages fully usable on mobile without changing desktop presentation. Use after a desktop-first feature is implemented and reviewed: audit the page at a small touch viewport, apply breakpoint-scoped mobile fixes, keep desktop pixel-identical, and verify both viewports in the browser. Framework-agnostic."
disable-model-invocation: true
---

# Make web content mobile responsive (retrofit pass)

Run this pass AFTER new web UI is implemented and already works on desktop. Developing
desktop-first without thinking about responsiveness is the accepted workflow — this skill
is the deliberate second pass that retrofits mobile.

## Golden rule

Mobile changes must not alter desktop rendering. Desktop is the already-approved state.
Write mobile styles so that everything above the project's desktop breakpoint renders
exactly as before the pass. The only exceptions are functional fixes the user explicitly
approves (for example: truncating long names on desktop too).

Do not use this pass to grow the design system or refactor shared components. Make local,
scoped changes in the affected templates/components.

## Step 1 — Learn the project's responsive system

Before changing anything, determine:

- Which CSS approach the project uses (utility classes, component CSS, plain media queries)
  and what its breakpoints are (e.g. 640/768px, `sm:`/`md:`, custom variants).
- How the mobile breakpoint relates to layout switches (e.g. where a sidebar appears).
- Whether a build/compile step must rerun for CSS changes to take effect, and whether
  the browser caches the built CSS (hard-reload after rebuild).
- Whether the project's formatter/linter can parse the template language (Django/Jinja
  and similar often break generic formatters — scope formatting to what the tool supports).
- Project rules in AGENTS.md about browser verification, test data, and databases.

## Step 2 — Inventory and desktop baseline

1. List everything the feature touched (`git status`, `git diff` against the base).
   The pre-change state is the desktop truth.
2. In a browser at a typical desktop viewport (e.g. 1440×900), capture a baseline for
   every region you may affect: screenshot plus measured geometry — element widths,
   heights, grid columns, alignment (`justify-*`), computed `cursor`, and which action
   elements are visible. You will re-check these numbers after the pass.

## Step 3 — Mobile audit

Emulate a small touch viewport (e.g. 360×800, mobile, touch) and hard-reload. Check:

- Horizontal overflow: `scrollWidth > clientWidth` on the document.
- Tap targets: interactive elements comfortably large (~44px), not clipped or pushed
  off-screen.
- Text: long names/titles should truncate, not stretch rows or the page.
- Hover-only affordances: anything revealed on hover is unreachable on touch and needs
  an alternate control.
- Drag and drop: HTML5 drag doesn't work on touch; needs a touch alternative or gated
  feedback.
- Sticky/fixed chrome: headers must not duplicate or stack after page updates.
- Partial-page updates (HTMX/Turbo/live views): actions must not cause scroll jumps
  (page jumping to bottom/top) or duplicate IDs.
- Console errors/warnings introduced by the new UI.

## Step 4 — Apply scoped fixes

Use the project's own responsive mechanism. The universal pattern:

- Change the base (unprefixed) style to the mobile value, then restore the original
  value at the desktop breakpoint. Or: add mobile-only elements hidden at desktop, and
  give desktop-only elements a hidden-on-mobile class.
- Never achieve a mobile effect by editing a desktop-only rule.
- Gate JavaScript interactions by capability, not by guesswork:
  - Desktop-only interactions (drag feedback, hover popovers):
    `window.matchMedia('(hover: hover) and (pointer: fine)')`.
  - Mobile-only interactions (whole-card tap navigation):
    a viewport-width check below the desktop breakpoint.
- If a mobile fix would visibly change desktop, stop and ask the user first. Record
  their decision and scope accordingly.

### Fix catalog (recurring patterns)

1. **Truncation chain.** Ellipsis requires the text item and every flex/grid ancestor
   to be allowed to shrink (`min-width: 0` in flexbox, or the framework equivalent).
   Sibling controls get `shrink-0`. Symptom when missing: page-wide horizontal overflow,
   not just missing ellipsis.
2. **Compact mobile widths.** Give inputs/selects fixed compact widths on mobile and
   restore original widths at the desktop breakpoint. Cap wrapping control groups with
   a mobile-only `max-width`, restored to none on desktop.
3. **Partial-update targets.** Target the smallest swap region, never the whole page
   container — whole-page swaps reset scroll. Elements outside the target that must
   still update (headers, action bars) go through out-of-band swaps with stable IDs,
   otherwise swapped-in chrome duplicates.
4. **Hover affordances → touch equivalents.** Reveal action buttons on touch via the
   framework's touch/mobile variant; pair icons and labels (icon visible below the
   breakpoint, text label visible above it).
5. **Whole-card taps.** To let a mobile user tap anywhere on a card: tag the candidate
   action elements, on click find the one visible at the current viewport and click it,
   gated by the mobile viewport check so desktop clicks are unchanged.
6. **Gated drag feedback.** Keep locked/undraggable items non-draggable. Simulate the
   attempted drag: record `pointerdown` coordinates only for fine pointers, trigger on
   `pointermove` after a small threshold (~8px), set a flag the click handler consumes
   (so the post-drag click doesn't also navigate), animate the shake respecting
   `prefers-reduced-motion`, and notify global UI (banner) via a window event. Touch
   devices never arm the handler, so nothing fires.
7. **Dropdowns on mobile.** Render suggestion panels above the field to avoid soft-keyboard
   overlap; cap panel height with internal scrolling; truncate long entries. Ask the user
   whether desktop keeps the original placement.
8. **Scroll containment.** Constrain only the lists that need internal scrolling. A
   mobile section that traps page scroll is a bug; restore desktop scroll behavior at
   the breakpoint.
9. **Mobile-only chrome.** Where a desktop layout can't compress, add a mobile-only
   block hidden at desktop and hide the original below the breakpoint. Keep mobile
   controls outside scrollable list containers.
10. **Icons.** Match sibling button icon canvas/sizing; don't mix emoji and SVG iconography.
11. **External flows.** Mobile links that leave the page (upgrade, checkout) open in a
    new tab so the user doesn't lose context.
12. **Row height and centering.** Compact single-line rows; vertically center avatar and
    name; labels that add height may be removed if the user prefers.
13. **Cursors.** Scope `cursor-pointer`/`grab` classes by breakpoint (mobile tap cursor
    vs desktop grab cursor).

## Step 5 — Desktop-preservation audit

Re-read the complete diff. For every base-level class/style change ask: "how does this
render at the desktop breakpoint?" Any leak needs a breakpoint restore. Re-measure the
baseline geometry from Step 2 — it must match. Also test just below and just above the
main layout breakpoint (e.g. sidebar appearing) in both directions.

## Step 6 — Browser verification

- Verify at BOTH the small touch viewport and the desktop viewport, hard-reloading after
  any CSS rebuild (cached CSS makes new classes look broken).
- Use REAL gestures for gesture-dependent behavior (real mouse drag for drag attempts,
  real taps on emulated touch). Synthetically dispatched PointerEvents often do not
  trigger framework window listeners — they produce false negatives that make working
  code look broken.
- Run the probes from `browser-probes.js` (same directory) via the browser's script
  evaluation: overflow, media-query state, row centering, truncation, swap integrity,
  element visibility.
- Keep verification non-destructive; use test/staging identities per project rules.
- Check the console in both viewports — no new errors or warnings.

## Step 7 — Validation

Run the project's own build, test, and check commands (and template/CSS build if separate).
Run the test suite if present. Confirm the diff has no stray whitespace/conflict markers.

## Step 8 — Report

Summarize: mobile fixes applied (grouped by surface), proof that desktop is unchanged
(baseline vs after), validation results, and any decision that affects desktop. Leave
changes uncommitted unless the user asks.

## Pitfalls (field-tested)

- `truncate` without a shrinkable-ancestor chain causes horizontal page overflow.
- New CSS classes require a rebuild; browser-cached CSS makes new utilities appear broken
  until a hard reload.
- Swapping a whole page container causes a jump to the bottom; target the inner partial.
- Updates that bypass out-of-band swaps duplicate sticky headers.
- Unscoped cursor/hover classes leak desktop presentation (locked cards, list rows).
- Synthetic pointer events are not real gestures for window-level framework listeners.
- Emulated touch flips media-gated code paths — explicitly verify both configurations.
- Generic formatters/linters may not parse template languages; don't let them rewrite
  unrelated template sections.
- Removing device-specific feedback globally (because it misbehaves on one device class)
  is wrong — gate it to the device class where it belongs.

## Definition of done

- Small touch viewport: no horizontal overflow; every action reachable and usable by
  touch; text truncates; no scroll jumps; hover-only features have touch equivalents;
  drag feedback (if any) stays silent on touch and works with a real mouse.
- Desktop viewport: rendering identical to the pre-pass baseline, except user-approved
  functional changes.
- Build, tests, and checks pass; no new console errors in either viewport.
- Reported and left uncommitted for review.