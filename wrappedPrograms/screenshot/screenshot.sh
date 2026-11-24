#!/usr/bin/env bash
set -euo pipefail

screenshot_dir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
satty_output="$screenshot_dir/%Y%m%d_%H%M%S.png"

notify() {
  notify-send --app-name="Screenshot" "$@"
}

ensure_dir() {
  mkdir -p "$screenshot_dir"
}

# Satty annotations. The behaviour is selected with explicit flags:
# - Enter (actions-on-enter) copies the image to the clipboard and, because of
#   --save-after-copy, saves it to the timestamped file in ~/Pictures/Screenshots.
# - Ctrl+S (SaveToFile) saves the image to the same file without copying.
# - Escape (actions-on-escape) exits without saving.
# --early-exit closes Satty right after the action runs, so the compositor does
# not keep an orphan window around.
run_satty() {
  satty \
    --filename "$1" \
    --output-filename "$satty_output" \
    --copy-command wl-copy \
    --save-after-copy \
    --actions-on-enter save-to-clipboard \
    --actions-on-escape exit \
    --early-exit \
    --fullscreen current-screen
}

edit_stdin() {
  ensure_dir

  local tmp
  tmp="$(mktemp --suffix=.png -p "${XDG_RUNTIME_DIR:-/tmp}")"
  trap 'rm -f -- "$tmp"' RETURN
  cat >"$tmp"

  run_satty "$tmp"
}

edit_file() {
  ensure_dir

  run_satty "$1"
}

select_region() {
  slurp -b '#24242488' -c '#98971aee' -w 2
}

region_edit() {
  local geometry
  geometry="$(select_region)" || exit 0
  grim -t png -g "$geometry" - | edit_stdin
}

screen_edit() {
  grim -t png - | edit_stdin
}

region_copy() {
  local geometry
  geometry="$(select_region)" || exit 0
  grim -t png -g "$geometry" - | wl-copy --type image/png
  notify "Region copied to the clipboard"
}

screen_copy() {
  grim -t png - | wl-copy --type image/png
  notify "Screen copied to the clipboard"
}

last_screenshot() {
  ensure_dir

  local file
  file="$(find "$screenshot_dir" -maxdepth 1 -type f -name '*.png' -printf '%T@ %p\n' |
    sort -rn | head -n 1 | cut -d' ' -f2-)"

  if [ -z "$file" ]; then
    notify "There are no screenshots yet"
    return 1
  fi

  printf '%s\n' "$file"
}

last_edit() {
  local file
  file="$(last_screenshot)"
  edit_file "$file"
}

last_view() {
  local file
  file="$(last_screenshot)"
  imv "$file"
}

last_copy() {
  local file
  file="$(last_screenshot)"
  wl-copy --type image/png <"$file"
  notify "Copied $(basename "$file") to the clipboard"
}

last_delete() {
  local file answer
  file="$(last_screenshot)"
  answer="$(printf 'No\nYes\n' | fuzzel --dmenu --lines 2 \
    --prompt "Delete $(basename "$file")? ")" || exit 0

  if [ "$answer" = "Yes" ]; then
    rm -f -- "$file"
    notify "Deleted $(basename "$file")"
  fi
}

open_folder() {
  ensure_dir
  xdg-open "$screenshot_dir" >/dev/null 2>&1 &
}

menu() {
  local choice
  choice="$(
    printf '%s\n' \
      'Region -> annotate' \
      'Full screen -> annotate' \
      'Region -> copy' \
      'Full screen -> copy' \
      'Last screenshot -> annotate' \
      'Last screenshot -> view' \
      'Last screenshot -> copy' \
      'Last screenshot -> delete' \
      'Open screenshots folder' |
      fuzzel --dmenu --lines 9 --width 40 --prompt 'Screenshot: '
  )" || exit 0

  case "$choice" in
    'Region -> annotate') region_edit ;;
    'Full screen -> annotate') screen_edit ;;
    'Region -> copy') region_copy ;;
    'Full screen -> copy') screen_copy ;;
    'Last screenshot -> annotate') last_edit ;;
    'Last screenshot -> view') last_view ;;
    'Last screenshot -> copy') last_copy ;;
    'Last screenshot -> delete') last_delete ;;
    'Open screenshots folder') open_folder ;;
  esac
}

case "${1:-menu}" in
  region) region_edit ;;
  screen) screen_edit ;;
  copy-region) region_copy ;;
  copy-screen) screen_copy ;;
  menu) menu ;;
  last | last-edit) last_edit ;;
  view) last_view ;;
  copy-last) last_copy ;;
  delete-last) last_delete ;;
  open-folder) open_folder ;;
  *)
    printf 'usage: screenshot {region|screen|copy-region|copy-screen|menu|last|view|copy-last|delete-last|open-folder}\n' >&2
    exit 2
    ;;
esac
