---
name: create-knowledge-base
description: "Create a shared knowledge base (a second brain) on AgentGrid that a team and all its AI agents read and add to: project context, decisions, notes, guides. Use for \"Create a shared knowledge base for my AI agents\", \"Set up a second brain for my team\", \"Save this project context so Claude and ChatGPT both know it\", \"Give my agent the context of this project\", \"Add this to our knowledge base\"."
---

# Shared knowledge base

A knowledge artifact is a set of linked documents that every connected agent can read before it works and update as it learns. It keeps ChatGPT, Claude, Cursor and Codex working from the same context.

## Create one

1. Call `artifact-create_knowledge(name: "<team or project> knowledge base")`. Pass only `name`, and `workspaceId` if the user named a workspace. Do not pass files, a framework or an artifact type: the template supplies them.
2. Read the template's structure with `artifact-explore(sessionId, action: "tree")`, then read its main files.
3. Fill it from this conversation: what the project is, its goals, key decisions, people, and open questions. Follow the template's structure instead of inventing a new one. Apply it with one `artifact-edit`, passing the `revision` from the create call as `baseRevision`.
4. Give the user `artifactUrl`.

## Load context from it

When the user asks an agent to use the project's context, find the knowledge artifact with `workspace-list_artifacts` (or its link), read the relevant documents with `artifact-explore`, and work from them. Cite which document a fact came from.

## Add to it

Read the document first, then change it with `artifact-edit`. Prefer adding to the right existing document over creating a new one. Keep each fact in one place.

## Reply

Give `artifactUrl` and one line on what is in it. Offer one next step: connect another agent to it (see continue-with-another-agent).

## Failures

Do not show raw error text. If there are several workspaces you can write in, call `workspace-list_workspaces` and use General unless the user named another. If the error carries a `manageUrl`, give it to the user.
