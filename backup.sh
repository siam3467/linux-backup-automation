
#!/usr/bin/env bash

# Linux Backup Automation
# Author: MD. Siam

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

SOURCE_DIR="$SCRIPT_DIR/source"
BACKUP_DIR="$SCRIPT_DIR/backups"
LOG_FILE="$SCRIPT_DIR/logs/backup.log"
REPORT_FILE="$SCRIPT_DIR/reports/backup-report.txt"

RETENTION_DAYS=7
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_NAME="backup_${TIMESTAMP}.tar.gz"
BACKUP_FILE="$BACKUP_DIR/$BACKUP_NAME"

mkdir -p "$BACKUP_DIR" "$(dirname "$LOG_FILE")" "$(dirname "$REPORT_FILE")"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

# Check source directory
if [[ ! -d "$SOURCE_DIR" ]]; then
    log "ERROR: Source directory not found."
    exit 1
fi

# Prevent empty backups
if [[ -z "$(find "$SOURCE_DIR" -mindepth 1 -print -quit)" ]]; then
    log "ERROR: Source directory is empty."
    exit 1
fi

log "Starting backup process."

# Create compressed backup
if ! tar -czf "$BACKUP_FILE" -C "$SOURCE_DIR" .; then
    rm -f "$BACKUP_FILE"
    log "ERROR: Backup creation failed."
    exit 1
fi

# Verify archive integrity
if ! tar -tzf "$BACKUP_FILE" > /dev/null; then
    rm -f "$BACKUP_FILE"
    log "ERROR: Backup archive verification failed."
    exit 1
fi

# Generate SHA256 checksum
if ! sha256sum "$BACKUP_FILE" > "$BACKUP_FILE.sha256"; then
    rm -f "$BACKUP_FILE"
    log "ERROR: Checksum generation failed."
    exit 1
fi

BACKUP_SIZE=$(du -h "$BACKUP_FILE" | awk '{print $1}')

# Generate report
{
    echo "======================================"
    echo "       LINUX BACKUP REPORT"
    echo "======================================"
    echo "Date: $(date)"
    echo "Backup: $BACKUP_NAME"
    echo "Size: $BACKUP_SIZE"
    echo "Source: $SOURCE_DIR"
    echo "Status: SUCCESS"
    echo "Checksum: SHA256 generated"
    echo "======================================"
    echo ""
} >> "$REPORT_FILE"

log "Backup created successfully: $BACKUP_NAME"
log "Backup size: $BACKUP_SIZE"

# Retention policy: remove backups older than 7 days
find "$BACKUP_DIR" -type f -name 'backup_*.tar.gz' \
    -mtime +"$RETENTION_DAYS" -print |
while IFS= read -r old_backup; do
    rm -f -- "$old_backup" "$old_backup.sha256"
    log "Deleted expired backup: $(basename "$old_backup")"
done

log "Backup process completed."

