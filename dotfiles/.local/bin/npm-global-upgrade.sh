#!/bin/bash
# Daily npm global-package updates, driven by launchd at 09:05 local.
# launchd hands us a minimal environment, so set up node/npm PATH explicitly.
eval "$(/opt/homebrew/bin/brew shellenv)"

echo "===== npm global update run: $(date) ====="
npm update -g
echo "----- current versions -----"
npm ls -g --depth=0
echo "===== done: $(date) ====="
