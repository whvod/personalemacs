# j/k (up/down arrow) fix for Claude's menus doesn't work

The `.spacemacs` change in 418eced is meant to make j / k send down / up
to Claude in the eat terminal when it shows a pick-a-choice menu (trust-folder
prompt, permission questions). It doesn't work: in those menus j / k don't
move the selection.

Likely suspects:
- `my/claude-menu-p` doesn't match: it only looks at the last 2 lines for
  "enter to confirm · esc to cancel", and the footer may be worded or placed
  differently (or have trailing blank lines / box characters).
- The insert-state bindings in `eat-mode-map` may be shadowed by eat's own
  semi-char mode keymap or claude-code-ide's buffer keymap.
- `eat-self-input` with `'down` may need an event, not a symbol.

Meanwhile the pet (cursed-gotchi) forgives arrow keys in `eat-mode`, so using
the real arrows in Claude's menus no longer upsets it.
