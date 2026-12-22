# logic-auditor

## Project overview

Development of a domain-free logic auditor agent that checks whole AI responses for contradictions, ungrounded
claims and execution claims without authorization. The product is a text specification and prompt. The current
version is [v0.7 rev5](deliverables/logic-auditor-v0.7-rev5-minimized.md).

## Target LLM compatibility

The project depends on no particular model or vendor. No model tests are recorded: add tested models to each new
`VERSION_NOTES.md` and summarize them here.

## Usage guide

Use the current specification from [deliverables/](deliverables/logic-auditor-v0.7-rev5-minimized.md). To develop it, draft in `drafts/`; after
your approval freeze the version in `versions/`, update `CHANGELOG.md` and replace the copy in `deliverables/`.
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
release/          archive of an installed ZIP, ignored by Git
AGENTS.md  CLAUDE.md  README.md  CHANGELOG.md  SOURCES.md  LICENSE  TEMPLATE_VERSION
```
