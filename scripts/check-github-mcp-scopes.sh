#!/bin/bash
# Check that GitHub MCP server definition has complete scope guidance
# Covers audit finding 7 fix: ensures pull_requests/read is included for PR listing

set -e

GITHUB_YML="mcp-servers/servers/github.yml"

echo "Checking GitHub MCP server definition..."

# Check that the file exists
if [ ! -f "$GITHUB_YML" ]; then
    echo "❌ ERROR: $GITHUB_YML not found"
    exit 1
fi

# Check that pull_requests/read is mentioned in read-only guidance
if ! grep -q "pull_requests/read" "$GITHUB_YML"; then
    echo "❌ ERROR: pull_requests/read not found in $GITHUB_YML"
    echo "   Fine-grained read-only guidance must include pull_requests/read for PR listing"
    exit 1
fi

# Check that contents/read is present (required for commits)
if ! grep -q "contents/read" "$GITHUB_YML"; then
    echo "❌ ERROR: contents/read not found in $GITHUB_YML"
    exit 1
fi

# Check that metadata/read is present (required for general metadata)
if ! grep -q "metadata/read" "$GITHUB_YML"; then
    echo "❌ ERROR: metadata/read not found in $GITHUB_YML"
    exit 1
fi

# Check that issues/write is present (required for issue creation)
if ! grep -q "issues/write" "$GITHUB_YML"; then
    echo "❌ ERROR: issues/write not found in $GITHUB_YML"
    exit 1
fi

# Check that the examples mention pull requests (which requires the above scopes)
if ! grep -q "List open pull requests" "$GITHUB_YML"; then
    echo "⚠ WARNING: Examples don't mention pull requests"
fi

# Verify token validation regex accepts all required token types
if ! grep -q "ghp_\|gho_\|ghu_" "$GITHUB_YML"; then
    echo "❌ ERROR: Token validation regex missing required prefixes"
    exit 1
fi

echo "✅ All GitHub MCP scope guidance checks passed"
exit 0