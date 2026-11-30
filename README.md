# logic-auditor

Development of a domain-free logic auditor agent that checks whole AI responses for contradictions, ungrounded claims and execution claims without authorization.

## Product

The logic auditor model: current version, history, and requirements and changes per version are in [docs/specs](docs/specs/README.md).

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
