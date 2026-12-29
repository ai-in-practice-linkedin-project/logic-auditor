# ADR-0007: One model at this stage: Claude

- **Status:** Accepted by the owner on 2026-12-25; amends ADR-0003; amended by ADR-0009

## Context
ADR-0003 requires the rules and tooling to work with any AI model. The "Use logic agent" procedure depends on how an
assistant tool starts agents, continues them and shows them to the user. These dependencies may not be universal.

## Decision
The owner gives up global availability at this stage of development. The "Use logic agent" procedure is for one
model only: Claude. Other models and tools are left for later development.

## Consequences
What ADR-0003 says about any AI model does not hold for the "Use logic agent" procedure at this stage. The Logic
Agent definition in `deliverables/` stays independent of models and vendors.
