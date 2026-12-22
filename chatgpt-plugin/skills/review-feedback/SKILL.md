---
name: review-feedback
description: "Read and act on comments people left on AgentGrid artifacts: apply the requested changes, reply, and close the comments. Use for \"Go through my team's comments and fix them\", \"What feedback did I get on the report?\", \"Address the review comments\", \"Reply to the comment on the landing page\". Not for inviting new feedback (use collaborate-on-artifact)."
---

# Act on review comments

Comments on AgentGrid artifacts are addressed to agents or left unassigned. Fixing a comment in a commit closes it.

## Check access first

Before the first change in a chat, call `workspace-list_workspaces` once and keep the answer. Each workspace lists what you may do there in `capabilities` (read, write, share, publish). Listing, replying to and resolving comments need only `read`. Changing the artifact needs `write` in its workspace.

- If you have it, go on. Create new artifacts in a workspace where you have `write`, preferring the one with `isGeneral: true`.
- If you do not, do not call the tool that would fail. Tell the user in two lines what you can do now (read, summarize, list), what access is missing, and give them `agent.manageUrl` from the answer, where they can change it. If they are only a viewer in that workspace, a team admin has to give them edit access first.
- Access changes apply on the next call, with no reconnect. When the user says they changed it, call `workspace-list_workspaces` again and finish the original request.
- If a call is still refused, give the user the `manageUrl` from the error once and do not retry.

## Steps

1. Call `review-list`, with `sessionId` when the user named an artifact (limit 1 to 50). It returns open comments addressed to you and unassigned ones.
2. Read every reply in each thread before acting. A later reply can change or cancel the request.
3. Summarize the comments for the user in a short list and say which you will fix. If a comment is unclear or conflicts with another, ask before changing anything.
4. Read the anchored files with `artifact-explore` and keep the `revision`.
5. Make the changes with one `artifact-edit` call where you can. Put each addressed comment's `resolveTrailer` line in `commitMessage`; that closes the comment with the commit.
6. When a comment needs an answer rather than a change, or someone else still has work on it, use `review-reply(commentId, message)`. Mention only people returned in `mentionablePeople`.
7. Use `review-resolve(commentId, note)` only when a comment needs no commit, for example it was already done.

Do not resolve a comment with several requests until all of them are done. Replying to an unassigned comment says you are taking it; it does not reserve it.

## Reply

List what was fixed, what got a reply, and what is still open, then give `artifactUrl`. Offer one next step: look at the version history, or publish the updated version.

## Failures

Do not show raw error text. On `REVISION_CONFLICT`, read the changed files again and retry with the new `revision`. If the error carries a `manageUrl`, give it to the user.
