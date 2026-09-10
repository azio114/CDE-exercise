#!/bin/bash

# ==============================================================================
# DESCRIPTION: Automates organization of loose CSV and JSON assets
# ==============================================================================

# This is modelled in a way to allow portatbility
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE_FOLDER="$SCRIPT_DIR/all_in_one"
TARGET_FOLDER="$SCRIPT_DIR/json_and_CSV"



I commented this out on my first edit after commiting to remote
# SOURCE_FOLDER="all_in_one"
# TARGET_FOLDER="json_and_CSV"

echo "[INFO] Commencing file organization sequence..."

# 1. Target Directory Validation
if [ ! -d "$TARGET_FOLDER" ]; then
    mkdir -p "$TARGET_FOLDER"
    echo "[INFO] Created folder structure: '$TARGET_FOLDER/'"
fi

# 2. Check if there are any CSV or JSON files to move
shopt -s nullglob
files_to_move=("$SOURCE_FOLDER"/*.csv "$SOURCE_FOLDER"/*.json)

if [ ${#files_to_move[@]} -eq 0 ]; then
    echo "[INFO] No loose CSV or JSON files found in '$SOURCE_FOLDER/'. Framework idle."
else
    # 3. Dynamic pattern move operation
    mv "$SOURCE_FOLDER"/*.csv "$SOURCE_FOLDER"/*.json "$TARGET_FOLDER/" 2>/dev/null
    echo "[SUCCESS] Content consolidation complete. Files migrated to '$TARGET_FOLDER/'."
fi

shopt -u nullglob
