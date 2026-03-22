#!/usr/bin/env bash
# batch-publish.sh — Publish all git repos under a directory
# Usage: bash scripts/batch-publish.sh /path/to/export/dir
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
EXPORT_DIR="${1:-.}"

echo "🔄 Batch publishing repos under: $EXPORT_DIR"
echo ""

SUCCESS=0
FAILED=0
SKIPPED=0

for dir in "$EXPORT_DIR"/*/; do
  [ -d "$dir/.git" ] || continue
  name="$(basename "$dir")"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "📂 $name"

  cd "$dir"
  remote="$(git remote get-url origin 2>/dev/null | sed 's|.*github.com[:/]||;s|\.git$||')" || true
  if [ -z "$remote" ]; then
    echo "⏭️  No git remote — skipping"
    SKIPPED=$((SKIPPED+1))
    continue
  fi

  if bash "$SCRIPT_DIR/github-publish.sh" "$remote" "chore: batch update $(date '+%Y-%m-%d')" 2>&1; then
    SUCCESS=$((SUCCESS+1))
  else
    echo "❌ Failed for $name"
    FAILED=$((FAILED+1))
  fi
  echo ""
done

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📊 Results: ✅ $SUCCESS succeeded, ❌ $FAILED failed, ⏭️ $SKIPPED skipped"
