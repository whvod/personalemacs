### personal spacemacs

2026 baseline: GNU Emacs 29.3, Spacemacs `develop`, vim editing style.
`.spacemacs` here is the live config (layers: python, javascript, latex + pdf-tools, lsp, markdown, git, helm, treemacs).

(The vendored `.emacs.d/` is the old 2018-era Spacemacs snapshot from the emacs 26.1 / ubuntu 16.04 days; the live `~/.emacs.d` is a fresh clone of upstream Spacemacs.)

## Features


The pet is a purple pixel-art cursed spirit named Nomi, drawn in the same chunky blocky style as the Claude Code mascot:
- Saving feeds it. A save made within 30 seconds of the last meal is only a snack with no XP, so spamming :w doesn't level it.
- It gets hungry. Hunger drops while Emacs runs. While Emacs is closed it sleeps and gets hungry at half the rate. It can starve, but it can't die.
- Arrow keys upset it. Each one costs mood, makes it sulk with narrowed grey eyes, and triggers a complaint like "hjkl. We talked about this." Using hjkl makes it a little happier. A sad pet earns XP more slowly, so arrow keys delay its evolution.
- Evolutions: egg with one cursed eye → Grub (level 3) → Inventory Wyrm with a sword in its mouth, after Toji's worm (level 6) → Gojo (level 10). The Gojo form now and then lifts the blindfold to show blue eyes, and each evolution plays a "Domain Expansion" starfield. The art is my own pixel take, not traced from the show. quirky/assets/evolution.png shows all four forms.
- Keys: SPC o g opens the pet window and SPC o G shows its stats in one line. In the window: p pet, hjkl play, v preview every form (to see Gojo now), d replay the Domain Expansion, r rename. The mode line also shows its face, level and hunger.
