# Logic Auditor specifications

- [logic-auditor-spec.md](logic-auditor-spec.md): the working specification (v0.8 draft), synthesized from the versions below. Develop against this file.
- [history/](history/): English translations of the nine source versions, kept as received. Do not edit them; a new version gets a new file.

The sources were Polish Markdown files delivered in one archive. Field names, verdicts and category codes were already English and are unchanged; section titles and placeholder texts inside the prompts were translated. Versions v0.5 and v0.6 were not in the archive.

## How the versions differ

Versions v0.1 to v0.4 are specifications. The v0.7 revisions are agent prompts with a Markdown report format.

| Version | Form | Verdicts | Main idea |
| :--- | :--- | :--- | :--- |
| [v0.1](history/logic-auditor-v0.1.md) | Module specification | PASS, FAIL, AMBIGUOUS | Extractor, rule engine or Z3, and an NLI classifier. Findings carry a severity. |
| [v0.2](history/logic-auditor-v0.2.md) | Module specification | PASS, FAIL, AMBIGUOUS | Drops NLI and Z3. Extraction runs twice, rules are plain `if` statements. Adds error completeness and a correction loop that cannot end silently. |
| [v0.3](history/logic-auditor-v0.3.md) | Specification, extractor prompt, test protocol | PASS, REVISE, FAIL, AMBIGUOUS | Audits a round trip between agents. Adds `go_authorized`, `go_signal`, exact quotes and a frozen test protocol. |
| [v0.4](history/logic-auditor-v0.4-draft-4-states.md) | Draft specification | PASS, REVISE, FAIL, AMBIGUOUS | Sets verdict priority, separates authorization from the verdict, defines redundant questions and sycophancy, adds the content freeze. |
| [v0.7 rev1](history/logic-auditor-v0.7-rev1-materiality-4-states.md) | Agent prompt | PASS, REVISE, FAIL, AMBIGUOUS | One report for the whole statement. Adds project materiality and a section for cut-off threads. |
| [v0.7 rev2](history/logic-auditor-v0.7-rev2-materiality-binary.md) | Agent prompt | PASS, FAIL | rev1 with a binary verdict. |
| [v0.7 rev3](history/logic-auditor-v0.7-rev3-no-cutting.md) | Agent prompt | PASS, FAIL | Removes materiality and cut-off threads. |
| [v0.7 rev4](history/logic-auditor-v0.7-rev4-no-intermediate-states.md) | Agent prompt | PASS, FAIL | Shortens three instructions of rev3. Same rules. |
| [v0.7 rev5](history/logic-auditor-v0.7-rev5-minimized.md) | Agent prompt | PASS, FAIL | Minimal form of rev4. Shortest and latest by version number. |

The archive timestamps do not order the revisions: v0.4 and every v0.7 file share one timestamp. "Latest" is therefore taken from the version and revision numbers.

## Conflicts and how the v0.8 draft resolves them

| Topic | Conflict | v0.8 draft |
| :--- | :--- | :--- |
| Verdicts | Three (v0.1, v0.2), four (v0.3, v0.4, rev1) or two (rev2 to rev5) | Two: `PASS`, `FAIL` |
| Unauthorized execution claim | `REVISE` (v0.3) or `FAIL` (v0.4) | `FAIL` |
| Extraction discrepancy | `AMBIGUOUS` (v0.2, v0.3, rev1) or `FAIL` (rev2 to rev5) | `FAIL`, recorded as an extraction note and never as an author error |
| Meaning of `PASS` | `go_signal: TRUE` follows `PASS` (rev2 to rev5), but `PASS` does not authorize execution (v0.4) | Both: `go_signal` follows the verdict, and execution also needs `go_authorized` |
| Final questions | No final questions (rev5) or only redundant ones are errors (v0.3, v0.4, rev1 to rev4) | Only redundant ones are errors |
| Scope | One specific project (rev1, rev2) or domain-free (v0.3, v0.4; rev3 to rev5 name no project) | Domain-free, no materiality filter |
| Freeze violation category | `UNGROUNDED_CLAIM` or `CONTRADICTION` (rev1, rev2), unspecified (v0.4, rev3 to rev5) | `OTHER` |
| NLI and Z3 | Used (v0.1) or not (v0.2; not mentioned later) | Not used |
| Incomplete next step | `FAIL` or `REVISE` (v0.3) | `FAIL` with `MISSING_NEXT_STEP` |
