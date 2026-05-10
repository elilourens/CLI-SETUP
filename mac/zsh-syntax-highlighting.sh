#!/bin/bash
# zsh-syntax-highlighting setup for macOS

# Install via Homebrew
brew install zsh-syntax-highlighting

# Add to .zshrc (append if not already present)
ZSH_LINE='source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh'

if ! grep -q "zsh-syntax-highlighting.zsh" ~/.zshrc 2>/dev/null; then
    echo "$ZSH_LINE" >> ~/.zshrc
    echo "Added zsh-syntax-highlighting to ~/.zshrc"
else
    echo "zsh-syntax-highlighting already configured in ~/.zshrc"
fi

# Reload shell config
source ~/.zshrc

echo "zsh-syntax-highlighting installed and configured!"
