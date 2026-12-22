# Changelog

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
