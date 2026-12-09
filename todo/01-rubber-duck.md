# Rubber-duck AI: a duck that questions you when you haven't saved in 20 minutes

If you haven't saved in 20 minutes, a small window pops up with a duck that asks
you questions about the function you're stuck in. It asks; it never answers.

## Behaviour

- Trigger: a file-visiting buffer has been **modified and unsaved for 20 min**
  while you were actively typing (not AFK: reset the clock after ~5 min idle).
- Pops a small side or child-frame window with an ASCII/pixel duck and **one
  Socratic question** about the function at point (`which-function`, or the
  `beginning-of-defun`…`end-of-defun` text).
- Keys in the duck window: `n` next question, `a` type an answer (the duck
  replies with another question), `q` dismiss (snooze 20 min).
- Saving the buffer dismisses the duck. (It could also feed the cursed-gotchi:
  the duck as one of its shikigami.)

## Implementation notes

- Add `gptel` to `dotspacemacs-additional-packages`; key via auth-source
  (`~/.authinfo.gpg`), never in `.spacemacs` (this repo is on GitHub).
- Backend: Claude via gptel's Anthropic backend; a small, fast model is enough
  for one-line questions.
- System prompt: "You are a rubber duck. Ask exactly one short question that
  helps the programmer find the bug themselves. Never propose code or the answer."
- `gptel-request` with a callback that renders into the duck buffer; one
  request in flight at a time.
- Timer: one `run-with-timer 60 60` checking `buffer-modified-p` and
  the last-save time (`after-save-hook`) for the current buffer.

## Must-haves

- [ ] **Off by default for work repos.** Sending function source to an API must be
      opt-in per project (allowlist of directories), not global. Work code shouldn't leave the machine.
- [ ] Never more than one duck at a time; snooze actually snoozes.
- [ ] Works with no network: shows an offline canned question instead of an error.
