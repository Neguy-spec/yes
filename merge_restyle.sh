#!/usr/bin/env bash
set -e
cd /workspaces/yes

echo "<mark> 1. Check for unsaved work </mark>"
if [ -n "$(git status --porcelain)" ]; then
  echo "Uncommitted changes found - stashing them so nothing is lost..."
  git stash
fi

echo "<mark> 2. Fetch latest </mark>"
git fetch origin

echo "<mark> 3. Switch to main </mark>"
git checkout main
git pull origin main

echo "<mark> 4. Merge the restyle branch </mark>"
if git merge split-restyle --no-edit; then
  echo "Merge OK."
else
  echo "Conflict detected - fixing by taking the restyle version:"
  git checkout --theirs . 2>/dev/null || true
  git add -A
  git commit --no-edit -m "Merge restyle branch" || true
fi

echo "<mark> 5. Verify restyle is on main </mark>"
if grep -q "rahhCard" FILES/split/ChessPlayLab.swift; then
  echo "OK: new design system is present."
else
  echo "WARNING: restyle not found - aborting."
  exit 1
fi

echo
echo "DONE - committed locally on main. NOT pushed."
echo "When you're ready for Codemagic to build it, run:"
echo "  git push origin main"
