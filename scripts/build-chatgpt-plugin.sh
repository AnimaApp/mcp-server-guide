#!/usr/bin/env bash
# Packages chatgpt-plugin/ as the ZIP the OpenAI platform takes
# (Plugins > AgentGrid.io - Shared Drive > Metadata & skills > Create draft from ZIP).
#
# The ZIP holds .codex-plugin/plugin.json, .mcp.json, skills/ and assets/ at
# its root.
# .mcp.json keeps the plugin's MCP connection: the platform refuses a package
# without it, although its own "Download release ZIP" leaves it out. Its URL
# must stay the registered one; changing it needs OpenAI support. Do not add
# an apps / .app.json declaration: ZIPs with one cannot be submitted. Bump "version" in plugin.json before each upload.
set -euo pipefail

cd "$(dirname "$0")/../chatgpt-plugin"

VERSION="$(sed -n 's/^ *"version": *"\([^"]*\)".*/\1/p' .codex-plugin/plugin.json)"
OUT="${1:-../dist/agentgrid-chatgpt-plugin-${VERSION}.zip}"

mkdir -p "$(dirname "$OUT")"
rm -f "$OUT"
# -X drops extra file attributes; find+sort keeps the entry order stable.
find .codex-plugin .mcp.json skills assets -type f ! -name '.DS_Store' | LC_ALL=C sort | zip -q -X "$OUT" -@

echo "Wrote $OUT"
