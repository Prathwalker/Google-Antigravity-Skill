#!/usr/bin/env bash
# Sync Antigravity global skills with GitHub (macOS / Linux)
set -euo pipefail

cd "$(dirname "$0")"

if ! git remote | grep -qx "origin"; then
  echo "Error: No 'origin' remote configured. Run: git remote add origin <your-repo-url>" >&2
  exit 1
fi

BRANCH="$(git rev-parse --abbrev-ref HEAD)"
if [ -z "$BRANCH" ] || [ "$BRANCH" = "HEAD" ]; then
  BRANCH="main"
fi

echo "Pulling latest skills from origin/$BRANCH..."
if git fetch origin "$BRANCH" 2>/dev/null && git rev-parse --verify "origin/$BRANCH" >/dev/null 2>&1; then
  git pull --rebase --autostash origin "$BRANCH"
fi

git add -A
if [ -z "$(git status --porcelain)" ]; then
  echo "Skills are already up to date with GitHub."
  exit 0
fi

CHANGED="$(git status --porcelain | awk '{print $2}' | sed 's/"//g' | cut -d/ -f1 | sort -u | paste -sd ', ' -)"
if [ "${#CHANGED}" -gt 72 ]; then
  COUNT="$(git status --porcelain | awk '{print $2}' | sed 's/"//g' | cut -d/ -f1 | sort -u | wc -l | tr -d ' ')"
  CHANGED="${COUNT} items"
fi

MESSAGE="Sync skills (${CHANGED}) - $(date '+%Y-%m-%d %H:%M')"
echo "Committing: $MESSAGE"
git commit -m "$MESSAGE"

echo "Pushing to origin/$BRANCH..."
git push -u origin "$BRANCH"
echo "All skills synced successfully!"
