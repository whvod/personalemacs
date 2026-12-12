# Learning notes: bash and Emacs Lisp

## 2026-12-11

### Claude terminal keys (Claude runs inside Emacs, in an `eat` terminal)

| key            | what it does                                                     |
|----------------|------------------------------------------------------------------|
| `C-<end>`      | jump to the bottom of Claude's output ("N new messages ↓")       |
| `C-<home>`     | jump to the top                                                  |
| `PgUp`/`PgDn`  | scroll Claude's output                                           |
| `Esc`          | goes to Claude: stop a reply, close `/btw`, cancel a menu        |
| `C-c C-j`      | copy mode (read-only text: `v`, `y`, hjkl); `i` to type again    |

Why `C-<end>` didn't work: Emacs had it bound to `end-of-buffer`, so the
key never reached Claude. Fix in `.spacemacs`:

```elisp
(evil-define-key 'insert eat-mode-map   ; insert state, eat buffers only
  [C-end]  #'eat-self-input             ; "send this key to the terminal"
  [C-home] #'eat-self-input)
```

**Debug trick:** to find out what a key does, use `SPC h d k` and then press
the key. It shows the command. That's how this bug was found:
`C-<end>` → `end-of-buffer`.

From Lisp: `(key-binding (kbd "C-<end>"))` returns the command for a key
in the current buffer.

### Esc and /btw

Esc in Claude was `evil-force-normal-state`, so Claude never got it and
`/btw` couldn't close. Now:

```elisp
(defun my/eat-send-esc ()          ; define a function, no arguments
  "Send ESC to Claude ..."         ; docstring, shown by SPC h d f
  (interactive)                    ; makes it a command a key can run
  (eat-term-send-string eat-terminal "\e"))  ; "\e" = the Esc character
```

`#'name` means "the function called name", not a variable.

### Git: tracked vs ignored files

```sh
git ls-files | grep swp        # is git tracking any swp file?
git check-ignore -v .cd.swp    # which .gitignore rule ignores it?
git rm --cached FILE           # stop tracking, keep the file on disk
git rm FILE                    # stop tracking AND delete it
rm FILE                        # delete a file git doesn't track (no trash!)
```

- `|` pipe: the output of the left command becomes the input of the right one.
- `ls FILE` before `rm FILE` shows exactly what will be hit.

Emacs way: `(delete-file "FILE")` with `M-:`, or dired: `SPC f j`, `d` to
mark, `x` to delete.

### Vim swap files

`set noswapfile` in `~/.vimrc` stops vim from making `.swp` files.
`vim -r FILE.swp` recovers unsaved text from one. That's how README.md came back.

### ~/.spacemacs is a link

`~/.spacemacs` is a symlink to the repo's `home/.spacemacs`, so there is only
one copy: edit either name, it's the same file. `setup/setup.py` links every
file in `home/` the same way. To see where a link points:

```sh
ls -l ~/.spacemacs          # ... ~/.spacemacs -> /home/.../home/.spacemacs
readlink -f ~/.spacemacs    # just the final target
```

### Hidden files with ls

Files starting with `.` are hidden. `-h` is *human-readable sizes* (4.0K), not hidden.

```sh
ls -a      # all, including . (this folder) and .. (parent)
ls -A      # almost all: hidden files, without . and ..
ls -lah    # long list + all + human sizes (flags can be combined)
```

Only the hidden ones:

```sh
ls -d .*            # .* = every name starting with a dot (a glob)
ls -A | grep '^\.'  # list everything, keep lines starting with a dot
```

- The shell expands `.*` into the matching names *before* `ls` runs.
  Try `echo .*` to see what `ls` actually receives.
- `-d` lists a directory itself, not what's inside it. Without it,
  `ls .*` would also dump the contents of `.git/`, `.emacs.d/`...
- zsh leaves `.` and `..` out of `.*`; bash includes them.
- In `grep '^\.'`: `^` = start of line, `\.` = a literal dot (a bare `.`
  means "any character"). The quotes stop the shell from touching it.

Look up any flag: `man ls`, then `/` to search inside it, `q` to quit.
In Emacs dired, hidden files show by default.

### Space and closing Claude

In Claude's window (insert state) every key goes to Claude, so Space just
types a space. That's expected. Ways out:

| want to                        | do                                          |
|--------------------------------|---------------------------------------------|
| use the SPC menu from Claude   | `M-m` (Alt+m) = SPC, or `C-c C-j` then SPC  |
| hide Claude's window           | `SPC a c t` (or `M-m a c t`)                |
| close just this window         | `SPC w d`                                   |
| end the Claude session         | type `/exit` and Enter                      |

## Exercises

1. Print every `.swp` file under your home folder. (Hint: `man find`, `-name`.)
2. One line that prints `same` or `different` for the two `.spacemacs`
   files. (Hint: `cmp -s A B && echo same || echo different`; work out
   why it works. What does `-s` do? What do `&&` and `||` do?)
3. Lisp: with `M-:`, evaluate `(key-binding (kbd "C-<end>"))` in Claude's
   window, then in this file. Why are the answers different?
