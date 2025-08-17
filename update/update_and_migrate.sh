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
# GITEA_REPO   -> git repo URL (ssh or https)
# BENCH_PATH   -> path to your bench instance
# SITE_NAME    -> site you want to migrate
# BACKUP_PATH  -> path to store backup zip files

TODAY=$(date +"%Y-%m-%d")
BACKUP_FILE="$BACKUP_PATH/apps-backup-$TODAY.zip"

echo "==== Pulling latest changes from $GITEA_REPO ===="
cd "$BENCH_PATH/apps"

# Iterate over all apps and pull changes
for app in */ ; do
    if [ -d "$app/.git" ]; then
        echo "Updating app: $app"
        cd "$app"
        git pull origin main || git pull origin master
        cd ..
    fi
done

echo "==== Running bench migrate on site $SITE_NAME ===="
cd "$BENCH_PATH"
bench --site "$SITE_NAME" migrate

echo "==== Backing up apps to $BACKUP_FILE ===="
zip -r "$BACKUP_FILE" "$BENCH_PATH/apps"

echo "✅ Done! Backup stored at $BACKUP_FILE"
