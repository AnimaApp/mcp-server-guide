---
name: share-artifact
description: "Save something created in ChatGPT to AgentGrid and return a link the user can share or open later: a report, document, presentation, dashboard, interactive app, website, table or code. Use for \"Share this report with my team\", \"Give me a link to this dashboard\", \"Save this somewhere I can access later\", \"Upload this to AgentGrid\", \"Turn this into slides my team can see\". Not for changing something already on AgentGrid (use update-artifact) or deploying a site to a public URL (use publish-website)."
---

# Share or save work on AgentGrid

The goal is a working link in the user's hands fast. Every artifact gets an `artifactUrl`; people with access to its workspace can open it as soon as it exists.

## Check access first

Before the first change in a chat, call `workspace-list_workspaces` once and keep the answer. Each workspace lists what you may do there in `capabilities` (read, write, share, publish). Creating the artifact needs `write` in a workspace. Changing who can see it needs `share` on it.

- If you have it, go on. Create new artifacts in a workspace where you have `write`, preferring the one with `isGeneral: true`.
- If you do not, do not call the tool that would fail. Tell the user in two lines what you can do now (read, summarize, list), what access is missing, and give them `agent.manageUrl` from the answer, where they can change it. If they are only a viewer in that workspace, a team admin has to give them edit access first.
- Access changes apply on the next call, with no reconnect. When the user says they changed it, call `workspace-list_workspaces` again and finish the original request.
- If a call is still refused, give the user the `manageUrl` from the error once and do not retry.

## Pick the artifact kind

| What the user has | Create it as |
|---|---|
| Written report, notes, plan, doc | Markdown: `artifact-create(files: {"README.md": "..."}, artifactType: "markdown", name: "...")` |
| A visual or interactive report, dashboard, chart, small app | HTML app: `artifact-create(files: {"index.html": "...", ...}, name: "...")` |
| A website or app the user wants built, with no code yet | Template: `artifact-list_templates`, then `artifact-create_from_template(templateId: "html" or "react", name: "...")`, then edit it |
| Slides or a presentation | Template: `artifact-create_from_template(templateId: "presentation", name: "...")`, then edit it |
| React code written in this chat | `artifact-create(files: {...})` with `package.json`; the framework is detected |

## Create it

- Write all the content first, then make one create call. Each `artifact-create` call makes a new artifact; never call it again to change one.
- `files` maps a path to UTF-8 text. Do not pass `type`; this surface supplies it.
- An app needs `index.html`. A markdown artifact needs at least one `.md` file.
- The whole project must stay under about 100 KB of text, and binary files cannot go in `files`. Inline small images as SVG or data URLs; after creation, `artifact-edit` can `write` a binary file with `encoding: "base64"` up to 256 KB.
- Give it a short, human name (up to 120 characters).
- For a template: read it with `artifact-explore`, then change it with one `artifact-edit` call using the returned `revision` as `baseRevision`.

## Who can see it

- By default the artifact is visible to people with access to its workspace (the General workspace unless the user named another).
- If the user wants anyone with the link to see it (a client, a public post), call `artifact-update_metadata(sessionId, privacy: "public")`. Say that anyone with the link can then view it.
- Publishing is not needed to share. Do not publish unless the user asks for it.

## Reply

Give the `artifactUrl` first, in one line, with the artifact's name. Then offer one next step: share it with someone outside the team, publish it, or continue on it in another agent.

## Failures

Do not show raw error text. Fix the cause and retry once:

- Files rejected: check that every value is text and the total is under about 100 KB. Trim or split large data.
- No workspace to create in, or several: call `workspace-list_workspaces` and pass the `workspaceId` of the General workspace, or the one the user named.
- No access: the error carries a `manageUrl`; give it to the user.
- A response was lost: call `workspace-list_artifacts` before retrying; the first call may have created the artifact.
