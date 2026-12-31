[![nix-check](https://github.com/5h0utat0t2uka/dotfiles/actions/workflows/nix-check.yml/badge.svg)](https://github.com/5h0utat0t2uka/dotfiles/actions/workflows/nix-check.yml) [![Dependabot Updates](https://github.com/5h0utat0t2uka/dotfiles/actions/workflows/dependabot/dependabot-updates/badge.svg)](https://github.com/5h0utat0t2uka/dotfiles/actions/workflows/dependabot/dependabot-updates)

# dotfiles
[GitHub Actions](https://github.com/5h0utat0t2uka/dotfiles/blob/main/.github/workflows/nix-update-check.yml) で全ての`input`を更新後、エラーがなければ `flake.lock` を更新してPRを作成するので、マージ後にローカルに取り込んで `switch` する  
``` sh
cd ~/.local/share/chezmoi/nix
git pull --ff-only
```
``` sh
just check && check-build
just switch
```
