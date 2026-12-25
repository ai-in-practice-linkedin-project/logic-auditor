# ADR-0008: A run of the Logic Agent procedure is the whole task

- **Status:** Accepted by the owner on 2026-12-25

## Context
The "Use logic agent" procedure told the assistant to ask about the models "before every run" and said that one
run is one problem or one point of a problem, with its own agents for every point. It did not say what a run is
for the user, who asks once to have a subject examined and expects one piece of work with one question at its
beginning.

## Decision
Decisions of the owner.

1. A run is the whole task: from the sentence that asks for the examination with the Logic Agent to the end of the
   conversation in that chat.
2. What is chosen at the start of the run stays. The agent that is the Designer stays the Designer, in the setting
   chosen at the start, unless the user orders a change.
3. The user is asked once, at the start of the run: the split, the models and the sources (ADR-0009).

## Consequences
The points of a task, and every later problem of the same conversation, are points of one run with the same
agents. The sentence that gave every point its own agents is removed from the procedure. The procedure applies the
owner's words about the Designer to every position. A change that the user orders is a new run. The router carries
this with its command `next`; its side is recorded in ADR-0015 of `logic-agent-router`.
