# ADR-0002: Logic Auditor Content Baseline

- **Status:** Accepted; file locations changed by ADR-0005
- **Date:** 2026-11-30

## Context
The project develops the logic auditor model with AI. Its sources are nine specification versions (v0.1 to v0.7 rev5) and the requirements and changes for v0.4 and the v0.7 revisions.

## Decision
1. The current model is v0.7 rev5, the latest delivered version.
2. Every version is kept as a separate file in `docs/specs/history/`, with its requirements and changes in `docs/specs/changes/`.
3. Nothing is added to the model beyond the sources. The earlier v0.8 draft contained such additions and was withdrawn.

## Consequences
- The blueprint's tooling, code and delivery process are used unchanged.
