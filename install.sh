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
  echo "� Installing zsh-autosuggestions..."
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

if [ -f "$REPO_DIR/git/.gitconfig" ]; then
  echo "🔗 Linking .gitconfig..."
  backup_and_link_file "$REPO_DIR/git/.gitconfig" "$HOME/.gitconfig"

  if [ ! -f "$HOME/.gitconfig.local" ]; then
    cat > "$HOME/.gitconfig.local" <<'EOF'
[user]
	name =
	email =
EOF
  fi
fi

if [ -f "$REPO_DIR/git/.gitignore_global" ]; then
  echo "🔗 Linking .gitignore_global..."
  backup_and_link_file "$REPO_DIR/git/.gitignore_global" "$HOME/.gitignore_global"
fi

if [ -f "$REPO_DIR/ssh/config" ]; then
  mkdir -p "$HOME/.ssh"
  chmod 700 "$HOME/.ssh"

  echo "🔗 Linking ~/.ssh/config..."
  backup_and_link_file "$REPO_DIR/ssh/config" "$HOME/.ssh/config"

  mkdir -p "$HOME/.ssh/config.d"
  chmod 700 "$HOME/.ssh/config.d"

  if [ -f "$REPO_DIR/ssh/config.d/00-base.conf" ]; then
    if [ -f "$HOME/.ssh/config.d/00-base.conf" ] || [ -L "$HOME/.ssh/config.d/00-base.conf" ]; then
      mv "$HOME/.ssh/config.d/00-base.conf" "$BACKUP_DIR/00-base.conf"
    fi
    ln -s "$REPO_DIR/ssh/config.d/00-base.conf" "$HOME/.ssh/config.d/00-base.conf"
  fi
fi

# 5. Done
echo ""
echo "🎉 Zsh configuration installed successfully!"
echo "ℹ️  Existing configurations were backed up to $BACKUP_DIR"
echo "🔄 Please restart your terminal or run 'source ~/.zshrc' to take effect."
