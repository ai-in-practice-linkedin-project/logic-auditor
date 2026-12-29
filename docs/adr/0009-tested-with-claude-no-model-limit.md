# ADR-0009: No model limit in the rule; the procedure has been tested only with Claude

- **Status:** Accepted by the owner on 2026-12-29; amends ADR-0007

## Context
The "Use logic agent" section began with the sentence that the procedure is, at this stage, for one model only:
Claude, in Claude Code (ADR-0007).

## Decision
The sentence is removed. A comment in its place says that the procedure has been tested only with Claude. It is a note,
not an instruction. The README says the same.

## Reason
The sentence told the model to do nothing. What is worth keeping is the fact of where the procedure has been tested.

## Consequences
The rule no longer limits which model may run the procedure. Nothing is promised about a model other than Claude,
because none has been tested.
