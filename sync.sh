#!/bin/bash
# Auto-sync script for Claude Cowork official plugins
# This script checks for upstream updates and syncs to GitHub & Gitee

set -e

WORK_DIR="/tmp/cowork-plugin-sync"
UPSTREAM_REPO="https://github.com/anthropics/knowledge-work-plugins.git"
GITHUB_REPO="https://pengt1993:${GITHUB_TOKEN}@github.com/pengt1993/cowork-plugins.git"
GITEE_REPO="https://teyijiu_93:${GITEE_TOKEN}@gitee.com/teyijiu_93/cowork-plugins.git"

rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR"

# Clone upstream
echo "=== Cloning upstream ==="
git clone --depth 1 "$UPSTREAM_REPO" "$WORK_DIR/upstream"

# Clone user's repo (from GitHub as source of truth)
echo "=== Cloning current backup ==="
git clone --depth 1 "$GITHUB_REPO" "$WORK_DIR/backup"

cd "$WORK_DIR/backup"

# Compare: check if upstream has new commits
UPSTREAM_HASH=$(cd "$WORK_DIR/upstream" && git rev-parse HEAD)
BACKUP_HASH=$(git rev-parse HEAD)

echo "Upstream: $UPSTREAM_HASH"
echo "Backup:   $BACKUP_HASH"

if [ "$UPSTREAM_HASH" != "$BACKUP_HASH" ]; then
    echo "=== Upstream changed, syncing ==="
    
    # Fetch and merge
    git remote add upstream "$UPSTREAM_REPO"
    git fetch upstream main
    git merge upstream/main --no-edit
    
    # Push to GitHub
    git push "$GITHUB_REPO" main
    
    # Push to Gitee
    git push "$GITEE_REPO" main
    
    echo "=== Sync complete ==="
else
    echo "=== Already up to date ==="
fi

rm -rf "$WORK_DIR"
