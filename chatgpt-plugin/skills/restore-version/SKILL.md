---
name: restore-version
description: "Show what changed in an AgentGrid artifact and bring back an earlier version. Use for \"Undo the changes the last agent made\", \"Restore yesterday's version\", \"What did Claude change in my app?\", \"Show me the version history\", \"Go back to how it looked before\". Every artifact keeps full version history, so earlier work is never lost."
---

# Version history and restore

Every change to an artifact is a commit. You can read any earlier version and restore it as a new commit; the history itself is never rewritten.

## Show what changed

1. `artifact-explore(sessionId, action: "history")` lists commits, newest first (up to 50; continue with `cursor`). Each shows when it was made, its message and who made it.
2. For one commit, `artifact-explore(sessionId, action: "history", revision: "<commit>")` lists the files it changed.
3. Summarize in plain words: who changed what, and when. Do not paste commit ids unless the user asks.

## Restore an earlier version

1. Agree with the user on the target: the commit just before the change they want gone. Confirm before writing.
2. Find every file that changed since then: the files listed in each later commit.
3. Read each one as it was: `artifact-explore(sessionId, action: "read", paths: [...], revision: "<target>")`.
4. Read the current state with `artifact-explore` and keep its `revision`.
5. Call `artifact-edit` with `baseRevision` set to the current `revision`:
   - `write` each changed file with its old content.
   - `delete` files that were added after the target.
   - `write` files that were deleted after the target, from their old content.
   - Use a plain message such as `Restore version from <date>`.
6. Tell the user it is restored, and that the version they replaced is still in the history.

A read that returns `asset: true` is a binary file with no text content. If one changed, restore what you can and tell the user they can restore the whole version from the artifact's history in AgentGrid with **Restore this version**.

Restoring changes the files only. If the site is published, it stays on the old content until it is published again.

## Failures

Do not show raw error text. On `REVISION_CONFLICT`, someone changed the artifact meanwhile: read it again, check the restore still makes sense, and retry. If the error carries a `manageUrl`, give it to the user.
