# ADR-0003: Independence from models and vendors

- **Status:** Accepted, amended by ADR-0004 (tool pointer files) and ADR-0007 (one model at this stage, amended by ADR-0009)

## Context
The owner requires the project's rules and tooling to work with any AI model.

## Decision
Working rules live in `AGENTS.md`. The rules and tooling require no particular model, vendor or
vendor tool, and no vendor-specific pointer files are kept. The offline client stays the default.

## Consequences
An assistant that does not load `AGENTS.md` automatically must be asked to read it. Behavior can
differ between models.
