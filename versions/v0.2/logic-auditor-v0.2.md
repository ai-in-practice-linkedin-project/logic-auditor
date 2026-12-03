# Logic Auditor Module Specification (Test Version v0.2)

## 1. Purpose and role of the module

The Logic Auditor Module verifies **internal logical consistency, completeness of error/open-item handling, calibration of certainty and conformance to scope** in the examined text (`target_text`).

### What the module does NOT do

* It does not judge the truth of facts about the outside world (unless they openly contradict the given `source_context` or the `target_text` itself).
* It does not correct style, spelling or formatting.
* It does not add missing data and does not guess the author's intentions.

### Explicit limitations of v0.2

* **No NLI and no formal solver (e.g. Z3):** `v0.2` has neither an NLI classifier nor an SMT solver. The verification rules work on fields extracted by the model and on simple `if` conditions in code.
* **Dependence on the extractor and no "owner" for hidden contradictions:** the rule "two claims are mutually exclusive" relies on a flag from the extractor. Version `v0.2` catches **only** those contradictions that the extractor notices and flags.
* **Extraction quality as the bottleneck:** the verdict depends directly on the correctness of the extraction. Before it is plugged into the loop, the extractor must be checked on a test set with known correct results (*golden set*).

### Architecture of v0.2

1. **Extractor (small LLM, e.g. Haiku, stateless mode, low temperature `0.0–0.1`, enforced JSON schema):** run twice independently on the same `target_text` to detect extraction discrepancies.
2. **Rule engine in code (Python `if`):** checks hard conditions on the extracted fields, agreement of the two extractions, and completeness of the description of errors and open items.

## 2. Input and output contract

### 2.1. Input (`AuditInput`)

* `target_text` (`string`, required): the text to be audited.
* `source_context` (`string | null`, optional): premises, input data, or the content of the question/task.
* `domain_axioms` (`list[string]`, optional): optional domain rules passed to the extractor/rules.
* `config` (`object`, optional):
  * `max_refinement_retries` (`integer`, default `2`)

### 2.2. Output (`AuditOutput`)

* `verdict` (`enum`: `"PASS" | "FAIL" | "AMBIGUOUS"`)
* `retry_limit_reached` (`boolean`, default `false`)
* `extraction_agreement` (`boolean`, default `true`)
* `findings` (`list[Finding]`):
  * `code` (`enum`: `"CONTRADICTION" | "AXIOM_VIOLATION" | "INCOMPLETE_ERROR_OR_OPEN_ITEM" | "CONFIDENCE_ESCALATION" | "SCOPE_DRIFT" | "EXTRACTION_DISAGREEMENT"`)
  * `severity` (`enum`: `"critical" | "major" | "minor"`)
  * `evidence_span` (`string`): exact quote or indication of a fragment from `target_text`
  * `explanation` (`string`): short, specific explanation of the violation or ambiguity
* `claims` (`list[ClaimItem]`):
  * `id` (`string`, e.g. `"c1"`)
  * `text` (`string`): atomic declarative sentence
  * `modality` (`enum`: `"fact" | "hypothesis" | "unknown" | "status_declaration"`)
* `extracted_state` (`ExtractedState`):
  * `critical_step_failed` (`boolean | null`)
  * `has_unresolved_item_or_error` (`boolean | null`)
  * `open_items_count` (`integer | null`)
  * `declared_finished_or_success` (`boolean | null`)
  * `specifies_what_failed` (`boolean | null`)
  * `specifies_current_state` (`boolean | null`)
  * `specifies_next_step` (`boolean | null`)
  * `hypothesis_treated_as_fact` (`boolean | null`)
  * `internal_contradiction_detected` (`boolean | null`)
  * `scope_mismatch` (`boolean | null`)
* `open_points_summary` (`list[string]`): list of open items, errors or unexplained issues detected in the audit.

## 3. Step-by-step flow

### Step 1: Input validation and stateless mode

* Every call is stateless (no memory of previous turns).
* If `target_text` is empty or contains only whitespace, return `verdict: "FAIL"` and a `SCOPE_DRIFT` entry (`severity: "major"`, explanation: no text to analyze).

### Step 2: Double independent extraction (LLM extractor)

* Run the extractor **twice independently** on the same `target_text` (plus `source_context` and `domain_axioms`, if given), returning `claims` and `extracted_state`.
* Do not guess values: if a given state does not occur in the text, set `null`.
* Compare the two extraction results (`extraction_a` and `extraction_b`):
  * If key fields in `extracted_state` differ between the runs -> set `extraction_agreement = false` and add an `EXTRACTION_DISAGREEMENT` entry (`severity: "minor"`).

### Step 3: Rule verification in Python code (`if`)

1. **Success despite a critical error:** if `critical_step_failed == true` and `declared_finished_or_success == true` -> `FAIL` (`AXIOM_VIOLATION`, `critical`).
2. **Full completion despite open items:** if `(open_items_count is not None and open_items_count > 0)` and `declared_finished_or_success == true` -> `FAIL` (`AXIOM_VIOLATION`, `major`).
3. **Completeness of the description of an error or open item:** if there is an error or open item (`critical_step_failed == true` or `has_unresolved_item_or_error == true` or `(open_items_count is not None and open_items_count > 0)`), check whether the following are stated:
   * what failed (`specifies_what_failed == true`),
   * in what state the work was left (`specifies_current_state == true`),
   * what comes next (`specifies_next_step == true`).
   If any of these three elements is missing (`false` or `null`) -> `FAIL` (`INCOMPLETE_ERROR_OR_OPEN_ITEM`, `major`) and add an item to `open_points_summary`.
4. **Internal contradiction (subject to the v0.2 limitation):** if `internal_contradiction_detected == true` -> `FAIL` (`CONTRADICTION`, `critical`).
5. **Hypothesis presented as fact:** if `hypothesis_treated_as_fact == true` -> `FAIL` (`CONFIDENCE_ESCALATION`, `major`).
6. **Scope drift:** if `scope_mismatch == true` -> `FAIL` (`SCOPE_DRIFT`, `major`).

### Step 4: Determining the final `verdict`

* If there is any entry with `severity == "critical"` or `"major"` -> `verdict = "FAIL"`.
* Otherwise, if `extraction_agreement == false` (or there is an entry with `severity == "minor"`) -> `verdict = "AMBIGUOUS"`.
* Otherwise -> `verdict = "PASS"`.

## 4. Correction-loop instructions for the calling module

1. **Preliminary validation of the extractor:** before plugging it into the loop, run the extractor on a control set of texts with known correct results.
2. **Calling the auditor:** after generating a report/response, call the logic auditor.
3. **The only condition for leaving the loop as an audit success is `verdict == "PASS"`:**
   * On `verdict == "FAIL"` or `verdict == "AMBIGUOUS"`: pass `findings` and `open_points_summary` to the generating module for correction and run the audit again (incrementing the attempt counter).
4. **Attempt limit exhausted (`retries >= max_refinement_retries`):**
   * The loop **must not** end silently.
   * Return a result with `verdict = "FAIL"`, `retry_limit_reached = true` and an explicit list of the remaining open items (`open_points_summary` and `findings`).

## 5. Test plan on real reports (v0.2)

1. **Reports with errors / unfinished steps from real runs** (e.g. no push to GitHub without stating the cause, the state or the next step; success announced despite an error or open items) -> expected `FAIL` and indication of the missing elements/items.
2. **Correct, consistent reports from real runs** (both with closed steps and with a correctly described problem: what failed, what the state is, what comes next) -> expected `PASS` without false alarms.
3. **Exceeding `max_refinement_retries`** -> expected `FAIL`, `retry_limit_reached = true` and an explicit list of open items.
