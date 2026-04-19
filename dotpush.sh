#!/bin/bash

IGNORE_FILE="$HOME/.config/dotfiles/.syncignore"
REPO_URL="git@github.com:JarrydHarker/DotFiles.git"

if [ -z "$1" ]; then
    echo "Usage: dotpush <config_name_or_path>"
    exit 1
fi

if [ -d "$1" ]; then
    SOURCE_DIR=$(realpath "$1")
elif [ -d "$HOME/.config/$1" ]; then
    SOURCE_DIR=$(realpath "$HOME/.config/$1")
else
    echo "Error: Could not find directory '$1' or '$HOME/.config/$1'"
    exit 1
fi

DIR_NAME=$(basename "$SOURCE_DIR")
REPO_DIR="$HOME/tmp/DotFiles"


rm -rf "$REPO_DIR"

echo "Opening the vault..."
git clone --depth 1 "$REPO_URL" "$REPO_DIR"

cp "$IGNORE_FILE" "$REPO_DIR/.syncignore"

echo "Adding $DIR_NAME to the vault..."
mkdir -p "$REPO_DIR/$DIR_NAME"

rsync -av --delete \
    --exclude-from="$IGNORE_FILE" \
    "$SOURCE_DIR/" "$REPO_DIR/$DIR_NAME/"

cp "$IGNORE_FILE" "$REPO_DIR/.syncignore"

cd "$REPO_DIR" || exit

if [[ -n $(git status -s) ]]; then
    git add .
    git commit -m "Vault Update: $DIR_NAME (rules synced)"
    git push
    echo "Vault successfully updated."
else
    echo "No changes detected."
fi

cd ~
echo "Cleaning up..."
rm -rf "$REPO_DIR"

echo "Vault synced and local temp files deleted."
