# Changelog

## Leftovers of the code template removed (no new specification version)

### Version delta
- The command for generator tests is removed from `AGENTS.md` and from CI, together with the need for Python.
- `scripts/check-structure.ps1` no longer looks for a project generator, for `.env.example` or for ADR-0001.
- `.env.example` is removed, with the ignore rules for Python caches and for ZIP archives.

### Architectural rationale
The product is text. Nothing in the project runs Python, reads a `.env` file or builds an archive.

### Resolved issues
The rules and the checks named files that the project does not have.

## Procedure delivered as a plugin (no new specification version)

### Version delta
- `plugin/` holds the plugin `logic-auditor` with the skill `logic-agent`: the "Use logic agent" procedure and a copy
  of the approved Logic Agent definition. The section in `AGENTS.md` only points to it (ADR-0011).
- The procedure has four additions: a check of the tools before anything else, the exception for a chat, what the
  agents are told about waiting, and that a report of waiting is not a message. The definition is unchanged.
- The check at the start of a session for a line in `~/.claude/CLAUDE.md` is removed.
- `scripts/check-structure.ps1` also checks the two plugin files and that both copies of the definition are identical.

### Architectural rationale
Anyone can install the procedure from GitHub, through one list shared by the owner's projects, without a path of one
computer and without hooks.

### Resolved issues
The procedure could be used in other projects only on a computer whose settings held the path of this project.

## Repository restructure (no new specification version)

### Version delta
Rebuilt on AI Chat Blueprint 0.4.0: specification versions moved to `versions/`, the current one
copied to `deliverables/`, and the unused offline code scaffold removed. The specification texts are unchanged
apart from relative links.

- The copy of the shared Git procedure, the GitHub agent, `orchestrator.lock` and the sync script are removed:
  this project holds no Git or GitHub rules (ADR-0006).

### Architectural rationale
The product is text, so the text blueprint fits it better than the code blueprint.

### Resolved issues
The repository carried code that did not run the auditor.

## Specification versions

See [versions/README.md](versions/README.md). The current version is v0.7 rev5.
