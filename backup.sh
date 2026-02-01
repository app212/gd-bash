#!/usr/bin/env bash

SOURCE_DIR="$1"
BACKUP_DIR="$2"
RETENTION_DAYS=7

if [[ -z "$SOURCE_DIR" ]] || [[ -z "$BACKUP_DIR" ]]; then
  echo "Error: Dirs must be specified"
  exit 1
fi

if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "Error: Source dir doesn't exist or is not a directory"
  exit 1
fi

TIMESTAMP="$(date +"%Y%m%d_%H%M")"
ARCHIVE_NAME="backup_$(basename $SOURCE_DIR)_$TIMESTAMP.tar.gz"
echo $SOURCE_DIR
echo $BACKUP_DIR
echo $ARCHIVE_NAME

mkdir -p "$BACKUP_DIR"

# tar -czf "$BACKUP_DIR/$ARCHIVE_NAME" -C "$(dirname $SOURCE_DIR)" "$(basename $SOURCE_DIR)"

OLD_BACKUPS=$(find "$BACKUP_DIR" -type f -name "backup_*.tar.gz" -mtime +"$RETENTION_DAYS")
echo $OLD_BACKUPS
rm $OLD_BACKUPS
