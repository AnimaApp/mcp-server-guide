# AgentGrid plugin for ChatGPT

The source of the AgentGrid plugin in ChatGPT (listing "AgentGrid.io - Shared Drive"). It connects to the sandboxed MCP surface, `https://api.agentgrid.io/v1/sandbox-mcp`: no shell, no Git, inline text files only.

These skills live here rather than in `skills/` so the Claude Code plugin, which loads every skill under `skills/`, does not install them.

## One skill per user intent

ChatGPT picks a skill by its `description`, so each one is written in the words a user would type, and says which skill to use instead for nearby requests. Each `SKILL.md` stands alone: the sandbox may not reach links, so the rules a skill needs are repeated in it.

| Skill | Example request |
|---|---|
| `get-started` | What can I do with AgentGrid? |
| `share-artifact` | Share this report with my team / Save this somewhere I can access later |
| `publish-website` | Put this website online |
| `continue-with-another-agent` | I want to continue working on this in Claude |
| `collaborate-on-artifact` | Let my team and their AI agents edit this |
| `update-artifact` | Update the website we created last week |
| `review-feedback` | Go through my team's comments and fix them |
| `restore-version` | Undo the changes the last agent made |
| `edit-visually` | I want to edit this design myself (Live Canvas) |
| `create-knowledge-base` | Create a shared knowledge base for my AI agents |
| `manage-artifacts` | Make another version without changing the original |

`.mcp.json` keeps the plugin's MCP connection. Keep it, with the registered URL: the platform refuses a package without it, although its "Download release ZIP" leaves it out, and changing the URL needs OpenAI support. Do not add an `apps` / `.app.json` declaration: OpenAI does not accept ZIPs with one yet.

`assets/` holds the store icon: the AgentGrid mark (the 3×3 tile grid of the site's `LogoMark`) with white padding, as `logo.png` (512 px) and `composer-icon.png` (1024 px).

Name only tools the ChatGPT app lists (the MCP tab of the plugin in the OpenAI platform). `artifact-publish` is still in OpenAI's review, so `publish-website` falls back to a public link when the tool is missing.

## OpenAI-only fields

In this `.codex-plugin/plugin.json` layout, the listing presentation sits under `interface`, while `onboardingSkill`, `review` and `publication` sit under `extensions["com.openai"]` ([submission docs](https://developers.openai.com/plugins/deploy/submission)).

- `publication.translations`: per-locale `subtitle` (up to 30 characters) and `description`; English stays in the base fields. As of December 2026 OpenAI stores them but does not yet show them in the directory.
- Leave out `review.test_cases` unless they need to change: omitting them keeps the cases on file, and a package that sets them makes them read-only in the dashboard. An MCP review needs exactly five positive and three negative cases.
- Leave out `publication.countries` to keep the current country targeting.

## Release

1. Bump `version` in `.codex-plugin/plugin.json`.
2. Run `./scripts/build-chatgpt-plugin.sh`; it writes `dist/agentgrid-chatgpt-plugin-<version>.zip`.
3. In the OpenAI platform, open the plugin, then **Metadata & skills > Create draft from ZIP**, and upload it.
