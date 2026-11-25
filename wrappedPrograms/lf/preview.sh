#!/usr/bin/env bash
# lf previewer script - extracted from lf.nix

file="$1"
width="${2:-80}"

case "$file" in
  *.tar|*.tar.gz|*.tgz|*.tar.xz)
    tar -tf "$file"
    ;;
  *.zip)
    unzip -l "$file"
    ;;
  *)
    bat --color=always \
        --paging=never \
        --style=numbers,changes \
        --theme=gruvbox-dark \
        --terminal-width "$width" \
        "$file" || true
    ;;
esac