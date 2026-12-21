#!/usr/bin/env bash
# Covering check for audit finding 6 (mcp-servers/servers/postgres.yml):
# 1. The connection string is delivered via command.args placeholder substitution,
#    matching how sqlite.yml signals argv substitution.
# 2. The POSTGRES_CONNECTION_STRING validation regex makes the port optional.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
file="$repo_root/mcp-servers/servers/postgres.yml"

if [ ! -f "$file" ]; then
  echo "FAIL: missing $file" >&2
  exit 1
fi

# --- Check 1: connection string passed as argv placeholder ---
if grep -q '"${POSTGRES_CONNECTION_STRING}"' "$file"; then
  echo "PASS: connection string delivered via \${POSTGRES_CONNECTION_STRING} argv substitution"
else
  echo "FAIL: no \${POSTGRES_CONNECTION_STRING} placeholder in command.args" >&2
  exit 1
fi

# --- Check 2: validation regex accepts portless URLs ---
python3 - "$file" <<'EOF'
import re, sys

path = sys.argv[1]
text = open(path).read()

m = re.search(r'^\s*validation:\s*"([^"]+)"', text, re.M)
if not m:
    print("FAIL: no validation regex found", file=sys.stderr)
    sys.exit(1)
pattern = m.group(1)
rx = re.compile(pattern)

cases = [
    # (connection string, expected match)
    ("postgresql://user:password@localhost/dbname", True),        # portless: must be accepted
    ("postgresql://user:password@localhost:5432/dbname", True),   # explicit port: still accepted
    ("postgres://user:password@db.example.com/app", True),        # short scheme + portless
    ("mysql://user:password@localhost:3306/db", False),           # wrong scheme: rejected
    ("postgresql://user@localhost/dbname", False),                # missing password: rejected
]
failed = False
for value, expected in cases:
    got = bool(rx.match(value))
    if got != expected:
        print(f"FAIL: {value!r} matched={got}, expected={expected}", file=sys.stderr)
        failed = True
    else:
        print(f"PASS: regex {'accepts' if expected else 'rejects'} {value}")
sys.exit(1 if failed else 0)
EOF

echo "All postgres MCP definition checks passed."