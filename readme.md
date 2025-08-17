
# Frappe Bench Automation Scripts


1. Pull latest changes from Gitea and migrate your site.
2. Rollback apps from a backup.
3. Watch a Gitea branch for new commits and trigger a remote deployment script.

---

## Scripts Overview

### 1. `update_and_migrate.sh`

**Purpose:**

* Pull the latest changes for all apps from Gitea.
* Run `bench migrate` for the specified site.
* Backup all apps into a `.zip` file with today’s date.

**Usage:**

```bash
./update_and_migrate.sh
```
**Environment Variables (`.env`):**

```env
GITEA_REPO=git@your-gitea.com:youruser/yourrepo.git
BENCH_PATH=/home/frappe/frappe-bench
SITE_NAME=site1.local
BACKUP_PATH=/home/frappe/backups
```

---

### 2. `rollback.sh`

**Purpose:**

* Rollback apps from a previously created backup.
* Rebuild bench and migrate the site after restoration.

**Usage:**

```bash
./rollback.sh YYYY-MM-DD
```

**Environment Variables (`.env`):**

```env
BENCH_PATH=/home/frappe/frappe-bench
SITE_NAME=site1.local
BACKUP_PATH=/home/frappe/backups
```

**Notes:**

* Only rolls back apps (code).
* Database or files are **not rolled back** unless added manually.

---

### 3. `gitea_watcher.sh`

**Purpose:**

* Monitor a Gitea branch for new commits.
* If a new commit is detected, pull changes and execute a remote SSH script.

**Usage:**

```bash
./gitea_watcher.sh
```

**Environment Variables (`.env`):**

```env
GITEA_REPO=git@your-gitea.com:youruser/yourrepo.git
BRANCH=main
LOCAL_REPO_PATH=/home/frappe/repo_watch
SSH_HOST=remote.server.com
SSH_USER=frappe
REMOTE_SCRIPT=/home/frappe/deploy_scripts/run_deploy.sh
```

**Notes:**

* Can be run manually or via **cron** for periodic checks.
* Compares **local HEAD** with **remote branch HEAD** to detect changes.

---

## Setup Instructions

1. Clone this repository to your server.
2. Create a `.env` file with the required variables for each script.
3. Make scripts executable:

```bash
chmod +x update_and_migrate.sh rollback.sh gitea_watcher.sh
```

4. Run scripts as needed.

---

## Recommended Workflow

1. Run `update_and_migrate.sh` to update apps and migrate the site.
2. If something goes wrong, run `rollback.sh` with the backup date.
3. Optionally, run `gitea_watcher.sh` to automate deployment on new commits.

---
