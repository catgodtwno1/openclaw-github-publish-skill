#!/usr/bin/env bash
# sanitize-scan.sh — Scan a directory for sensitive content before GitHub publishing
# Usage: bash scripts/sanitize-scan.sh [directory]
# Exit code: 0 = clean, 1 = leaks found
set -euo pipefail

TARGET="${1:-.}"
cd "$TARGET"

echo "🔍 Scanning: $(pwd)"
echo "============================================="

LEAKS=0

scan_pattern() {
  local label="$1" pattern="$2"
  local hits
  hits=$(grep -rni "$pattern" --include='*.md' --include='*.json' --include='*.sh' \
    --include='*.py' --include='*.js' --include='*.ts' --include='*.yaml' --include='*.yml' \
    --include='*.env' --include='*.toml' --include='*.cfg' --include='*.conf' \
    . 2>/dev/null | grep -v '.git/' | grep -v 'REPLACE_ME' | grep -v 'sanitize-scan.sh' \
    | grep -v 'github-publish.sh' | grep -v '\$HOME' | grep -v '\${HOME}' \
    | grep -v '<LAN_IP>' | grep -v '<YOUR_' || true)
  if [ -n "$hits" ]; then
    echo ""
    echo "⚠️  [$label]"
    echo "$hits" | head -10
    if [ "$(echo "$hits" | wc -l)" -gt 10 ]; then
      echo "   ... and more ($(echo "$hits" | wc -l) total)"
    fi
    LEAKS=$((LEAKS+1))
  fi
}

# API keys
scan_pattern "API Keys (sk-*)" 'sk-[a-zA-Z0-9]\{8,\}'
scan_pattern "API Keys (BSA*)" 'BSA[a-zA-Z]\{3,\}'
scan_pattern "API Key assignment" 'api[_-]\?key.*[=:].* [a-zA-Z0-9]\{16,\}'
scan_pattern "Bearer tokens" 'Bearer [a-zA-Z0-9_-]\{20,\}'

# Credentials
scan_pattern "Passwords" 'password.*=\|passwd.*='
scan_pattern "Secrets" 'secret.*=\|SECRET.*='

# Private IPs
scan_pattern "Private IPs (10.x)" '10\.[0-9]\{1,3\}\.[0-9]\{1,3\}\.[0-9]\{1,3\}'
scan_pattern "Private IPs (172.16-31)" '172\.\(1[6-9]\|2[0-9]\|3[01]\)\.[0-9]\{1,3\}\.[0-9]\{1,3\}'
scan_pattern "Private IPs (192.168)" '192\.168\.[0-9]\{1,3\}\.[0-9]\{1,3\}'

# Local paths
scan_pattern "Local paths (/Users/)" '/Users/[a-z][a-z]*/'
scan_pattern "Local paths (/home/)" '/home/[a-z][a-z]*/'

# Phone numbers (Chinese mobile)
scan_pattern "Phone numbers (1xx)" '1[3-9][0-9]\{9\}'

# Email addresses
hits=$(grep -rniE '[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}' \
  --include='*.md' --include='*.json' --include='*.sh' --include='*.py' \
  --include='*.js' --include='*.ts' --include='*.yaml' --include='*.yml' \
  . 2>/dev/null | grep -v '.git/' | grep -v 'sanitize-scan.sh' \
  | grep -v 'you@example.com' | grep -v 'user@' || true)
if [ -n "$hits" ]; then
  echo ""
  echo "⚠️  [Email addresses]"
  echo "$hits" | head -5
  LEAKS=$((LEAKS+1))
fi

echo ""
echo "============================================="
if [ "$LEAKS" -gt 0 ]; then
  echo "❌ Found $LEAKS category(ies) with potential leaks"
  echo ""
  echo "Fix suggestions:"
  echo "  • API keys    → REPLACE_ME or \${ENV_VAR_NAME}"
  echo "  • Private IPs → <LAN_IP>"
  echo "  • Local paths → \$HOME or \${HOME}"
  echo "  • Credentials → remove or use placeholder"
  exit 1
else
  echo "✅ No sensitive content detected"
  exit 0
fi
