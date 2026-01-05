# Dotfiles Sync (Zsh / Oh My Zsh / Powerlevel10k / SSH / Git)

中文文档见：README.zh-CN.md

This repository provides a multi-machine dotfiles sync setup for developers. It manages Zsh, Oh My Zsh, Powerlevel10k (p10k), SSH, and Git configuration, and deploys them into `$HOME` via symlinks.

## Structure

```
.
├── install.sh
├── zsh/
│   ├── .zshrc
│   ├── .p10k.zsh
│   ├── aliases.zsh
│   └── exports.zsh
├── git/
│   ├── .gitconfig
│   └── .gitignore_global
└── ssh/
    ├── config
    └── config.d/
        └── 00-base.conf
```

## Installation

### New Machine

1. Clone the repo

```bash
git clone <your-repo-url> ~/dotfiles
cd ~/dotfiles
```

2. Run the installer

```bash
chmod +x install.sh
./install.sh
```

3. Apply changes

```bash
source ~/.zshrc
```

### What the script does

- Installs (if missing)
  - Oh My Zsh
  - Powerlevel10k theme
  - zsh-autosuggestions plugin
  - zsh-syntax-highlighting plugin
- Backs up existing configs
  - Backup dir: `~/dotfiles_backups/<timestamp>`
- Creates symlinks
  - `zsh/.zshrc` → `~/.zshrc`
  - `zsh/.p10k.zsh` → `~/.p10k.zsh`
  - `zsh/*.zsh` → `~/.zsh_extras/*.zsh`
  - `git/.gitconfig` → `~/.gitconfig`
  - `git/.gitignore_global` → `~/.gitignore_global`
  - `ssh/config` → `~/.ssh/config`
  - `ssh/config.d/00-base.conf` → `~/.ssh/config.d/00-base.conf`

## Layering Strategy (Recommended)

### Zsh: shared + local overrides

- Shared (in repo)
  - `zsh/.zshrc`, `zsh/*.zsh`, `zsh/.p10k.zsh`
- Local (not in repo)
  - `~/.zshrc.local`

`zsh/.zshrc` will source `~/.zshrc.local` at the end if it exists. Use it for per-machine settings such as PATH, proxies, or workspace paths.

### Git: shared + local identity

- Shared (in repo)
  - `git/.gitconfig`, `git/.gitignore_global`
- Local (not in repo)
  - `~/.gitconfig.local`

The repo `git/.gitconfig` includes local config via:

```ini
[include]
  path = ~/.gitconfig.local
```

The installer will create an empty `~/.gitconfig.local` template if it doesn't exist.

### SSH: shared base + local hosts

- Shared base (in repo)
  - `ssh/config`
  - `ssh/config.d/00-base.conf`
- Local private (not in repo)
  - `~/.ssh/config.d/*.conf` (e.g. `10-work.conf`, `20-personal.conf`)

`ssh/config` includes `~/.ssh/config.d/*.conf`:

```sshconfig
Include ~/.ssh/config.d/*.conf
```

Keep host-specific entries in `~/.ssh/config.d/` locally to avoid syncing sensitive details.

## Powerlevel10k (p10k)

### Fonts

To see icons correctly, install a Nerd Font (recommended: MesloLGS NF):

https://github.com/romkatv/powerlevel10k#meslo-nerd-font-patched-for-powerlevel10k

### Customize prompt

Run the wizard:

```bash
p10k configure
```

If you want to sync the wizard-generated `~/.p10k.zsh`, copy it back into `zsh/.p10k.zsh` and commit.

## Sync Across Machines

### Shared

- Change files in this repo (e.g. `zsh/aliases.zsh`, `git/.gitconfig`) and push

### Update other machines

```bash
cd ~/dotfiles
git pull
./install.sh
source ~/.zshrc
```
