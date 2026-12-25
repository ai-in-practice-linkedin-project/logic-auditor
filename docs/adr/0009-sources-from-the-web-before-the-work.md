# ADR-0009: Sources from the web before the work; the Searcher

- **Status:** Accepted by the owner on 2026-12-25

## Context
The Audit Agent approved or objected from what its model knew. The owner holds that every auditor, a human one
too, gets acquainted with the publicly available knowledge on a subject before talking about it. The procedure
said nothing about it.

## Decision
Decisions of the owner. Each has its reason.

1. At the start of a run the user is asked, in the one question of the start, whether sources of knowledge are to
   be looked for on the web. The default is yes.
   **Why:** a search costs time and tokens, and not every task needs one, so the user decides. The default is yes
   because an auditor gets acquainted with what is publicly known before talking about a subject (decision 2).
2. With yes, the work begins with a separate agent, the Searcher, which searches the web and gives the links with
   a short description of each source.
   **Why:** every auditor, a human one too, gets acquainted with the publicly available knowledge on a subject
   before talking about it. A separate agent does the searching so that the Designer and the Audit Agent do not
   spend their own budget on it.
3. The Searcher's model is Haiku and its effort is medium. Both are fixed, and the user is not asked for them.
   **Why:** finding links and describing them is simple work in volume, which the smallest and cheapest model is
   for. Anthropic's guide for that model says that at low effort it is more likely to skip a search or to stop
   early and that medium is the level to start from. Both are fixed so that the start needs no further question.
4. The Designer and the Audit Agent get acquainted with the list first. During the work, when their statement
   touches a topic that the sources cover, they read the source in depth and propose the best standard.
   **Why:** a page read in full by every agent is paid for whether it is used or not. A list of links with short
   descriptions is light, and a page is loaded when the work needs it.
5. An agent may open a page itself when the human allows it.
   **Why:** opening a page reaches outside the project, and what stands on it is someone else's text. Whether an
   agent may reach for it is for the human to decide.

## Consequences
The procedure has a fourth agent, which the orchestrator starts and keeps like the other three. It is not a helper
of an agent in the sense of the procedure: the router names its step, its model and its effort, and builds its
text. The Logic Agent does not get the list, and its definition in `deliverables/` does not change. The reasons for
the model and the effort, and the router's side, are recorded in ADR-0016 of `logic-agent-router`.
