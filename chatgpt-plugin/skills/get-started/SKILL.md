---
name: get-started
description: "Introduce AgentGrid and get a new user to a first shareable result in under a minute. Use when the user asks what AgentGrid is, what it can do, how to start, or connects AgentGrid without a specific task (\"What can I do with AgentGrid?\", \"How does AgentGrid work?\", \"Show me an example\"). Not for a user who already named a task such as sharing, publishing or editing: run that skill directly."
---

# Get started with AgentGrid

AgentGrid is a shared space where people and AI agents keep working on the same reports, documents, slides, apps and websites. Everything saved there gets a link, version history and comments, and can be picked up again from ChatGPT, Claude, Cursor or Codex.

## Right after installation

This skill also runs as the plugin's setup, right after the user installs AgentGrid. Greet them in one sentence, then go straight to the outcome choice below. If the conversation already holds something they made, offer to save and share it first.

## When the user already has a task

Skip this introduction. Do the task with the matching skill, then mention one next step at the end.

## When the user asks what AgentGrid can do

Answer in two or three sentences, then offer these outcomes and let the user pick one:

1. Share something I created in ChatGPT
2. Publish a website or app
3. Continue working on it with another AI agent
4. Create a shared workspace or knowledge base for my team
5. Try an example

If something shareable is already in this conversation (a report, a table, code, a page), offer to save it first: "Want me to put this on AgentGrid so you can share it?"

## Try an example

Make the first result quick and visual:

1. Call `artifact-list_templates`, pick `html`, and create it with `artifact-create_from_template(templateId: "html", name: "<short name>")`.
2. Read the template with `artifact-explore` (`action: "tree"`, then `action: "read"`), and turn it into a one-page site about the user's topic, or a "My first AgentGrid page" if they gave none. Apply it with one `artifact-edit` call, passing the `revision` from the create call as `baseRevision`.
3. Give the user `artifactUrl` and say that people with access to their workspace can open it.

## After the first result

Suggest one next step, not a list:

| They just | Suggest |
|---|---|
| Created a document or report | Share it with the team |
| Created an app or site | Publish it online |
| Shared something | Collect comments on it |
| Received comments | Apply the suggested changes |
| Updated something | Look at its version history |
| Created a knowledge base | Connect another agent to it |

## Failures

If a call fails, fix the cause and retry once. Do not show raw error text. If the user has no access to a workspace, the error carries a `manageUrl`: give it to the user and say they can grant access there.
