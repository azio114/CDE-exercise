#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE_FOLDER="$SCRIPT_DIR/all_in_one"
TARGET_FOLDER="$SCRIPT_DIR/json_and_CSV"

echo "[INFO] Cron ran at $(date)" >> "$SCRIPT_DIR/move.log"

shopt -s nullglob
files_to_move=("$SOURCE_FOLDER"/*.csv "$SOURCE_FOLDER"/*.json)

if [ ${#files_to_move[@]} -eq 0 ]; then
    echo "[INFO] No files found in '$SOURCE_FOLDER'." >> "$SCRIPT_DIR/move.log"
else
    mv "$SOURCE_FOLDER"/*.csv "$SOURCE_FOLDER"/*.json "$TARGET_FOLDER"/ 2>/dev/null
    echo "[SUCCESS] Files moved to '$TARGET_FOLDER'." >> "$SCRIPT_DIR/move.log"
fi

shopt -u nullglob
