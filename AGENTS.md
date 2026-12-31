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

<!-- Note, not an instruction: this procedure has been tested only with Claude (ADR-0009). -->

When anyone or anything asks, in any words or language, to have something examined by the Logic Agent with the
auditor, the assistant that received the request does not do that work itself. It recognises the request from the
sense of the message, not from a fixed phrase; "use logic agent" and "przedyskutuj z logicznym" are two examples.
The assistant becomes the orchestrator and only orchestrates.

The agents send their messages to each other themselves. The assistant never plays the Logic Agent or the Audit Agent
itself and never invents one.

1. Analyse the split first, whatever was pasted and however: estimate whether a split is needed at all and propose
   it. The proposal always returns to the user, and no agent is started before the answer, unless the user's own
   request already says explicitly whether to split (ADR-0010). The user accepts the proposal or chooses otherwise.
2. Before every run, ask the user which models to use for the Designer, the Logic Agent and the Audit Agent, and
   state in the same question what the defaults would be. In Claude Code the default is the model of the
   conversation.
3. One run is one problem, or one point of a problem that has several points. Work is strictly linear: point after
   point and step after step, never two conversations with one agent at the same time.
4. The Designer, the Logic Agent and the Audit Agent are three separate agents. The orchestrator starts each of them
   itself, at the first level, so that the application shows each of them to the user, and keeps it for the whole
   run: every later call continues that same agent, never a new one. Each point of a problem gets its own agents.
5. The orchestrator puts the Logic Agent definition from `deliverables/` of this project, unchanged, at the start of
   the Logic Agent's instruction; the path of messages below follows it. The Designer and the Audit Agent get no
   rules of their own, only the task and that path. Each of the three is told how to address the others and the
   orchestrator (in Claude Code: `SendMessage`). After that the orchestrator carries no message, judges nothing and
   waits for the result.
6. The path of messages:
   - Every message between the Designer and the Audit Agent goes to the Logic Agent first, the approval and the
     confirmation included.
   - A message has the sections `PROOF`, `ACTION` and `RESULT`; an approval adds `JUSTIFICATION`, what was examined
     and found. A message without its sections goes back to its sender.
   - On `PASS` the Logic Agent sends the message, unchanged, with its report to the addressee, who analyses the report
     as well as the message.
   - On `FAIL` it returns the report to the sender, who corrects only the flagged fragments, adds nothing and sends
     the message again.
   - The Designer sends proposal v1. The Audit Agent answers with findings or with `APPROVE v<n>`. The Designer
     answers findings with the next version, and an approval with `CONFIRM v<n>` or with the next version.
   - `k` counts the attempts on one judged message: it starts at 1 for every new message and grows by 1 only when a
     message is sent again after a `FAIL`; whatever answers a `FAIL` report is that re-send. The Logic Agent keeps
     `k`. There is no limit on `k` or on versions.
7. No agent starts an agent or a helper of its own. Only the orchestrator creates the structure: an agent that needs
   a helper writes to the orchestrator, which starts the helper itself and gives the agent its id. The agent then
   talks to its helper directly. Messages do not travel as files.
8. The result is only the version that the Audit Agent approved and the Designer confirmed, both with a `PASS` of
   the Logic Agent. The Logic Agent sends it to the orchestrator, which returns it unchanged.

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
