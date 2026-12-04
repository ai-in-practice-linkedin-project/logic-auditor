# ADR-0003: Code-Based Message Router

- **Status:** Proposed
- **Date:** 2026-12-03

## Context
The logic auditor was run in a three-role protocol (Designer, Logic Agent, Audit Agent) with an LLM assistant relaying messages. The assistant had to be woken every time an agent stopped, which cost tokens. The owner wants messages to travel from the Logic Agent directly to the recipient.

## Decision
1. `src/logic_auditor/router.py` routes messages in code. No model orchestrates.
2. The Logic Agent's definition is `docs/specs/history/logic-auditor-v0.7-rev5-minimized.md`, read from the file and sent unchanged.
3. Every message consists of `PROOF:`, `ACTION:` and `RESULT:` sections.
4. Every message between Designer and Audit Agent goes to the Logic Agent first. `go_signal: TRUE` delivers it unchanged to the recipient. `go_signal: FALSE` returns the report to the sender, who corrects only the flagged fragments and resubmits with k increased by 1.
5. Every new message starts at k = 1, so the freeze rule applies only to corrections after a logic `FAIL`. The owner has not yet confirmed this point.
6. One proposal is handled at a time. Agreement needs all of: the Audit Agent's whole `RESULT` is `APPROVE v<n>` for the current version, that message passes the gate, the Designer's whole `RESULT` is `CONFIRM v<n>`, and that message passes the gate. Any other reply from the Designer is a new version.
7. Routing reads only text. A client returns it in `AnalysisResponse.rationale`; `decision` and `confidence` are ignored, because they do not pass the gate. The contract in `schemas.py` is unchanged.
8. An unreadable verdict or a message without the required structure raises `ProtocolError` and nothing is delivered. The verdict is read only from the report header, before the first `## ` heading.
9. A proposal ends without agreement after `max_k` submissions of one message or after `max_versions` versions (both default to 5).

## Context per model call

| Call | Input |
| :--- | :--- |
| Logic Agent | Definition, k, the statement; for k > 1 also the previous statement and the report on it |
| Correction by a sender | The failed message and the report on it |
| Designer, first proposal | The task |
| Designer, reply to the Audit Agent | The task, the current proposal and the delivered audit message |
| Audit Agent, review | The task, the current proposal and its own previous delivered review |

## Consequences
- No live provider is connected. `Router` takes its three clients as arguments, the tests drive it offline with scripted clients, and `OfflineMockClient` stays the project's default client. Choosing a provider is a separate decision.
- A live adapter belongs in `src/logic_auditor/providers/` and must keep no conversation history, so that each call sees only its input.
- `AnalysisRequest.input_text` allows 10,000 characters. A longer composed input, most likely a k > 1 gate call on long messages, fails validation and stops the run.
- This adds code to the scaffold that ADR-0002 recorded as used unchanged.
