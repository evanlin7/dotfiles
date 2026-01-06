#!/bin/bash

# =============================================================================
# Zsh Configuration Sync Script
# =============================================================================

set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TIMESTAMP=$(date +%s)
BACKUP_DIR="$HOME/dotfiles_backups/$TIMESTAMP"

backup_and_link_file() {
  local src="$1"
  local dest="$2"

  if [ -f "$dest" ] || [ -L "$dest" ]; then
    mv "$dest" "$BACKUP_DIR/$(basename "$dest")"
  fi

  ln -s "$src" "$dest"
}

ensure_git_identity() {
  local git_local_file="$HOME/.gitconfig.local"

  if ! command -v git >/dev/null 2>&1; then
    return 0
  fi

  if [ ! -f "$git_local_file" ]; then
    return 0
  fi

  local system_user
  system_user="${USER:-$(id -un)}"

  local current_name
  current_name="$(git config --file "$git_local_file" user.name || true)"
  if [ -z "$current_name" ]; then
    git config --file "$git_local_file" user.name "$system_user"
  fi

  local current_email
  current_email="$(git config --file "$git_local_file" user.email || true)"
  if [ -z "$current_email" ]; then
    git config --file "$git_local_file" user.email "${system_user}@users.noreply.github.com"
  fi
}

link_git_identities() {
  local identities_dir="$HOME/.gitconfig-identities"
  mkdir -p "$identities_dir"

  if [ -f "$REPO_DIR/git/.gitconfig-identities/.github.gitconfig" ]; then
    backup_and_link_file "$REPO_DIR/git/.gitconfig-identities/.github.gitconfig" "$identities_dir/.github.gitconfig"
  fi

  if [ -f "$REPO_DIR/git/.gitconfig-identities/.bytedance.gitconfig" ]; then
    backup_and_link_file "$REPO_DIR/git/.gitconfig-identities/.bytedance.gitconfig" "$identities_dir/.bytedance.gitconfig"
  fi
}

echo "📂   directory: $REPO_DIR"

# 1. Install Oh My Zsh if not present
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  echo "🚀 Oh My Zsh not found. Installing..."
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
  echo "✅ Oh My Zsh is already installed."
fi

# 1.1 Install Powerlevel10k
P10K_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
if [ ! -d "$P10K_DIR" ]; then
  echo "🚀 Installing Powerlevel10k theme..."
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
else
  echo "✅ Powerlevel10k is already installed."
fi

AUTOSUGGEST_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions"
if [ ! -d "$AUTOSUGGEST_DIR" ]; then
  echo "🚀 Installing zsh-autosuggestions..."
  git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$AUTOSUGGEST_DIR"
else
  echo "✅ zsh-autosuggestions is already installed."
fi

SYNTAX_HIGHLIGHT_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting"
if [ ! -d "$SYNTAX_HIGHLIGHT_DIR" ]; then
  echo "🚀 Installing zsh-syntax-highlighting..."
  git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting "$SYNTAX_HIGHLIGHT_DIR"
else
  echo "✅ zsh-syntax-highlighting is already installed."
fi

# 2. Prepare Backup Directory
mkdir -p "$BACKUP_DIR"
echo "💾 Backup directory created at: $BACKUP_DIR"

# 3. Backup and Link .zshrc
echo "🔗 Linking .zshrc..."
backup_and_link_file "$REPO_DIR/zsh/.zshrc" "$HOME/.zshrc"

# 3.1 Link .p10k.zsh if exists
if [ -f "$REPO_DIR/zsh/.p10k.zsh" ]; then
    echo "🔗 Linking .p10k.zsh..."
    backup_and_link_file "$REPO_DIR/zsh/.p10k.zsh" "$HOME/.p10k.zsh"
fi

# 4. Link Extras (aliases, exports)
# We create a folder ~/.zsh_extras and link our modular files there
EXTRAS_DIR="$HOME/.zsh_extras"

if [ -d "$EXTRAS_DIR" ]; then
    echo "   Backing up existing .zsh_extras..."
    mv "$EXTRAS_DIR" "$BACKUP_DIR/.zsh_extras"
fi

mkdir -p "$EXTRAS_DIR"
echo "🔗 Linking modular config files to $EXTRAS_DIR..."

for file in "$REPO_DIR/zsh"/*.zsh; do
    filename=$(basename "$file")
    ln -s "$file" "$EXTRAS_DIR/$filename"
    echo "   Linked $filename"
done

# 5. git config
# Link .gitconfig and .gitignore_global
if [ -f "$REPO_DIR/git/.gitconfig" ]; then
  echo "🔗 Linking .gitconfig..."
  backup_and_link_file "$REPO_DIR/git/.gitconfig" "$HOME/.gitconfig"
fi

if [ -f "$REPO_DIR/git/.gitignore_global" ]; then
  echo "🔗 Linking .gitignore_global..."
  backup_and_link_file "$REPO_DIR/git/.gitignore_global" "$HOME/.gitignore_global"
fi

# Ensure local git identity exists and is populated (so commits work everywhere)
if [ ! -f "$HOME/.gitconfig.local" ]; then
  cat > "$HOME/.gitconfig.local" <<'EOF'
[user]
	name =
	email =
EOF
fi

ensure_git_identity
link_git_identities

# 检查github的 SSH Key
if [[ ! -f ~/.ssh/id_ed25519_github ]]; then
  echo "[dotfiles] Please generate GitHub SSH key:"
  echo "ssh-keygen -t ed25519 -C 'evan.codespace@gmail.com' -f ~/.ssh/id_ed25519_github"
  echo "Add the public key to your GitHub account: https://github.com/settings/keys"
fi


if [ -f "$REPO_DIR/ssh/config" ]; then
  mkdir -p "$HOME/.ssh"
  chmod 700 "$HOME/.ssh"

  echo "🔗 Linking ~/.ssh/config..."
  backup_and_link_file "$REPO_DIR/ssh/config" "$HOME/.ssh/config"

  mkdir -p "$HOME/.ssh/config.d"
  chmod 700 "$HOME/.ssh/config.d"

  if [ -f "$REPO_DIR/ssh/config.d/00-base.conf" ]; then
    echo "🔗 Linking ~/.ssh/config.d/00-base.conf..."
    backup_and_link_file "$REPO_DIR/ssh/config.d/00-base.conf" "$HOME/.ssh/config.d/00-base.conf"
  fi

  if [ -f "$REPO_DIR/ssh/config.d/10-work.conf" ]; then
    echo "🔗 Linking ~/.ssh/config.d/10-work.conf..."
    backup_and_link_file "$REPO_DIR/ssh/config.d/10-work.conf" "$HOME/.ssh/config.d/10-work.conf"
  fi
fi

# 6. Done
echo ""
echo "🎉 Zsh configuration installed successfully!"
echo "ℹ️  Existing configurations were backed up to $BACKUP_DIR"
echo "🔄 Please restart your terminal or run 'source ~/.zshrc' to take effect."
