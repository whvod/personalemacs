# Custom zone screensavers: Matrix rain and an A350F cargo door

Emacs has a built-in screensaver, `zone`. Write new animations for it:

1. **Matrix rain**: green katakana/digit columns falling at different speeds, bright head,
   fading tail.
2. **A350F cargo door**: an ASCII A350F main-deck cargo door swinging from 0° to 101° (and
   back), with the angle readout ticking alongside.

## Implementation notes

- A zone program is a function that takes over the `*zone*` buffer (a copy of the
  window's text) and loops until `(input-pending-p)`. `zone-programs` is a *vector*:
  register with `(setq zone-programs (vconcat zone-programs [zone-pgm-matrix-rain]))`,
  or test one directly with
  `(let ((zone-programs [zone-pgm-matrix-rain])) (zone))`.
- Loop shape: draw frame → `(sit-for 0.05)` → `(unless (input-pending-p) …)`.
- Matrix rain: per-column state vector (head row, speed, length); repaint only changed
  cells with `put-text-property` faces (bright `#d1fae5` head → `#22c55e` → `#14532d`).
  Katakana fall back to a CJK font: check alignment, or use half-width katakana / digits.
- Cargo door: draw the fuselage section and hinge line, rotate the door polyline about the
  hinge by θ and rasterize with `/ | \ _` (or Braille dots for sub-cell resolution).
  Ease-in/out 0°→101°, pause, close. Show `θ = 87.4°` and a "door open / locked" status
  label to match the real indication.
- Spacemacs knob: `dotspacemacs-zone-out-when-idle` (currently `nil`) → e.g. `300`.

## Must-haves

- [ ] Any key exits immediately and restores the buffer (zone does this if we poll input).
- [ ] No CPU burn: ≤ 20 fps and nothing while Emacs is unfocused.
- [ ] `M-x zone-matrix` / `M-x zone-cargo-door` to preview each one.
