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

At this stage of development this procedure is for one model only: Claude, in Claude Code (ADR-0007).

When anyone or anything asks, in any words or language, to have something examined by the Logic Agent with the
auditor, the assistant that received the request does not do that work itself. It recognises the request from the
sense of the message, not from a fixed phrase; "use logic agent" and "przedyskutuj z logicznym" are two examples.
The assistant becomes the orchestrator and only orchestrates.

The run goes only through the code-based router of the sibling `logic-agent-router` project, never by hand. If
`..\logic-agent-router` is missing, clone it next to this project:
`git clone https://github.com/ai-in-practice-linkedin-project/logic-agent-router.git`; otherwise run
`git pull --ff-only` there first so the newest version runs. The router takes the Logic Agent definition from
`deliverables/` of this project.

1. Analyse the split first, whatever was pasted and however: estimate whether a split is needed at all and propose
   it. The proposal returns to the user unless instructions say otherwise. The user accepts it or chooses otherwise.
2. A run is the whole task: from the request to the end of the conversation in that chat (ADR-0008). At its start,
   once, ask the user one question: the split of step 1, which models to use for the Designer, the Logic Agent and
   the Audit Agent, and whether to look for sources of knowledge on the web. State in the same question what the
   defaults would be: in Claude Code the model of the conversation for all three agents, and sources: yes. What the
   user chooses stays for the whole run, the agents included, unless the user orders a change; a change is a new
   run. Ask nothing more during the run.
3. Work is strictly linear: point after point and step after step, never two conversations with one agent at the
   same time. The points of the task, and every later problem of the same conversation, are points of the one run.
4. The Designer, the Logic Agent and the Audit Agent are three separate agents. The orchestrator starts each of them
   itself, at the first level, so that the application shows each of them to the user, and keeps it for the whole
   run, through all its points: every later call continues that same agent, never a new one.
5. With sources, every point begins with the Searcher (ADR-0009): a fourth agent, which the orchestrator starts and
   keeps like the others, on the model and with the effort that the router names: Haiku, medium. It searches the
   web and answers with a list of sources. The router gives that list once to the Designer and once to the Audit
   Agent. An agent that wants to read a source opens it itself; the application asks the user for permission.
6. The router is a fixed script. It carries the run with its commands `start`, `step` and `next`, described in the
   README of `logic-agent-router`: it builds every text, reads every verdict, counts attempts and versions and ends
   every point. `start` takes the question of step 2 and the user's answer to it; `next` gives the following point
   after an agreement. The orchestrator only delivers: the text built by the router, exactly and with nothing else,
   to the agent the router names, and that agent's answer, unchanged, back to the router. It writes nothing, counts
   nothing and judges nothing. Messages do not travel as files: the orchestrator takes the text from the command's
   output and gives the agent's answer on the command's standard input, and only the router script writes files.
7. No agent starts an agent or a helper of its own. Only the orchestrator creates the structure: an agent that needs
   a helper writes to the orchestrator, which starts the helper itself and gives the agent its id. The agent then
   talks to its helper directly, not through the router.
8. The result of a point is only what the router gives after APPROVE and CONFIRM, each with a PASS of the Logic
   Agent. Return it unchanged.

At the start of every work session in Claude Code, check whether `~/.claude/CLAUDE.md` contains the line
`When anyone asks, in any words or language, to have something examined by the Logic Agent with the auditor, follow the section "Use logic agent" of <absolute path of this project>\AGENTS.md.`
If it is missing, ask the owner once whether to add it. On yes, write it with the absolute path filled in, in place
of an earlier line that points to this section, so the request is recognised in every project. On no, do not ask
again in that session.

## Local environment

- Runtimes: Git, PowerShell and, for the generator or when `scripts/test_bootstrap_ci.py` is present,
  Python 3.11 or newer (`py -3 --version` or `python --version`).
- Missing tools on Windows: `winget install --id=Python.Python.3.11 -e`.
- Required workflow: `.github/workflows/ci.yml`. Pull request template: `.github/PULL_REQUEST_TEMPLATE.md`.

## Project creation and development

- Everything written into the repository is in English even when the owner speaks another language: README and other docs, code comments, commit messages, pull request titles and text, and the GitHub repository description.
