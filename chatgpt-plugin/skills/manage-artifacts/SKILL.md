---
name: manage-artifacts
description: "Organize AgentGrid artifacts: list them, rename, make a copy, move between workspaces, change who can see them, take a site offline, or delete. Use for \"Make another version without changing the original\", \"Rename this to Q3 report\", \"Keep all my project documents and apps together\", \"Show my recent AgentGrid files\", \"Delete the old landing page\"."
---

# Manage artifacts

## Check access first

Before the first change in a chat, call `workspace-list_workspaces` once and keep the answer. Each workspace lists what you may do there in `capabilities` (read, write, share, publish). Listing needs only `read`. Renaming or deleting needs `write` on the artifact, making it public or private needs `share`, moving it needs `write` in both workspaces, and taking a site offline needs `publish`.

- If you have it, go on. Create new artifacts in a workspace where you have `write`, preferring the one with `isGeneral: true`.
- If you do not, do not call the tool that would fail. Tell the user in two lines what you can do now (read, summarize, list), what access is missing, and give them `agent.manageUrl` from the answer, where they can change it. If they are only a viewer in that workspace, a team admin has to give them edit access first.
- Access changes apply on the next call, with no reconnect. When the user says they changed it, call `workspace-list_workspaces` again and finish the original request.
- If a call is still refused, give the user the `manageUrl` from the error once and do not retry.

## List

`workspace-list_artifacts` lists artifacts you can read across workspaces, most recently updated first, each with its `sessionId`, type and `workspaceId`. It is a bounded list, not a full inventory: a short or empty result does not mean there is nothing else. `workspace-list_workspaces` lists workspaces and what you may do in each.

## Rename

`artifact-update_metadata(sessionId, name: "...")`, up to 120 characters.

## Copy without changing the original

`artifact-duplicate(sessionId, name: "...")` makes an independent copy with a new `sessionId` and `artifactUrl`; the default name is "<name> (Copy)". Pass `workspaceId` only if the user named a workspace. If the response is lost, check `workspace-list_artifacts` before retrying: the first call may have made the copy.

## Keep a project together

Move related artifacts into one workspace with `workspace-move_artifact(sessionId, workspaceId)`. A move keeps the URL, history and live site but changes who can reach it: say who gains or loses access before moving anything the user did not name.

## Who can see it

`artifact-update_metadata(sessionId, privacy: "public")` lets anyone with the link view it; `"private"` limits it to the team.

## Take a site offline

`artifact-unpublish(sessionId)` stops the live URL and keeps the artifact.

## Delete

Only when the user explicitly asks. Confirm the artifact by name first. `artifact-delete(sessionId)` is a soft delete the team can recover from. A published artifact must be unpublished first. Agents cannot delete permanently.

## Reply

One line on what changed and the `artifactUrl` of the result.

## Failures

Do not show raw error text. If you lack the capability in that workspace (`write` to rename or move, `share` to change visibility), say which, and that the user can change it in AgentGrid. If the error carries a `manageUrl`, give it to the user.
