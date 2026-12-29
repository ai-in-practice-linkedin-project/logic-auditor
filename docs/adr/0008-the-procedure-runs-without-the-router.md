# ADR-0008: The Logic Agent procedure runs without the router

- **Status:** Accepted by the owner on 2026-12-29; replaces the router rule in the "Use logic agent" section

## Context
Since 2026-12-25 a run went only through the script of the sibling project `logic-agent-router`, and the chat carried
every message between the script and the agents.

## Decision
The router is not used and its project is archived. The Designer, the Logic Agent and the Audit Agent send their
messages to each other. The orchestrator starts them and returns the result.

## Reason
The router saves no tokens: the agents receive and send their data with or without it. In a chat it only added a
courier that typed every message again. The owner calls building it a strategic mistake.

Rules that the script used to carry are now in the section itself, for these reasons:
- The approval passes the Logic Agent like every other message: an approval can be illogical too. The script let it
  go past; the owner calls that a wrong decision.
- A passed message carries the report and the addressee analyses it: an agent that is told nothing after a pass has
  nothing to learn from.
- An approval carries a justification: a bare "OK" shows nothing was examined.
- No limit on `k` or on versions. The owner's reason: LLMs are built so that, when certain rules are kept, and the
  owner keeps them, they always work towards the correct solution. What is needed is an almost perfect solution,
  not a limit.
- `k` is defined here because the Logic Agent definition says what applies when `k` is above 1, not what `k` counts
  or when it restarts. It counts corrections of one message, not messages.

## Consequences
The order of messages and `k` are kept by the agents following the text, with no program. The owner's judgement: an
agent is so strongly driven to converse and to act logically that it has to answer.

The project keeps no register of runs or of conversations, because the application has the conversations. The owner
made this a strategic decision on 2026-12-29.
