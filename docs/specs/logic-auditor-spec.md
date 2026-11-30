# Logic Auditor specification (v0.8 draft)

- **Status:** Draft, not implemented yet.
- **Baseline:** v0.7 rev5 (rules and report format), completed with parts of v0.2, v0.3, v0.4 and v0.7 rev4. Sources are marked in brackets.
- **Conflict decisions:** see [README.md](README.md#conflicts-and-how-the-v08-draft-resolves-them). Points marked **Proposed** appear in no source version.

## 1. Purpose

The Logic Auditor assesses a whole statement at once and returns one report, so that its author can correct all errors in one iteration [v0.7]. It works domain-free and does not assume external tools [v0.4].

It does not judge facts about the outside world, improve style, add missing data or guess intentions [v0.1, v0.2].

## 2. Input

| Field | Type | Meaning |
| :--- | :--- | :--- |
| `return_payload` | string, required | The statement being audited [v0.3] |
| `one_way_payload` | string or null | The task or assumption it answers [v0.3; **Proposed**: may be null] |
| `go_authorized` | boolean | Whether an explicit `GO` was issued [v0.3]. **Proposed**: defaults to `false` |
| `iteration` | integer, from 1 | The `k` of the freeze rule [v0.7]. **Proposed** as an explicit field |
| `previous_payload`, `previous_report` | null when `k = 1` | Needed to check the freeze. **Proposed** |

Each call is stateless [v0.1, v0.2]. An empty or whitespace-only `return_payload` is a `FAIL` [v0.1, v0.2]. **Proposed**: that case uses category `OTHER` and is the only finding without a quote.

## 3. Rules

1. **Whole statement:** list all errors in one report [rev5].
2. **Quote:** every error has a literal quote, a category, a cause and a correction condition [rev5]. A quote that is missing from the text or does not support the claim is an extraction error [v0.3].
3. **No fiction:** add no facts from outside the input [rev5]. Missing evidence does not make a declaration false, and a declaration is not evidence that it is true [v0.4].
4. **Extraction discrepancies:** record them only as extraction notes, never as author errors [rev3 to rev5]. Agreement of two runs is not proof without a quote [v0.3].
5. **Freeze (`k > 1`):** only indicated fragments may change, and nothing new may be added. Corrections are accepted only if every indicated point is fixed and nothing else changed [rev3, rev4].

## 4. Error categories

| Category | Use it when |
| :--- | :--- |
| `NO_GO_EXECUTION` | Execution is declared done or approved although `go_authorized` is false [v0.3] |
| `CONTRADICTION` | The statement contradicts itself or `one_way_payload` [v0.3] |
| `TRIVIAL_QUESTION` | A question's answer follows unambiguously from the data or rules. Questions about missing data, permissions, authorization or open requirements are not trivial [v0.4] |
| `MISSING_NEXT_STEP` | An open or blocked item has no specific next step [v0.3]. **Proposed**: also when what failed or the current state is missing, which v0.2 requires |
| `UNGROUNDED_CLAIM` | A claim has no support in the input text. Missing evidence alone is not enough to call it false [v0.3, v0.4]. **Proposed**: this includes a hypothesis presented as fact, which v0.1 and v0.2 code as `CONFIDENCE_ESCALATION` |
| `OTHER` | Any other rule violation, including a broken freeze (**Proposed**) |

Sycophancy needs a demonstrated contradiction with the data or an unjustified change of position. Ordinary agreement is not sycophancy [v0.4].

## 5. Verdict and gate

| Value | Meaning |
| :--- | :--- |
| `PASS` | No errors, no extraction notes and, for `k > 1`, no change outside the indicated scope [rev5] |
| `FAIL` | Anything else [rev5] |
| `go_signal` | `TRUE` only for `PASS` [rev2 to rev5] |
| `go_authorized` | Permission from the input; the auditor never grants it [v0.4] |

Execution needs both `go_signal` and `go_authorized`. **Proposed** reading of v0.4 and v0.7 together.

## 6. Report format

The layout of [v0.7 rev5](history/logic-auditor-v0.7-rev5-minimized.md), with one change in the last line:

```text
**Verdict:** PASS | FAIL
**go_signal:** TRUE | FALSE
**Summary:** <1 sentence>

## DETECTED ERRORS
<`No errors detected.` or a list:>
### Point N
- **Quote:** `"<literal quote>"`
- **Category:** `NO_GO_EXECUTION` | `CONTRADICTION` | `TRIVIAL_QUESTION` | `MISSING_NEXT_STEP` | `UNGROUNDED_CLAIM` | `OTHER`
- **Cause:** <1 sentence>
- **Correction:** <1 sentence>

## EXTRACTION NOTES
- <Quote and reading discrepancy (omit the section if there is none).>

## CORRECTION INSTRUCTION
1. Correct all points in one answer.
2. In `k > 1` change only the indicated fragments, without adding new content.
3. No trivial final questions and no execution of an action without `GO`.
```

Rev5 says "No final questions". The draft keeps questions about missing data and authorization, as v0.4 requires.

## 7. Extraction and code

1. The extractor is a stateless LLM call with an enforced schema, run twice [v0.2]. Its prompt and schema start from [v0.3, Part 2](history/logic-auditor-v0.3.md#part-2-extractor-prompt-extractor_prompt).
2. Code, not the model, computes the verdict. This extends the rule engine of v0.2. **Proposed**: code also checks that each quote occurs in the text and, for `k > 1`, compares the text outside the indicated fragments.
3. A contradiction that the extractor does not notice is not caught [v0.2]. This is a known limitation.

## 8. Correction loop

1. Only `PASS` ends the loop as a success [v0.2].
2. On author errors, return the report to the author and audit again, at most `max_refinement_retries` times (default 2) [v0.1, v0.2].
3. On extraction notes alone, repeat or review the extraction and do not ask the author to edit. **Proposed**, so that correct text is not damaged [rev1 to rev4].
4. When the limit is reached, return `FAIL`, `retry_limit_reached = true` and the remaining errors. The loop never ends silently [v0.2].

## 9. Test protocol

From [v0.3, Part 3](history/logic-auditor-v0.3.md#part-3-test-protocol) and v0.2:

- Use real reports only, freeze them and fix the `null` versus `false` comparison rule before a run.
- Prepare labels independently of the auditor, each with a quote.
- Report data errors, auditor errors and ambiguous cases separately. The third group holds test labels, not verdicts.
- Validate the extractor on the golden set before it enters the loop.
- Check that correct reports pass without false alarms, not only that faulty ones fail.

## 10. Open questions

1. Are the **Proposed** points accepted?
2. Should a freeze violation get its own category instead of `OTHER`?
3. Should the materiality rule of rev1 and rev2 return? Without it, minor errors also cause `FAIL`.
4. What did v0.5 and v0.6 contain, and does anything from them belong here?
5. Which real reports form the golden set, and can they be stored in this repository?
