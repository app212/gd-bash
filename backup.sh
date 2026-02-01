#!/usr/bin/env bash

# Load config passed as arg or default
CONFIG=$1
CONFIG=${CONFIG:="/etc/backup.conf"}
if [[ ! -f "$CONFIG" ]]; then
  echo "Error: There is no default config at /etc/backup.conf or passed in config doesn't exist"
  exit 1
fi

source "$CONFIG"

if [[ -z "$SOURCE_DIR" ]] || [[ -z "$BACKUP_DIR" ]]; then
  echo "Error: Dirs must be specified"
  exit 1
fi

if [[ -z "$RETENTION_DAYS" ]]; then
  echo "Error: Number of retention days must be specified"
  exit 1
fi

if [[ -z "$LOG_PATH" ]]; then
  echo "Error: Path to log file must be specified"
  exit 1
fi

if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "Error: Source dir doesn't exist or is not a directory"
  exit 1
fi

# Create archive
TIMESTAMP="$(date +"%Y%m%d_%H%M")"
ARCHIVE_NAME="backup_$(basename $SOURCE_DIR)_$TIMESTAMP.tar.gz"

mkdir -p "$BACKUP_DIR"
tar -czf "$BACKUP_DIR/$ARCHIVE_NAME" -C "$(dirname $SOURCE_DIR)" "$(basename $SOURCE_DIR)"


# Delete old backups
OLD_BACKUPS=$(find "$BACKUP_DIR" -type f -name "backup_*.tar.gz" -mtime +"$RETENTION_DAYS")
if [[ -z "$OLD_BACKUPS" ]]; then
  echo "No backups to delete"
else
  rm $OLD_BACKUPS
fi

