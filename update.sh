#!/bin/bash -e
# Regenerates plugins/zshot from a zshot binary. Everything under plugins/zshot
# is that binary's output (`zshot --install-skill zshot.plugin`); change it in
# zshot, not here.
#
#   ./update.sh [path/to/zshot]     defaults to the zshot on PATH
#
# Leaves committing and pushing to the caller.
cd "$(dirname "${BASH_SOURCE[0]}")"
ZSHOT_BIN="${1:-zshot}"
PLUGIN=plugins/zshot

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

"$ZSHOT_BIN" --install-skill "$WORK/zshot.plugin"

rm -rf "$PLUGIN"
mkdir -p "$PLUGIN"
unzip -q "$WORK/zshot.plugin" -d "$PLUGIN"
# The plugin's own license and icon; zshot carries its own license.
cp LICENSE "$PLUGIN/LICENSE"
cp assets/icon.png "$PLUGIN/.claude-plugin/icon.png"

VERSION="$(sed -n 's/.*"version":"\([^"]*\)".*/\1/p' "$PLUGIN/.claude-plugin/plugin.json")"
if [ -z "$VERSION" ]; then
  echo "error: $PLUGIN/.claude-plugin/plugin.json names no version" >&2
  exit 1
fi

if command -v claude >/dev/null; then
  claude plugin validate --strict .
  claude plugin validate --strict --profile directory "$PLUGIN"
else
  echo "warning: claude is not installed; the plugin was not validated" >&2
fi

echo "zshot plugin $VERSION written to $PLUGIN"
