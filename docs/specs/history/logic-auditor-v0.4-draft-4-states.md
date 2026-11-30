# Logic Auditor v0.4 (draft specification — 4 decision states)

## 1. Scope and general rules
- The auditor assesses the whole indicated input material at once and returns one collective report.
- It works domain-free: it is not tied to a specific project and does not assume that external tools are available.
- It does not add facts from outside the input and does not treat a lack of evidence as an automatic falsehood.

## 2. Verdicts and decision rules
- Allowed verdicts: `PASS`, `REVISE`, `FAIL`, `AMBIGUOUS`.
- Priority of resolution when several rules are violated at once:
  1. `FAIL` — a hard contradiction with the input/rules, a forbidden declaration of execution without authorization, or a violation of the content freeze in iteration `k > 1`.
  2. `AMBIGUOUS` — ambiguity of the input/extraction that requires verification before a binding assessment.
  3. `REVISE` — the content must be corrected, with no grounds for `FAIL` or `AMBIGUOUS`.
  4. `PASS` — no violations.
- All detected violations are reported in a single run.

## 3. Authorization versus the audit result
- `go_authorized` means the granted permission/consent to carry out an action (from the input/context), `go_signal` means the gate signal after the audit, and `verdict` is the result of the logical assessment.
- `verdict: PASS` does not by itself grant permission to carry out an action (`go_authorized` remains independent of the audit result alone).

## 4. Declaration versus evidence
- A declaration in the text (e.g. an announcement or a description of execution) is only a record in the text, not proof that it is true.
- A lack of evidence does not automatically mean that the declaration is false.
- Indicating a next step is not in itself proof that the blocker has been removed; required design decisions must be reported instead of changing the auditor's scope on one's own.

## 5. Redundant questions and yes-saying (sycophancy)
- A question is redundant only when the answer follows unambiguously from the available data or the applicable rules. Questions about missing data, permissions, authorization or open requirements are not redundant.
- Yes-saying (`sycophancy`) is assessed on the basis of a demonstrated contradiction with the data or an unjustified change of position — ordinary agreement of positions is not yes-saying.

## 6. Content freeze (iteration `k > 1`)
- In correction iterations (`k > 1`) only the fragments indicated for correction may be modified; the rest of the content remains unchanged, and new threads/content must not be added.
