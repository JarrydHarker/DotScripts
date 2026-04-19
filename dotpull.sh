#!/bin/bash

REPO_URL="git@github.com:JarrydHarker/DotFiles.git"
REPO_DIR="$HOME/tmp/DotFiles"

if [ -z "$1" ]; then
    echo "Usage: dotpull <config_name>"
    exit 1
fi

DIR_NAME="$1"
DEST_DIR="$HOME/.config/$DIR_NAME"

rm -rf "$REPO_DIR"
echo "Searching vault for $DIR_NAME..."
git clone --depth 1 "$REPO_URL" "$REPO_DIR"

if [ ! -d "$REPO_DIR/$DIR_NAME" ]; then
    echo "Error: '$DIR_NAME' does not exist in the vault."
    rm -rf "$REPO_DIR"
    exit 1
fi

if [ -d "$DEST_DIR" ]; then
    echo "Existing config found at $DEST_DIR. Updating..."
else
    echo "No local config found. Creating $DEST_DIR..."
    mkdir -p "$DEST_DIR"
fi

rsync -av --delete --progress "$REPO_DIR/$DIR_NAME/" "$DEST_DIR/"

rm -rf "$REPO_DIR"
echo "$DIR_NAME is synced and ready."
