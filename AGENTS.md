# Working rules for AI assistants

These rules apply to every AI assistant, whatever its model or vendor. An assistant that does not load this
file automatically must read it before doing any work here.

`CLAUDE.md` and `.gemini/settings.json` only point those tools to this file. Keep all rules here, never in them.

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

## Versioning protocol

1. Write drafts in `drafts/`.
2. A version is approved when the owner approves it.
3. Numbering starts at v0.1. Each further approved version raises the minor number. The major number rises (v1.0)
   only when the owner declares a release.
4. After approval: copy the drafts to `versions/vX.Y/`, add `VERSION_NOTES.md` there, record the version in
   `CHANGELOG.md`, then place the documents in `deliverables/`.

## Checks

This is the one list of checks. Run them from the project root, in this order, and stop at the first failure:

1. `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/check-structure.ps1`
2. Only when `scripts/test_bootstrap_ci.py` is present: `py -3 scripts/test_bootstrap_ci.py` (needs Python 3.11 or
   newer; writes temporary files only in the system temporary folder).

CI runs the secret scan and then the same checks.

## Use logic agent

When the owner tells an assistant "use logic agent" with a task, the assistant does not do the task itself. It runs
the task through the code-based router of the sibling `logic-agent-router` project. If `..\logic-agent-router` is
missing, clone it next to this project: `git clone https://github.com/ai-in-practice-linkedin-project/logic-agent-router.git`;
otherwise run `git pull --ff-only` there first so the newest version runs. The router takes the Logic Agent definition
from `deliverables/` of this project.

Do not write code or clients. Run the protocol of `..\logic-agent-router\src\logic_agent_router\router.py` by hand.
The Designer is the chat session the owner is talking to. The Logic Agent and the Audit Agent are each one separate
Sonnet subagent, started for every call, that receives exactly the text built by the matching function of
`logic_agent_router.prompts` and nothing else. Read every answer with the rules of `logic_agent_router.protocol`
(`parse_message`, `parse_report`, `approves`, `confirms`) and route messages only by `go_signal`, as `router.py` does.
Return the agreed proposal. Without that phrase, never run it.

At the start of every work session in Claude Code, check whether `~/.claude/CLAUDE.md` contains the line
`When the owner says "use logic agent", follow the section "Use logic agent" of <absolute path of this project>\AGENTS.md.`
If it is missing, ask the owner once whether to add it. On yes, append it with the absolute path filled in, so the
phrase works in every project. On no, do not ask again in that session.

## Local environment

- Runtimes: Git, PowerShell and, for the generator or when `scripts/test_bootstrap_ci.py` is present,
  Python 3.11 or newer (`py -3 --version` or `python --version`).
- Missing tools on Windows: `winget install --id=Python.Python.3.11 -e`.
- Required workflow: `.github/workflows/ci.yml`. Pull request template: `.github/PULL_REQUEST_TEMPLATE.md`.

## Project creation and development

- Everything written into the repository is in English even when the owner speaks another language: README and other docs, code comments, commit messages, pull request titles and text, and the GitHub repository description.
