# ADR-0010: The split proposal always returns to the user

- **Status:** Accepted by the owner on 2026-12-31

## Context
Point 1 of the "Use logic agent" section said that the split proposal returns to the user unless instructions say
otherwise. An orchestrator took the order to carry out a task exactly, which said nothing about a split, for such an
instruction: it decided against a split itself and started the agents without waiting.

## Decision
The proposal always returns to the user, and no agent is started before the answer. The only exception is a request
that already says explicitly whether to split.

## Reason
"Unless instructions say otherwise" left the orchestrator to judge what counts as such an instruction, and it judged
wrongly. The split is the user's decision.

## Consequences
A general order to carry out a task does not answer the question about the split.
