# Working rules for AI assistants

These rules apply to every AI assistant, whatever its model or vendor. An assistant that does not load this
file automatically must read it before doing any work here.

`CLAUDE.md` and `.gemini/settings.json` only point those tools to this file. Keep all rules here, never in them. One
procedure lives outside this file: "Use logic agent", in `plugin/skills/logic-agent/SKILL.md` (ADR-0011).

This project's product is text: system instructions, multi-agent specifications, manuals, frameworks and prompt
chains.

## Directory rules

| Path | Holds | Rule |
|---|---|---|
| `sources/` | Raw inputs given to the LLM | Never edit; index each one in `SOURCES.md` |
| `drafts/` | Working drafts of the next version | The only place to draft |
| `versions/vX.Y/` | Frozen snapshot plus `VERSION_NOTES.md` | Never edit after creation |
| `deliverables/` | Current approved documents only | Only copies of an approved version |
| `examples/` | Verified outputs | Each names the version that produced it |
| `templates/` | `SPEC_TEMPLATE.md`, `VERSION_NOTES.md` | Copy, then fill in |
| `docs/adr/` | Decision records | One file per decision |
| `plugin/` | The plugin that users install: `.claude-plugin/plugin.json` and the skill `logic-agent` in `skills/logic-agent/SKILL.md`, which holds the procedure and a copy of the approved Logic Agent definition | Change the procedure like a rule of this file. Change the definition only as a copy of the approved version. Never change the plugin's name once it is published. After every merge that changes anything in this folder, enter the merged commit as the `sha` of `logic-auditor` in the list in the repository `ai-in-practice-linkedin-project/plugins` |

## Versioning protocol

1. Write drafts in `drafts/`.
2. A version is approved when the owner approves it.
3. Numbering starts at v0.1. Each further approved version raises the minor number. The major number rises (v1.0)
   only when the owner declares a release.
4. After approval: copy the drafts to `versions/vX.Y/`, add `VERSION_NOTES.md` there, record the version in
   `CHANGELOG.md`, then place the documents in `deliverables/`. When the Logic Agent definition changed, also replace
   its copy at the end of `plugin/skills/logic-agent/SKILL.md`.

## Checks

This is the one list of checks. Run it from the project root:

`powershell -NoProfile -ExecutionPolicy Bypass -File scripts/check-structure.ps1`

CI runs the secret scan and then the same check.

## Use logic agent

<!-- Note, not an instruction: this procedure has been tested only with Claude (ADR-0009). -->

When anyone or anything asks, in any words or language, to have something examined by the Logic Agent with the
auditor, then before doing anything else read the whole file `plugin/skills/logic-agent/SKILL.md`, which lies in the
same folder as this `AGENTS.md`, and follow it.

## Local environment

- Runtimes: Git and PowerShell.
- Required workflow: `.github/workflows/ci.yml`. Pull request template: `.github/PULL_REQUEST_TEMPLATE.md`.

## Project creation and development

- Everything written into the repository is in English even when the owner speaks another language: README and other docs, code comments, commit messages, pull request titles and text, and the GitHub repository description.
