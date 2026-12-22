---
name: continue-with-another-agent
description: "Move work from ChatGPT to another AI agent, or pick up work another agent started. Use for \"I want to continue working on this in Claude\", \"Open this in Cursor\", \"Hand this to Codex\", \"Let Claude Code finish this app\", \"Continue the project my agent started\", \"Where is the app Claude made?\". AgentGrid keeps one shared copy every connected agent can read and edit."
---

# Continue work across AI agents

AgentGrid keeps one copy of the work that ChatGPT, Claude, Claude Code, Cursor and Codex can all open. Nothing is exported or pasted between tools.

## Check access first

Before the first change in a chat, call `workspace-list_workspaces` once and keep the answer. Each workspace lists what you may do there in `capabilities` (read, write, share, publish). Saving the work needs `write` in a workspace. Picking up work another agent started needs only `read` until you change it.

- If you have it, go on. Create new artifacts in a workspace where you have `write`, preferring the one with `isGeneral: true`.
- If you do not, do not call the tool that would fail. Tell the user in two lines what you can do now (read, summarize, list), what access is missing, and give them `agent.manageUrl` from the answer, where they can change it. If they are only a viewer in that workspace, a team admin has to give them edit access first.
- Access changes apply on the next call, with no reconnect. When the user says they changed it, call `workspace-list_workspaces` again and finish the original request.
- If a call is still refused, give the user the `manageUrl` from the error once and do not retry.

## Hand off from ChatGPT

1. Save the current work to AgentGrid, as in share-artifact, unless it is already there.
2. Give the user `artifactUrl`.
3. Tell them how to connect the other agent, only for the one they named:

| Agent | Connect |
|---|---|
| Claude (web or desktop) | Add the AgentGrid connector: https://claude.ai/directory/agent-grid |
| Claude Code | `claude mcp add --transport http anima https://api.agentgrid.io/v1/mcp` |
| Codex | `codex mcp add anima --url https://api.agentgrid.io/v1/mcp` |
| Cursor or VS Code | Add an HTTP MCP server with URL `https://api.agentgrid.io/v1/mcp` |

4. Give a prompt to paste in the other agent, with the real link:

   > Open this AgentGrid artifact and continue working on it: <artifactUrl>. <one line on what is left to do>

## Pick up work from another agent

1. If the user gave a link, the `sessionId` is its last path segment. Otherwise call `workspace-list_artifacts` and match by name and recent update. The list is not a full inventory: if the artifact is missing, ask for its link.
2. Read the history first: `artifact-explore(sessionId, action: "history")` shows what the other agent changed and when.
3. Read the files you need with `artifact-explore`, then continue as in update-artifact.
4. Call `review-list(sessionId)` to see open comments left for agents.

## Failures

Do not show raw error text. If the artifact is in a workspace you were not given, the error carries a `manageUrl`: give it to the user and say they can grant access there.
