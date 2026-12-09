# todo/: quirkyFeatures backlog

Each file is a GitHub issue draft: the first line is the title, the rest is the body.
They live here because `gh` isn't logged in on this machine yet. To file them all:

```sh
gh auth login -h github.com
cd ~/git/personalemacs
for f in todo/[0-9]*.md; do
  gh issue create --repo whvod/personalemacs \
    --title "$(sed -n '1s/^# //p' "$f")" \
    --body "$(tail -n +3 "$f")"
done
```

| # | feature | status |
|---|---|---|
| — | Tamagotchi (`quirky/cursed-gotchi.el`) | **done** on `quirkyFeatures` |
| — | `git commit --ai` detailed messages (`quirky/git-ai-commit`) | **done** on `quirkyFeatures` |
| 01 | [Rubber-duck AI](01-rubber-duck.md) | todo |
| 02 | [Custom `zone` screensavers](02-zone-screensavers.md) | todo |
| 03 | [Haiku commit messages](03-haiku-commits.md) | todo |
| 04 | [Integrate claude and copilot into emacs] | todo
