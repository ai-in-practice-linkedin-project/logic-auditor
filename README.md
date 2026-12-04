# logic-auditor

Development of a domain-free logic auditor agent that checks whole AI responses for contradictions, ungrounded claims and execution claims without authorization.

## Product

The product is the logic auditor model itself, a text specification and prompt developed with AI. The current version is [v0.7 rev5](docs/specs/history/logic-auditor-v0.7-rev5-minimized.md).

- [docs/specs](docs/specs/README.md): index of all versions
- `docs/specs/history/`: every specification version
- `docs/specs/changes/`: user requirements and changes, from v0.4 on

No live model provider is connected, so the code in `src/` and its offline tests do not run the auditor. Changes follow `CLAUDE.md`: a branch, the quality gates, a pull request and green CI.

## Message router

`src/logic_auditor/router.py` passes messages between a Designer, a Logic Agent and an Audit
Agent in code, with no model orchestrating. The Logic Agent gets the current specification
unchanged as its definition, and a message reaches its recipient only on `go_signal: TRUE`.
`Router(designer, logic, audit).run(task_id, task)` takes any three clients with the
`AnalysisRequest -> AnalysisResponse` contract. Designer and Audit Agent are positions, not
fixed identities: `designer_brief` and `audit_brief` may cast them differently in every run, or
be left out. The protocol is described in
[ADR-0003](docs/adr/0003-code-based-message-router.md).

## Install a delivered ZIP

Ask an AI assistant with local filesystem and terminal access to follow the ZIP installation
section of `CLAUDE.md` directly from the archive, before extraction. The project is installed
beside the ZIP; after successful verification the original ZIP is moved to the local `release/`
directory. Each project has its own Git repository. The mandatory Environment and GitHub
preflight in `CLAUDE.md` covers missing tools, authentication and the mandatory
Gitleaks CLI history scan before any push. The scanner requires no license key.

## Development

```powershell
uv sync --locked --dev
uv run ruff check .
uv run ruff format --check .
uv run mypy
uv run pytest
uv run python scripts/run_mock_demo.py
```

See `CLAUDE.md` for the rules AI assistants follow in this repository.
