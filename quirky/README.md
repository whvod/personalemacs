# quirky/

Toys for this Emacs config (and one for the terminal). The Emacs ones load from
`home/.spacemacs` (`dotspacemacs/user-config`, the `quirkyFeatures` block) out of
whichever branch is checked out in `~/git/personalemacs`; `git commit --ai` loads
from `~/.zshrc`.

## cursed-gotchi.el: a cursed spirit that eats your saves

![evolution line](assets/evolution.png)

| | |
|---|---|
| **Feeding** | Saving a file is a meal (+25 hunger, +10 XP). Saves within 30 s of a meal are only snacks (+2 hunger, no XP), so spamming `:w` doesn't farm levels. Timer-driven saves (your LaTeX `auto-save-visited-mode`) don't count; only saves made from a command do. |
| **Hunger** | Drops 20/hour while Emacs runs. When Emacs is closed (or the laptop sleeps for 10+ min) it sleeps and loses half that. At 0 it starves but doesn't die; its mood just falls quickly. |
| **hjkl vs arrows** | Every arrow key (`<left>`, `C-<up>`, …) costs 2 mood, makes it sulk for 30 s (narrowed grey eyes, `(¬_¬)`) and gets an echo-area complaint (at most one every 4 s). hjkl motions add a little mood. Arrows are forgiven in the minibuffer, terminals (including Claude's eat terminal), eshell and comint buffers (`cursed-gotchi-arrow-exempt-modes`). |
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

## gojo-splash.el: Hollow Purple while a window opens

Each new Emacs window with nothing to open (the GUI at startup and every
`emacsclient -c`) is covered for 5 seconds by a full-screen pixel-art cutscene
while the startup layout is built underneath: the pet in its Gojo form lifts the
blindfold, gathers Blue and Red, merges them into Hollow Purple and fires it. The
purple floods the screen, fades to black, and the finished layout shows. No home
screen, no windows jumping into place.

- `M-x gojo-splash` plays it over the current window; `M-x gojo-splash-stop` ends it.
- It is a borderless child frame over the window, so nothing underneath changes.
  Frames are timed by the clock: a busy Emacs drops some (~15 fps maximized) but
  it always ends on time.
- Tunable in `M-x customize-group RET gojo-splash`: `gojo-splash-duration` (5 s),
  `gojo-splash-fps`, `gojo-splash-pixel-size` (smaller is finer and slower).
- Uses the pet's sprites and palette from `cursed-gotchi.el`, whatever its level.
- Tests: `test/gojo-splash-test.el` (draws the story frame by frame, no display needed).

## git commit --ai: detailed commit messages you approve first

```sh
git commit -m "why I did this" --ai      # staged changes
git commit -am "note" --ai               # all tracked changes
git commit --ai                          # no note: Claude infers the why (or says it can't)
```

Claude reads what's about to be committed (diff, file list, branch, recent subjects,
test result) and writes a long-form message:

```
feat(quirky): add cursed-gotchi pet that eats saves

<what it does and the problem it solves>

What changed:
- ...
Why:
- ...            (from your -m note; "Not stated by the author." if unclear)
Testing:
- ...            (only what the test run shows; never invented)

Status: experimental - <reason>        stable | experimental | work-in-progress
Risk: low - <what could break>
```

It's printed in the terminal and **nothing is committed until you answer `y`**.
`e` opens it in your editor, `r` regenerates (optionally with a nudge, e.g. "shorter"),
`n` aborts and keeps it in `.git/AI_COMMIT_EDITMSG`. Your `-m` text is a note *to
Claude*, not the message. Everything else (`-a`, `--amend`, `-s`, `--no-verify`,
`--trailer`, paths) goes through to `git commit`; hooks still run.

| setting (per repo, `git config …`) | effect |
|---|---|
| `aicommit.testCommand "make -C quirky test"` | run before writing; pass/fail + output tail feed the Testing section |
| `aicommit.model` | default `claude-opus-5-5` |
| `aicommit.effort` | `low`…`max`, default `medium` (lower = faster) |

- Runs through the `claude` CLI with your Claude Code login: no API key, no tools,
  your hooks skipped, run outside the repo so no `CLAUDE.md` is read. Usage counts
  toward your Claude plan.
- It **sends the diff to Anthropic**. On repos where code mustn't leave the machine,
  just don't add `--ai`.
- Very large diffs: whole-file patches are sent smallest-first up to ~200 KB; the rest
  go as diffstat lines, and the tool tells you which.
- Wiring: `quirky/ai-commit.zsh` (sourced from `~/.zshrc`) defines a `git` function
  that only intercepts `git commit … --ai`; `~/.local/bin/git-ai-commit` also makes
  `git ai-commit …` work in any shell.
- Tests: `make -C quirky test-py` (temp repos, a stub `claude`, answers typed into a pty).

## Planned

See [`../issues/TODO.org`](../issues/TODO.org) (Features): rubber-duck AI, custom `zone` screensavers, haiku commit messages.
