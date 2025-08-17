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
# GITEA_REPO      -> git repo URL (ssh or https)
# BRANCH          -> branch to monitor (e.g., main)
# LOCAL_REPO_PATH -> local path to clone/pull the repo
# SSH_HOST        -> remote host to run the script
# SSH_USER        -> remote ssh user
# REMOTE_SCRIPT   -> full path of the remote script to execute

mkdir -p "$LOCAL_REPO_PATH"

# Clone repo if not exists
if [ ! -d "$LOCAL_REPO_PATH/.git" ]; then
    git clone -b "$BRANCH" "$GITEA_REPO" "$LOCAL_REPO_PATH"
fi

cd "$LOCAL_REPO_PATH"

# Fetch latest changes
git fetch origin "$BRANCH"

# Get latest commit hashes
LOCAL_HASH=$(git rev-parse HEAD)
REMOTE_HASH=$(git rev-parse origin/"$BRANCH")

if [ "$LOCAL_HASH" != "$REMOTE_HASH" ]; then
    echo "🚀 New commit detected on $BRANCH. Pulling changes..."
    git pull origin "$BRANCH"
    
    echo "Executing remote script via SSH..."
    ssh "$SSH_USER@$SSH_HOST" "bash -s" < "$REMOTE_SCRIPT"
else
    echo "No new commits on $BRANCH."
fi
