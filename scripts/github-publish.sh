#!/usr/bin/env bash
# github-publish.sh — Create or update a public GitHub repo with sanitization
# Usage:
#   bash scripts/github-publish.sh                     # auto-detect from git remote
#   bash scripts/github-publish.sh owner/repo-name     # explicit repo
#   bash scripts/github-publish.sh owner/repo-name "commit message"
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Allow running from project dir (not just skill dir)
PROJECT_DIR="$(pwd)"

# Determine repo name
if [ -n "${1:-}" ]; then
  REPO="$1"
else
  REPO="$(git remote get-url origin 2>/dev/null | sed 's|.*github.com[:/]||;s|\.git$||')" || true
  if [ -z "$REPO" ]; then
    echo "❌ No repo specified and no git remote found."
    echo "Usage: bash scripts/github-publish.sh owner/repo-name"
    exit 1
  fi
fi

COMMIT_MSG="${2:-"chore: update $(date '+%Y-%m-%d %H:%M')"}"

echo "📦 Project: $PROJECT_DIR"
echo "🎯 Target:  $REPO"
echo ""

# Step 1: Sanitization scan
echo "=== Step 1: Sanitization Scan ==="
if ! bash "$SCRIPT_DIR/sanitize-scan.sh" "$PROJECT_DIR"; then
  echo ""
  echo "❌ Sanitization failed. Fix leaks before publishing."
  exit 1
fi
echo ""

# Step 2: Initialize git if needed
if [ ! -d "$PROJECT_DIR/.git" ]; then
  echo "=== Step 2: Git Init ==="
  cd "$PROJECT_DIR"
  git init
  git checkout -b main
  echo ""
fi

cd "$PROJECT_DIR"

# Step 3: Check if GitHub repo exists
echo "=== Step 3: GitHub Repo ==="
if gh repo view "$REPO" &>/dev/null; then
  echo "📦 Repo exists — updating..."
  # Ensure remote is set
  if ! git remote get-url origin &>/dev/null; then
    git remote add origin "https://github.com/${REPO}.git"
  fi
else
  echo "🆕 Creating public repo: $REPO"
  # Extract description: try SKILL.md frontmatter, then README first line
  DESC=""
  if [ -f SKILL.md ]; then
    DESC=$(sed -n '/^description:/{ s/^description: *//; s/\. .*//; p; q; }' SKILL.md 2>/dev/null || true)
  fi
  if [ -z "$DESC" ] && [ -f README.md ]; then
    DESC=$(sed -n '1s/^#\+ *//p' README.md 2>/dev/null | head -1 || true)
  fi
  DESC="${DESC:-OpenClaw skill}"

  gh repo create "$REPO" --public --description "$DESC" --source . --push
  echo "✅ Created and pushed: https://github.com/${REPO}"
  exit 0
fi

# Step 4: Stage, commit, push
echo ""
echo "=== Step 4: Commit & Push ==="
git add -A
if git diff --cached --quiet; then
  echo "ℹ️  No changes to commit"
else
  git commit -m "$COMMIT_MSG"
  git push origin main
  echo "✅ Pushed: https://github.com/${REPO}"
fi
