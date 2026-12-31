# logic-auditor

## Project overview

Development of a domain-free logic auditor agent that checks whole AI responses for contradictions, ungrounded
claims and execution claims without authorization. The product is a text specification and prompt. The current
version is [v0.7 rev5](deliverables/logic-auditor-v0.7-rev5-minimized.md).

## Target LLM compatibility

The Logic Agent definition depends on no particular model or vendor. The procedure that runs it
([SKILL.md](plugin/skills/logic-agent/SKILL.md)) has been tested only with Claude (ADR-0009). No model tests of the definition are
recorded: add tested models to each new `VERSION_NOTES.md` and summarize them here.

What the rules of the procedure mean:

- The procedure is an examination carried out with the Logic Agent and the Audit Agent. The agents send their
  messages to each other themselves.
- The chat has no right to invent its own imaginary Logic Agent or Audit Agent.
- "Tested only with Claude" means that for now the work concentrates on the models of Anthropic, in other words on use
  in the Claude application.

## Installation

Status on 2026-12-31: installing from the list has been tried in Claude Code and succeeded. The Claude app, chat,
Cowork and an update have not been tried yet.

The procedure is a plugin with one skill, installed from GitHub through the shared list `ai-in-practice`, which is in
the repository `ai-in-practice-linkedin-project/plugins`. Choose one way, not both:

- **Claude app or claude.ai:** Plugins, Add, Add marketplace, enter `ai-in-practice-linkedin-project/plugins`, open
  `logic-auditor` and add it. Recommended: the skill then loads in chat, in Cowork and in Claude Code signed in to the
  same account. On Team and Enterprise plans the owner of the organization may have to allow it. After a new version
  select "Check for updates" at the list and then update the plugin; do not rely on "Sync automatically" alone.
- **Claude Code only, version 2.1.275 or newer:**
  `/plugin install logic-auditor --marketplace ai-in-practice-linkedin-project/plugins`. In an older version:
  `/plugin marketplace add ai-in-practice-linkedin-project/plugins`, then `/plugin install logic-auditor@ai-in-practice`.
  Update with `claude plugin update logic-auditor@ai-in-practice`. This way the plugin is not in chat or in Cowork.

Then ask in your own words, for example "examine this with the logic agent and the auditor". If the skill does not
start, run `/logic-auditor:logic-agent` in Claude Code, or choose it from the `/` menu in a chat.

Two limits:

1. A loaded skill does not mean that agents run. Agents that are started and message each other directly are confirmed
   only in Claude Code. In an ordinary chat an examination is not expected to work; in Cowork, and in the conversation
   that combines chat and Cowork, it is not known. Where the tools are missing, the skill says that nothing has been
   examined.
2. The skill is an instruction, not a block. It lowers the risk of invented agents but does not rule it out.

## Usage guide

Use the current specification from [deliverables/](deliverables/logic-auditor-v0.7-rev5-minimized.md). To develop it, draft in `drafts/`; after
your approval freeze the version in `versions/`, update `CHANGELOG.md` and replace the copies in `deliverables/` and at the end of
[SKILL.md](plugin/skills/logic-agent/SKILL.md).
Earlier versions are listed in [versions/](versions/README.md).

## Supported assistants

The rules are in `AGENTS.md`. Codex reads it directly; `CLAUDE.md` imports it for Claude Code and
`.gemini/settings.json` points Gemini CLI to it. With any other assistant, ask it to read `AGENTS.md` first.

## Development

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/check-structure.ps1
```

See `AGENTS.md` for the rules AI assistants follow in this repository.

## Directory map

```text
.gemini/          points Gemini CLI to AGENTS.md
.github/          CI (secret scan, checks) and pull request template
docs/adr/         decision records
templates/        SPEC_TEMPLATE.md, VERSION_NOTES.md
sources/          raw inputs, never edited
drafts/           working drafts of the next version
versions/         frozen versions with notes
deliverables/     the current approved specification
examples/         verified outputs
scripts/          check-structure.ps1
plugin/           the plugin users install: plugin.json and the skill logic-agent
AGENTS.md  CLAUDE.md  README.md  CHANGELOG.md  SOURCES.md  LICENSE  TEMPLATE_VERSION
```
