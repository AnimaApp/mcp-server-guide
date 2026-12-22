---
name: update-artifact
description: "Find an existing AgentGrid artifact and change it: fix, extend, restyle or rewrite a report, document, presentation, app or website already saved there. Use for \"Update the website we created last week\", \"Find the presentation we made last month\", \"Add a section to my AgentGrid report\", \"Fix the bug in my app\", \"Change the colors on this page\". Not for creating something new (use share-artifact)."
---

# Find and update an artifact

Each artifact is a repository of files. Change it with `artifact-explore` to read and `artifact-edit` to write. Never call `artifact-create` to change an existing artifact: it makes a new one.

## Check access first

Before the first change in a chat, call `workspace-list_workspaces` once and keep the answer. Each workspace lists what you may do there in `capabilities` (read, write, share, publish). Changing an artifact needs `write` in the workspace it is filed in (`workspaceId` in `workspace-list_artifacts`).

- If you have it, go on. Create new artifacts in a workspace where you have `write`, preferring the one with `isGeneral: true`.
- If you do not, do not call the tool that would fail. Tell the user in two lines what you can do now (read, summarize, list), what access is missing, and give them `agent.manageUrl` from the answer, where they can change it. If they are only a viewer in that workspace, a team admin has to give them edit access first.
- Access changes apply on the next call, with no reconnect. When the user says they changed it, call `workspace-list_workspaces` again and finish the original request.
- If a call is still refused, give the user the `manageUrl` from the error once and do not retry.

## Find it

- From a link: the `sessionId` is the last path segment of `https://app.agentgrid.io/artifacts/<sessionId>`.
- Otherwise call `workspace-list_artifacts` and match by name, type and date. It lists the most recently updated first. It is not a full inventory, even when `truncated` is false: if nothing matches, ask the user for the link.
- If several match, show the two or three closest by name and date and let the user pick.

## Read before you edit

1. `artifact-explore(sessionId, action: "tree")` lists files. `action: "search"` with `query` finds text.
2. `artifact-explore(sessionId, action: "read", paths: [...])` reads up to 10 files. Use `range: "start,end"` for one long file.
3. Keep the full `revision` from the response. Do not use `HEAD` or a short id.
4. Never write content you have not read in full. If a file comes back with `truncated: true` or `deferred: true`, read the rest first.

## Edit

Call `artifact-edit(sessionId, baseRevision, commitMessage, changes)` with 1 to 20 changes. They apply in order, all or none, as one commit:

- `{ op: "str_replace", path, oldText, newText }`: `oldText` must occur exactly once. Add nearby lines until it is unique, or set `replaceAll: true` with `expectedReplacements`.
- `{ op: "write", path, content }`: whole-file content. Add `encoding: "base64"` for a binary file up to 256 KB.
- `{ op: "delete", path }` and `{ op: "move", fromPath, toPath }`. A move does not update imports; add `str_replace` changes for them.

Keep `commitMessage` plain text with no `Co-Authored-By` or other trailers; the server adds those. Use the returned `revision` for the next edit.

If the user has the artifact open in Live Canvas and wants layout or design changes they can watch, use the edit-visually skill instead.

## Reply

Say in one or two lines what changed and give `artifactUrl`. Offer one next step: look at the version history, share it, or publish it.

## Failures

Do not show raw error text.

- `REVISION_CONFLICT`: someone else changed the artifact. Read the files listed in `changedSinceBase` again, reapply your change to the new content, and retry with the new `revision`.
- Replacement not unique or not found: read the file again and widen `oldText`.
- No access: the error carries a `manageUrl`; give it to the user.
