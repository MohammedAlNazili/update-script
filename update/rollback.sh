#!/bin/bash
set -e

# Load environment variables
if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs)
else
    echo ".env file not found!"
    exit 1
fi

# Required ENV vars:
# BENCH_PATH   -> path to your bench instance
# SITE_NAME    -> site you want to rollback
# BACKUP_PATH  -> path where backups are stored

ROLLBACK_DATE=$1

if [ -z "$ROLLBACK_DATE" ]; then
    echo "Usage: $0 YYYY-MM-DD"
    exit 1
fi

BACKUP_FILE="$BACKUP_PATH/apps-backup-$ROLLBACK_DATE.zip"

if [ ! -f "$BACKUP_FILE" ]; then
    echo "❌ Backup file $BACKUP_FILE not found!"
    exit 1
fi

echo "==== Stopping bench processes ===="
cd "$BENCH_PATH"
bench stop || true

echo "==== Restoring apps from $BACKUP_FILE ===="
rm -rf "$BENCH_PATH/apps"
unzip "$BACKUP_FILE" -d "$BENCH_PATH/"

echo "==== Rebuilding bench ===="
cd "$BENCH_PATH"
bench setup requirements
bench build

echo "==== Running bench migrate for site $SITE_NAME ===="
bench --site "$SITE_NAME" migrate

echo "==== Starting bench again ===="
bench start &
sleep 5

echo "✅ Rollback complete! Restored apps from $ROLLBACK_DATE"
