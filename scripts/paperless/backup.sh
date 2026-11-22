#!/usr/bin/env bash
# ------------------------------------------------------------------
# Backup script for paperless‑ngx
# Creates a timestamped zip of the current export and moves it to a
# persistent backup directory.
# ------------------------------------------------------------------

set -euo pipefail   # bail on error, undefined vars, or command failure

# --- Configuration --------------------------------------------------
BACKUP_DIR="${BACKUP_DIR:-/home/paperless/Paperless/backup}"
EXPORT_DIR="${EXPORT_DIR:-/home/paperless/paperless-ngx/export}"

# --- Helpers --------------------------------------------------------
# Get image name of the running webserver container
get_image() {
  docker ps -a -f "name=paperless-webserver-1" --format "{{.Image}}"
}

# --------------------------------------------------------------------
# 1. Gather environment info
timestamp="$(date '+%Y-%m-%d-%H%M%S')"
image="$(get_image)"

if [[ -z "$image" ]]; then
  echo "ERROR: Could not determine image for paperless-webserver-1"
  exit 1
fi

# Use the tag part (after the colon) and replace dots with dashes
tag="${image#*:}"
tag="${tag//./-}"

filename="export-${timestamp}"
export_file="${EXPORT_DIR}/${filename}.zip"

# --------------------------------------------------------------------
# 2. Export data from the container
echo "[paperless][${timestamp}] Create backup for ${tag}"
echo "[paperless] Exporting to ${export_file}"

docker compose exec -T webserver document_exporter "../export" -zn "$filename" -z

# --------------------------------------------------------------------
# 3. Verify export succeeded
if [[ ! -f "$export_file" ]]; then
  echo "ERROR: Export failed – file not found: $export_file"
  exit 1
fi

# --------------------------------------------------------------------
# 4. Move zip to backup location
echo "Moving $export_file to $BACKUP_DIR"
mv "$export_file" "$BACKUP_DIR"

echo "✅ Backup complete: $(basename "$BACKUP_DIR")/${filename}.zip"
