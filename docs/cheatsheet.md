# Cheat sheet

Details and the reasons behind each one are in comments next to the config
itself (`home/.spacemacs`, `git/aliases.gitconfig`).

## git (`git/aliases.gitconfig`)

Add `--stat` to any of these for just the files. In a terminal they open
in Emacs, in a window of their own, saved under `/tmp/git-view/`
(`git/view.sh`): diffs dressed like VS Code's (a summary on top, a bar per
file and per change with ↗ Open / ⇄ Side by side buttons, line numbers),
the summary as an Org outline. Each added line has a mark on the left:
green ✓ on GitHub, blue ↑ committed but not pushed, amber ✎ not committed,
purple + staged.
Piped (`git last | grep foo`) or with `GIT_VIEW=term`, they print as usual.

In a git view: `TAB` / `S-TAB` next / previous hunk, `}` / `{` next /
previous file, `RET` open that line in the real file, `s` this file side
by side (before | after), `r` the raw diff and back, `q` close the window
(org summary: `TAB` folds a section).

| command | shows |
|---|---|
| `git summary` | one screen: branch, ahead/behind GitHub, staged / not staged / untracked files, unpushed commits |
| `git unpushed` | everything GitHub doesn't have yet: unpushed commits + uncommitted edits |
| `git staged` | what the next commit will contain |
| `git last [N]` | what the last N commits changed, as one diff (default 1) |
| `git since <when>` | everything changed since a time: `git since yesterday`, `git since "2 hours ago"`. Write units in full (`minutes`, not `min`); words git doesn't know get BAD INPUT + suggestions |
| `git commit --ai` | Claude writes a detailed commit message; commits only on y |
| `git custom` | this list, with the notes from `git/aliases.gitconfig`; in zsh, `git -h` adds it under git's own list |

## Claude terminal (`SPC a c ...`)

| key | does |
|---|---|
| `SPC a c c` / `t` | start Claude / show-hide its window |
| `SPC q r` | restart Emacs; running Claude sessions come back (`claude --resume`), layout opens in the project |
| `SPC q q` | quit; the next start is fresh: the layout opens in `~`, home screen in the editor |
| `a` in the explorer | Claude for the project under the cursor (started if needed) |
| `SPC w +` | flip two windows between side by side and stacked; the explorer column doesn't count and stays put |
| `Esc` | goes to Claude: stop a reply, close `/btw`, cancel a menu |
| `C-<end>` / `C-<home>` | jump to the bottom / top of Claude's output |
| `C-c C-j` | copy mode: `v` / `y` / hjkl; `i` to type again |
| drag | selects (copies nothing yet) |
| right-click | menu: **Copy** the selection / **Paste "preview…"** |
| `C-y`, `C-S-v` | paste |
| middle-click | nothing (no surprise pastes) |
| `SPC SPC SPC` (quick) or `M-m` | the SPC menu while typing in Claude |
| `/exit` | end the Claude session |

## ide-mode (`SPC a i ...`)

A separate Emacs window for one project, like VS Code: explorer, editor,
terminal, and an AI pane you show and hide. The startup window is left alone.

| key | does |
|---|---|
| `SPC a i i` | open this project's IDE window (again: go back to it) |
| `SPC a i a` or `Ctrl+Alt+B` | show / hide the AI pane on the right: Claude (`Ctrl+Alt+B` works while typing in Claude too) |
| `SPC a i s` | switch this window's AI: claude, copilot or personalserver (the old one keeps running) |
| `SPC a i b` | build: CCS project → CCS 12.8.1 builds it; Makefile → `make`; else this `.c` file with gcc → `NAME.out` |
| `SPC a i r` | build and run in the IDE's terminal (CCS: load onto the board and run) |
| `SPC a i d` | debug in gdb, inside the IDE layout: the gdb prompt in the output pane, the program's output under it, the source (with the arrow) in the editor; the AI pane stays. `SPC a i r` gives the terminal back. CCS: offers the CCS window |
| `SPC a i D` | open Code Composer Studio |
| `SPC a i m` | 3-way merge of a conflicted file (picks one if this isn't) |
| `SPC a i M` | ask Claude to resolve a conflicted file |
| `SPC a i p` | picture on the clipboard (or drag over the screen) → AI pane; Claude sees the picture, others get its OCR text |
| `SPC a i o` | OCR a picture (clipboard or screen area) → its text on the clipboard |

Build errors: `RET` on one, or `SPC e n` / `SPC e p`, jumps to the line.
In gdb: `C-x C-a C-b` sets a breakpoint on this line; the gud buffer takes
gdb commands (`break f`, `run`, `next`, `step`, `print x`, `continue`,
`quit`). Locals, stack and breakpoints windows: `M-x
gdb-display-locals-buffer` and the like.

3-way merge (four panes: yours | theirs, result | ancestor), in a window
of its own with an analysis on the left: what's merging into what, each
side's commits (✓ on GitHub / ↑ not pushed, ◆ the ones that changed this
file), the conflicts, warnings, and what `git push` will send after.
Keys in the small control window at the bottom:

| key | does |
|---|---|
| `n` / `p` | next / previous conflict |
| `a` / `b` | take yours / theirs |
| `+` | keep both |
| `i` | show / hide the analysis |
| `?` | all the keys |
| `q` | done (`y`): saves, stages when no conflict is left, closes the window |

- copilot needs `npm install -g @github/copilot`, then `copilot login`.
- personalserver uses the same settings as the rubber duck:
  `git config --global quirky-ai.serverUrl http://HOST:PORT/v1` and
  `git config --global quirky-ai.serverModel MODEL` (token, if any, in
  `$QUIRKY_AI_SERVER_KEY`). It's a gptel chat: `C-c RET` sends.
- CCS from a shell (or Claude): `~/git/personalemacs/ide/ccs.sh build [DIR]`,
  `ide/ccs.sh load [DIR]` (needs the XDS probe plugged in).

## ansi-term (`SPC '`)

| key | does |
|---|---|
| `SPC '` | terminal in this window; again to go back (`M-m '` from inside it) |
| `Esc`, `C-r`, `C-w`... | go to the shell (zsh vi mode, history search) |
| `SPC SPC SPC` or `M-m` | the SPC menu |
| `C-S-c` | copy the selection (copy mode if nothing is selected) |
| right-click | same Copy / Paste menu as in Claude |
| `C-c C-j` / `i` | copy mode / back to typing |

## Org (`issues/TODO.org`)

| key (normal state) | does |
|---|---|
| `TAB` / `S-TAB` | fold this heading / the whole file |
| `t` (or `C-c C-t`) | cycle TODO → CHECK → DONE |
| `M-RET` | new heading or list item below this one (after its notes), in the same style |
| `C-c C-c` | tick the checkbox on this line; refresh a `[/]` count |
| `M-j` / `M-k` | move a heading with its body down / up |
| `SPC a o a` / `SPC a o c` | agenda / capture a quick note |

## qutebrowser (`home/.config/qutebrowser/config.py`)

The browser, driven like vim. Two modes: **normal** (keys move around)
and **insert** (typing into the page): click a text box or press `i` to
type, `Esc` to stop.

| key (normal mode) | does |
|---|---|
| `j` `k` / `h` `l` | scroll down, up / left, right |
| `gg` / `G` | top / bottom of the page |
| `C-d` / `C-u` | half a page down / up |
| `f` / `F` | follow a link (type the letters shown on it) / into a new tab |
| `H` / `L` | back / forward |
| `o` / `O` | open a page or search / in a new tab (`o g words` searches Google, also `gh`, `w`, `yt`, `ti`) |
| `J` / `K` | next / previous tab; `3T` goes to tab 3 |
| `gJ` / `gK` | move the tab right / left |
| `d` / `u` | close the tab / reopen it |
| `r` | reload |
| `/` then `n` `N` | search the page, next / previous match |
| `yy` / `pp` | copy the URL / open the URL you copied |
| `v` | select text with the keyboard, `y` copies it |
| `:` | command line (`:help` for everything) |

With Emacs:

| key | does |
|---|---|
| `C-e` (typing in a box) | edit the text in Emacs. `:w` updates the page, `:wq` sends it and closes, `:q!` closes without sending |
| `,e` | edit the URL in Emacs, then go there |
| `,E` | open this page in Emacs's browser (eww) |
| `,s` | the page's source, in Emacs |
| `,r` | reload `config.py` after editing it |

Links opened from Emacs (Org links, `&` in eww) open in qutebrowser.
`SPC a Q` opens qutebrowser from anywhere in Emacs: on the web address
under the cursor if there is one, otherwise its start page. `SPC a q`
opens the page inside Emacs instead, in EAF's browser (`f` follows a
link, `H` / `L` back / forward, `o` another address, `x` closes).

## zsh

| key | does |
|---|---|
| `Esc` then `yy` / `p` | copy the command line / paste, using the system clipboard (`home/.zsh-clipboard.zsh`) |
| `C-r` | search history |

## Pet (`quirky/cursed-gotchi.el`)

| key | does |
|---|---|
| `SPC o g` / `SPC o G` | pet window / stats in one line |
| `SPC o t` | rubber duck (asks before sending anything) |

In the pet window: `p` pet, hjkl play, `v` preview every form, `d` replay the
Domain Expansion, `r` rename.

The pet is a purple pixel-art cursed spirit named Nomi:
- Saving feeds it. A save within 30 seconds of the last meal is only a snack
  with no XP, so spamming `:w` doesn't level it.
- It gets hungry while Emacs runs, and at half the rate while Emacs is
  closed. It can starve, but it can't die.
- Arrow keys upset it ("hjkl. We talked about this."); hjkl makes it a little
  happier. A sad pet earns XP more slowly.
- Evolutions: cursed egg → Grub (level 3) → Inventory Wyrm (level 6) → Gojo
  (level 10), each with a "Domain Expansion" starfield.
  [`quirky/assets/evolution.png`](../quirky/assets/evolution.png) shows all four.

More in [`quirky/README.md`](../quirky/README.md).
