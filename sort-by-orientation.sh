#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

# Configuration
TARGET_DIR="/data/data/com.termux/files/home/storage/shared/.videos/lq"
HORIZONTAL_DIR="$TARGET_DIR/horizontal"
VERTICAL_DIR="$TARGET_DIR/vertical"
SQUARE_DIR="$TARGET_DIR/square"

# Create target subdirectories
mkdir -p "$HORIZONTAL_DIR" "$VERTICAL_DIR" "$SQUARE_DIR"

# Process video files in TARGET_DIR (non-recursive)
shopt -s nullglob
for file in "$TARGET_DIR"/*; do
  # skip directories (including the created horizontal/vertical folders)
  [ -f "$file" ] || continue

  # probe width and height using ffprobe; skip if ffprobe fails or no video stream
  if ! dims=$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0:s=x "$file" 2>/dev/null); then
    echo "Skipping (no video or unreadable): $file"
    continue
  fi

  # parse width and height
  IFS='x' read -r width height <<< "$dims"
  if [[ -z "$width" || -z "$height" ]]; then
    echo "Skipping (couldn't parse dims): $file"
    continue
  fi

  # compare and move
  if (( width > height )); then
    mv -n -- "$file" "$HORIZONTAL_DIR/"
    echo "Moved to horizontal: $(basename "$file")"
  elif (( width < height )); then
    mv -n -- "$file" "$VERTICAL_DIR/"
    echo "Moved to vertical: $(basename "$file")"
  else
    # square — keep in place (or change behavior if desired)
		mv -n -- "$file" "$SQUARE_DIR/"
    echo "Moved to square: $(basename "$file")"
  fi
done
shopt -u nullglob

