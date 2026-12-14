# This machine

Notes for Claude Code on every project here. Kept in
~/git/personalemacs/home/.claude/CLAUDE.md, linked to ~/.claude/CLAUDE.md.

## The computer

- ThinkPad L380 Yoga: x86_64, 8 cores, 7.5 GB RAM. Linux Mint 22.3 (Ubuntu
  24.04 base), X11, zsh.
- No passwordless sudo. When something needs `sudo apt install ...`, say so
  and give the user the line to type as `! sudo apt install ...`; don't
  look for workarounds.
- Clipboard: `xclip -selection clipboard`. Screenshots: `gnome-screenshot -a -f FILE`.
- No node / npm (so no Copilot CLI yet).

## Where Claude runs

Usually inside Emacs (Spacemacs, running as a daemon), through
claude-code-ide: the user's config is ~/git/personalemacs (~/.spacemacs is a
link to its home/.spacemacs). The IDE window (`SPC a i ...`) shows Claude in
the pane on the right.

- Pictures the user pastes to Claude (`SPC a i p`) arrive as a path under
  ~/.cache/ide-shots/: read the file to see it.
- After changing home/.spacemacs, the running Emacs only gets it after a
  restart (`SPC q r`) or after loading the changed part with
  `emacsclient --eval`; say which.
- Don't leave the user's Emacs waiting on a question: avoid commands that
  prompt (`y-or-n-p`) when driving it through `emacsclient`.

## C

- gcc, gdb, make in /usr/bin. clangd for the editor (if missing:
  `sudo apt install clangd`).
- Small practice programs (like ~/git/andurillInterview) are single files
  built with `gcc -std=c11 -Wall -Wextra -g -o NAME.out NAME.c`; that's
  what `SPC a i b` runs.

## TI: Code Composer Studio 12.8.1 (C2000)

- Installed in ~/ti/ccs1281/ccs. Compilers in ccs/tools/compiler/:
  ti-cgt-c2000_22.6.1.LTS (`cl2000`; the one in use), ti-cgt-arm_20.2.7.LTS,
  ti-cgt-armllvm_3.2.2.LTS.
- CCS projects (a `.ccsproject` file) on this machine:
  ~/git/MCU1-S2-Lab-Code and ~/git/STE-51482-Clean-Slate. Both target a
  TMS320F28335 (C28x with FPU32, DSP2833x header files, XDS110 probe,
  targetConfigs/TMS320F28335.ccxml).
- Build without the CCS window, from anywhere in the project:
  `~/git/personalemacs/ide/ccs.sh build [DIR] [CONFIG]` (CONFIG defaults to
  Debug; output in DIR/Debug/). Load onto the board and run:
  `ide/ccs.sh load [DIR]` (only works with the probe plugged in). Builds use
  their own workspace (~/.cache/ccs-headless), so they work with the CCS
  window open.
- Compiler messages look like
  `"../src/main.c", line 12: error #20: identifier "x" is undefined`,
  paths relative to DIR/Debug/. Remarks (`remark #...-D`) are notes, not errors.
- Debug/ is generated (makefiles too): never edit it, don't commit it.
- Known problem (Dec 2026): both projects fail with `cannot open source file
  "DSP2833x_McBSP.h"`: that TI header (from C2000Ware's DSP2833x headers) isn't
  in the repos or on the machine.
- C2000 facts that bite: `char` is 16 bits (CHAR_BIT 16, sizeof(int) == 1),
  `int` is 16 bits and `long` 32; there's no byte addressing; no gdb (debug
  in the CCS window, or with DSS: ccs/ccs_base/scripting/bin/dss.sh).
