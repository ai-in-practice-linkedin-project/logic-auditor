# ADR-0005: Move to the text project blueprint

- **Status:** Accepted

## Context
The product of this project is the logic auditor specification. The code scaffold inherited from the
code blueprint did not run the auditor.

## Decision
Use the AI Chat Blueprint 0.4.0 structure. Versions live in `versions/`, the current one is copied to
`deliverables/`. The scaffold in `src/`, `tests/` and `evals/` is removed; Git history keeps it. CI runs the secret
scan and the structure check.

## Consequences
ADR-0001 no longer applies. Paths named in ADR-0002 are now folders under `versions/`. The checks
confirm structure and secrets, not the quality of the specification.
