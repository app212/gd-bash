#!/usr/bin/env bash

# Load config passed as arg or default
STATUS="FAILURE"
LOG_FILE="backup.log"
LOCK_FILE="/tmp/backup.lock"
CONFIG=$1
CONFIG=${CONFIG:="/etc/backup.conf"}

if [[ ! -f "$CONFIG" ]]; then
  echo "ERROR: There is no default config at /etc/backup.conf or passed in config doesn't exist"
  exit 1
fi
source "$CONFIG"

# Func defs
log() {
  echo "$(date +'%Y-%m-%d %H:%M:%S') [$1] $2" >> "$LOG_PATH/$LOG_FILE"
}

send_mail() {
  local body=""
  local subject="Backup $STATUS"
  if [[ "$STATUS" == "SUCCESS" ]]; then
    body="Backup finished successfully."
  else
    body="Backup failed. Check logs"
  fi
  echo "$body" | mail -s "$subject" "$MAIL_TO"
  log "INFO" "Mail sent to $MAIL_TO"
}

cleanup() {
  rm -f $LOCK_FILE
  send_mail
  log "INFO" "============Backup finished============"
}


trap cleanup EXIT INT TERM

if [[ ! -f "$LOG_PATH/$LOG_FILE" ]]; then
  echo "Creating log file: $LOG_PATH/$LOG_FILE"
fi

log "INFO" "============Starting backup============"

# Locking
if [[ -f "$LOCK_FILE" ]];then
  log "ERROR" "Lock file already exists"
  echo "ERROR: Lock file already exists"
  exit 1
fi
log "INFO" "Creating lock file $LOCK_FILE, PID: $$"
echo $$ > $LOCK_FILE

log "INFO" "Starting config check"
if [[ -z "$SOURCE_DIR" ]] || [[ -z "$BACKUP_DIR" ]]; then
  log "ERROR" "Dirs must be specified SOURCE_DIR=path BACKUP_DIR=path"
  echo "ERROR: Dirs must be specified SOURCE_DIR=path BACKUP_DIR=path"
  exit 1
fi

if [[ -z "$RETENTION_DAYS" ]]; then
  log "ERROR" "Number of retention days must be specified RETENTION_DAYS=7"
  echo "ERROR: Number of retention days must be specified RETENTION_DAYS=7"
  exit 1
fi

if [[ -z "$LOG_PATH" ]]; then
  log "ERROR" "Path to log file must be specified LOG_PATH=path"
  echo "ERROR: Path to log file must be specified LOG_PATH=path"
  exit 1
fi

if [[ ! -d "$SOURCE_DIR" ]]; then
  log "ERROR" "Source dir - $SOURCE_DIR - doesn't exist or is not a directory"
  echo "ERROR: Source dir - $SOURCE_DIR - doesn't exist or is not a directory"
  exit 1
fi

if [[ -z "$MAIL_TO" ]]; then
  log "ERROR" "Email address must be specified"
  echo "ERROR: Email address must be specified"
  exit 1
fi
log "INFO" "Config check finished"

# Create archive
log "INFO" "Creating archive"
TIMESTAMP="$(date +"%Y%m%d_%H%M%S")"
ARCHIVE_NAME="backup_$(basename $SOURCE_DIR)_$TIMESTAMP.tar.gz"

mkdir -p "$BACKUP_DIR"
tar -czf "$BACKUP_DIR/$ARCHIVE_NAME" -C "$(dirname $SOURCE_DIR)" "$(basename $SOURCE_DIR)"
log "INFO" "Backup created at $BACKUP_DIR/$ARCHIVE_NAME"

# Delete old backups
log "INFO" "Looking for backups older than $RETENTION_DAYS days"
OLD_BACKUPS=$(find "$BACKUP_DIR" -type f -name "backup_*.tar.gz" -mtime +"$RETENTION_DAYS" | tr "\n" " ")
NUM_OLDS=$(echo $OLD_BACKUPS | wc -w)
if [[ -z "$OLD_BACKUPS" ]]; then
  log "INFO" "No backups to delete"
else
  rm $OLD_BACKUPS
  log "INFO" "$NUM_OLDS old backups deleted $OLD_BACKUPS"
fi

STATUS="SUCCESS"

exit 0

