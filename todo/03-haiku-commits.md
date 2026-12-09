# Haiku commit messages: Magit offers a 5-7-5 version of your message

A Magit hook that offers a haiku version of your commit message.

## Behaviour

- In the `COMMIT_EDITMSG` buffer, `C-c C-h` (and optionally a prompt right before
  `C-c C-c`) generates a haiku from the message you wrote plus the staged diff stat.
- Shows the haiku and asks: **replace**, **append** (as a body paragraph, keeping your
  subject line), or **skip**. Never commits a haiku you didn't accept.

## Implementation notes

- Hook points: `git-commit-setup-hook` to add the key; `git-commit-finish-query-functions`
  for the "offer before committing" variant (return t to continue).
- Generation via `gptel` (shared setup with the rubber duck, `01-rubber-duck.md`). Input: the message,
  plus `git diff --cached --stat` only, never the full diff.
- LLMs miscount syllables: validate 5-7-5 locally with a simple English syllable heuristic
  (vowel groups, silent-e, -le, -ed rules), retry up to 3 times, then show the best try
  marked "≈".
- Offline fallback: a template haiku from the diff stat
  ("three files touched today / …").

## Must-haves

- [ ] Opt-in per repo (`.dir-locals.el` flag), off by default; work repos keep normal messages.
- [ ] Subject line stays ≤ 50 chars and conventional; the haiku goes in the body.
- [ ] Never sends code or diffs, only the message and file names/stat.
