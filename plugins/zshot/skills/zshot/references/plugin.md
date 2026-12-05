# Running as a plugin

This skill was installed by the zshot plugin. The plugin adds three things to
the skill: a `zshot` MCP server the host starts, a license key option, and a
session-start hook that exports the key to shell commands.

## The MCP server

The host starts the server with `zshot --mcp-local-server`, over stdio. When its
tools (`zshot:render`, `zshot:session_start`, …) are listed, use them as
`SKILL.md` describes.

When the tools are missing, the server did not start. The usual cause is that
`zshot` is not installed, as in a new sandbox or cloud workspace:

1. Check with `zshot --version`. If the command is not found, install it:
   `npm install -g @zshot/cli`. [licensing.md](licensing.md) covers containers
   and other platforms.
2. Carry on with the CLI. It does everything the MCP tools do, and
   [navigation-stdio.md](navigation-stdio.md) drives navigator sessions.
   In a container or sandbox, pass `--container` on every run, or set
   `ZSHOT_CONTAINER=1`. If the sandbox uses an HTTP proxy for network access,
   also pass `--proxy-non-browser-requests`, or set
   `ZSHOT_PROXY_NON_BROWSER_REQUESTS=1`.
3. The host starts the server when a session begins, so it stays down for this
   session. Tell the user it will start in their next session, or that
   reconnecting the `zshot` server from the host's MCP settings (`/mcp` in
   Claude Code) starts it now.

To run a server for another client, use `zshot --mcp-local-server` (stdio) or
`zshot --server --server-enable-mcp` (HTTP at `/mcp`). Neither adds tools to
your own session.

The host's MCP server only uses container mode or non-browser proxying when
`ZSHOT_CONTAINER=1` or `ZSHOT_PROXY_NON_BROWSER_REQUESTS=1` is set in the
workspace environment. In a container or proxied sandbox without them, prefer
the CLI with `--container` (and `--proxy-non-browser-requests`) over the MCP
tools, and tell the user to set those variables in the workspace environment.

## The license key

The plugin has one option, **ZShot license key**. The user sets it in the
plugin's settings, where the host stores it as a secret. It is optional: free
features work without it.

The key reaches zshot as the `ZSHOT_LICENSE` environment variable, both in the
MCP server and in the shell commands you run. You never see or pass the key, so
do not add `--license-key`.

When zshot reports a license error:

- No key is set, or the tier is too low: tell the user which tier the feature
  needs and that they can enter a key in the zshot plugin's options. Do not ask
  them to paste a key into the conversation. A key set during a session takes
  effect in the next session.
- The user has no license: [licensing.md](licensing.md) covers the Pro trial
  and borrowing a license with a lease.
