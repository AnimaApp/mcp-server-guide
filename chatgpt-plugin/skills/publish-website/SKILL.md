---
name: publish-website
description: "Put a website, landing page, app or document online at a live public URL with AgentGrid hosting. Use for \"Put this website online\", \"Publish this app\", \"Deploy this page\", \"Host this site\", \"Make this live\", \"Take my site down\". Not for sharing with a team only (use share-artifact): publishing makes the content public to the whole web."
---

# Publish a website or app

Publishing deploys the artifact's saved files to a live public URL. Anyone on the web can open it. Sharing with a team does not need it.

## Check access first

Before the first change in a chat, call `workspace-list_workspaces` once and keep the answer. Each workspace lists what you may do there in `capabilities` (read, write, share, publish). Creating the site needs `write` in a workspace. Putting it online needs `publish` on it.

- If you have it, go on. Create new artifacts in a workspace where you have `write`, preferring the one with `isGeneral: true`.
- If you do not, do not call the tool that would fail. Tell the user in two lines what you can do now (read, summarize, list), what access is missing, and give them `agent.manageUrl` from the answer, where they can change it. If they are only a viewer in that workspace, a team admin has to give them edit access first.
- Access changes apply on the next call, with no reconnect. When the user says they changed it, call `workspace-list_workspaces` again and finish the original request.
- If a call is still refused, give the user the `manageUrl` from the error once and do not retry.

## Steps

1. Find or create the artifact.
   - The site exists only in this chat: create it first as in share-artifact (`artifact-create` with `index.html`, or the `html` / `react` template).
   - It is already on AgentGrid: take the `sessionId` from its URL (the last path segment) or find it with `workspace-list_artifacts`.
2. Make sure the content is final and saved. Publishing takes the last commit; edits made in an open Live Canvas need `canvas-save` first.
3. Publish:
   - If the `artifact-publish` tool is available, call `artifact-publish(sessionId, mode: "webapp")` and give the user `liveUrl`.
   - If it is not available in this chat, make the artifact viewable by anyone with the link: `artifact-update_metadata(sessionId, privacy: "public")`. Give the user `artifactUrl`, and say they can get a live URL from **Share**, then **Publish**, on the artifact's page in AgentGrid.
4. Offer one next step: collect feedback from the team, or keep editing it.

Only publish when the user asked to publish, deploy, host or put it online. Never pass `mode: "designSystem"`.

## Markdown documents

A markdown artifact publishes as a readable page. `liveUrl` shows `README.md`, or the first `.md` file.

## Take a site down

Call `artifact-unpublish(sessionId)`. The artifact and its code stay; only the live URL stops.

## Failures

Do not show raw error text. If publishing fails, say it in one sentence, keep the user's work, and give them `artifactUrl` so nothing is lost. If the user lacks publish rights in that workspace, say so; someone with that right can publish from the artifact's **Share** menu in AgentGrid.
