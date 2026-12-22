---
name: collaborate-on-artifact
description: "Set up an AgentGrid artifact so teammates and their AI agents can work on it together: put it in the right team workspace, decide who can see it, and invite comments. Use for \"Let my team and their AI agents edit this\", \"Put this in our team workspace\", \"Who can see this?\", \"Make this private\", \"Ask the team for feedback on this\". Not for acting on comments already left (use review-feedback)."
---

# Collaborate with people and agents

An AgentGrid artifact lives in one workspace of the user's team. Everyone with access to that workspace, and every agent they connect, works on the same copy with full version history.

## Put it where the team works

1. If the work is not on AgentGrid yet, save it first as in share-artifact.
2. Call `workspace-list_workspaces` to see the workspaces and what you may do in each (`read`, `write`, `share`, `publish`). Every team has a General workspace.
3. If the user names another workspace, move the artifact there: `workspace-move_artifact(sessionId, workspaceId)`. A move keeps the URL, history and live site, but changes who can reach it: say who will gain or lose access before you move something the user did not ask to move.

## Decide who can see it

- `artifact-update_metadata(sessionId, privacy: "private")`: only the artifact's team.
- `artifact-update_metadata(sessionId, privacy: "public")`: anyone with the link can view. Editing still needs access to the workspace.
- Changing visibility needs the `share` capability in that workspace.

Inviting specific people to the team happens in AgentGrid, not in this chat. Give the user `artifactUrl` and say they can invite people and agents from **Share** on the artifact's page.

## Invite feedback

Give the user `artifactUrl` and tell them teammates can leave comments on the artifact. Agents read those comments with `review-list`, and can fix them later with the review-feedback skill.

## Reply

One line with what changed (where it lives, who can see it) and the `artifactUrl`. Then offer one next step: continue on it in another agent, or go through the team's comments once they arrive.

## Failures

Do not show raw error text. If you lack `write` or `share` where you need it, say which workspace and that the user can change it in AgentGrid. If the error carries a `manageUrl`, give it to the user.
