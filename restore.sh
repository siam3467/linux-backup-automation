
#!/usr/bin/env bash

# Linux Backup Recovery Tool
# Author: MD. Siam

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

BACKUP_DIR="$SCRIPT_DIR/backups"
LOG_FILE="$SCRIPT_DIR/logs/backup.log"

RESTORE_BASE="$SCRIPT_DIR/restored"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

# Require a backup filename
if [[ $# -ne 1 ]]; then
    echo "Usage: ./restore.sh BACKUP_FILENAME"
    echo ""
    echo "Available backups:"
    ls -1 "$BACKUP_DIR"/*.tar.gz 2>/dev/null || echo "No backups found."
    exit 1
fi

BACKUP_NAME="$1"

# Accept only a filename, not an arbitrary path
if [[ "$BACKUP_NAME" != "$(basename "$BACKUP_NAME")" ||
      "$BACKUP_NAME" != backup_*.tar.gz ]]; then
    echo "ERROR: Invalid backup filename."
    exit 1
fi

BACKUP_FILE="$BACKUP_DIR/$BACKUP_NAME"
CHECKSUM_FILE="$BACKUP_FILE.sha256"

# Check backup existence
if [[ ! -f "$BACKUP_FILE" ]]; then
    log "ERROR: Backup file not found."
    exit 1
fi

# Verify checksum
if [[ ! -f "$CHECKSUM_FILE" ]]; then
    log "ERROR: Checksum file not found."
    exit 1
fi

if ! (cd "$BACKUP_DIR" && sha256sum -c "$BACKUP_NAME.sha256"); then
    log "ERROR: Checksum verification failed."
    exit 1
fi

# Verify archive
if ! tar -tzf "$BACKUP_FILE" > /dev/null; then
    log "ERROR: Invalid backup archive."
    exit 1
fi

# Create a separate restore directory
mkdir -p "$RESTORE_BASE"

RESTORE_DIR="$RESTORE_BASE/restore_$(date +%Y%m%d_%H%M%S)"

mkdir -p "$RESTORE_DIR"

# Restore files
if tar -xzf "$BACKUP_FILE" -C "$RESTORE_DIR"; then
    log "SUCCESS: Backup restored."
    log "Restore location: $RESTORE_DIR"
else
    log "ERROR: Restore failed."
    exit 1
fi
