#!/bin/bash
# Daily Homebrew maintenance, driven by launchd at 09:00 local.
# launchd hands us a minimal environment, so set up brew's PATH explicitly.
eval "$(/opt/homebrew/bin/brew shellenv)"

echo "===== brew daily run: $(date) ====="
brew update
brew upgrade
brew cleanup
echo "===== done: $(date) ====="
