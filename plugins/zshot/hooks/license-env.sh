#!/bin/sh
# Session-start hook of the zshot plugin.
#
# The host passes the plugin's license key option to hooks and to the MCP
# server, but not to the shell commands the model runs. This writes the key
# into the session's environment file as ZSHOT_LICENSE, which zshot reads, so
# CLI runs are licensed as well.

key=${CLAUDE_PLUGIN_OPTION_LICENSE_KEY:-}
[ -n "$key" ] || exit 0
[ -n "${CLAUDE_ENV_FILE:-}" ] || exit 0

# The key is written inside single quotes. A value that would end the quoting
# is not a license key, so it is left out.
newline='
'
case $key in
  *"'"* | *"$newline"*) exit 0 ;;
esac

printf "export ZSHOT_LICENSE='%s'\n" "$key" >> "$CLAUDE_ENV_FILE"
