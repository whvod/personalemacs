# quirky/

Toys for this Emacs config. Loaded from `.spacemacs` (`dotspacemacs/user-config`,
the `quirkyFeatures` block) out of whichever branch is checked out in
`~/git/personalemacs`.

## cursed-gotchi.el: a cursed spirit that eats your saves

![evolution line](assets/evolution.png)

| | |
|---|---|
| **Feeding** | Saving a file is a meal (+25 hunger, +10 XP). Saves within 30 s of a meal are only snacks (+2 hunger, no XP), so spamming `:w` doesn't farm levels. Timer-driven saves (your LaTeX `auto-save-visited-mode`) don't count; only saves made from a command do. |
| **Hunger** | Drops 20/hour while Emacs runs. When Emacs is closed (or the laptop sleeps for 10+ min) it sleeps and loses half that. At 0 it starves but doesn't die; its mood just falls quickly. |
| **hjkl vs arrows** | Every arrow key (`<left>`, `C-<up>`, …) costs 2 mood, makes it sulk for 30 s (narrowed grey eyes, `(¬_¬)`) and gets an echo-area complaint (at most one every 4 s). hjkl motions add a little mood. Arrows are forgiven in the minibuffer, terminals, eshell and comint buffers (`cursed-gotchi-arrow-exempt-modes`). |
| **Mood → XP** | Happy (mood ≥ 70) meals give 1.5× XP; sad (< 30) give 0.5×. Arrow keys literally slow its evolution. |
| **Levels** | XP for level N = 60·(N−1)². Level 10 is 4,860 XP, roughly 1–2 weeks of normal work. |
| **Evolution** | Lv 3 Grub, Lv 6 Inventory Wyrm, Lv 10 **Gojo**. Each evolution plays a *Domain Expansion* in the pet window (it pops up if hidden). |

### Keys

| where | key | does |
|---|---|---|
| anywhere | `SPC o g` | show / hide the pet window |
| anywhere | `SPC o G` | one-line vitals in the echo area |
| pet window | `p` | pet (+8 mood, once per 2 min) |
| pet window | `h j k l` | play: it hops that way, +0.5 mood |
| pet window | arrows | it flinches. Also counts as a betrayal. |
| pet window | `v` | cycle a preview of every form (see Gojo now) |
| pet window | `d` | replay the Domain Expansion |
| pet window | `r` | rename |
| pet window | `q` / `?` | hide / help |

The mode line shows `(^ω^) Lv4 ■■■■□` (face, level, hunger). Click it to open the window.
`M-x cursed-gotchi-reset` starts over from an egg.

### Files

- `cursed-gotchi.el`: the package (no dependencies; Emacs 28+).
- `test/cursed-gotchi-test.el`: ERT tests. Run with `make -C quirky test`; `make -C quirky compile` byte-compiles with warnings as errors.
- State lives in `~/.emacs.d/.cache/cursed-gotchi.eld` (outside the repo). Delete it to hatch a new egg.

Notes: if two Emacs instances run at once, the last one to save wins.
Everything tunable is in `M-x customize-group RET cursed-gotchi`.

## Planned

See [`../todo/`](../todo/): rubber-duck AI, custom `zone` screensavers, haiku commit messages.
