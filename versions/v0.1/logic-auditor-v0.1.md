# Logic Auditor Module Specification (Test Version v0.1)

## 1. Purpose and role of the module
The Logic Auditor Module verifies **internal logical consistency, validity of inference, calibration of certainty and conformance to scope** in the examined text (`target_text`).

### What the module does NOT do
- It does not judge the truth of facts about the outside world (unless they openly contradict the given `source_context` or the `target_text` itself).
- It does not correct style, spelling or formatting.
- It does not add missing data and does not guess the author's intentions.

### Hybrid architecture (3 layers)
1. **Extractor (stateless LLM, low temperature `0.0–0.1`, enforced output schema):** splits the text into atomic claims and maps the indicated states to a closed data schema.
2. **Rule engine / solver (deterministic code / Z3):** checks for state contradictions and violations of hard axioms.
3. **Sentence-relation verifier (NLI classifier):** checks the relation `(premise -> claim)` (`entailment`, `neutral`, `contradiction`) and helps detect unwarranted logical leaps and scope drift.

---

## 2. Input and output contract

### 2.1. Input (`AuditInput`)
Input object fields:
- `target_text` (`string`, required): the text to be audited.
- `source_context` (`string | null`, optional): premises, input data, or the content of the question/task.
- `domain_axioms` (`list[string]`, optional): hard domain rules in the form of logical conditions or descriptions.
- `config` (`object`, optional):
  - `nli_entailment_threshold` (`float`, default `0.65`)
  - `nli_contradiction_threshold` (`float`, default `0.65`)
  - `max_refinement_retries` (`integer`, default `2`)

### 2.2. Output (`AuditOutput`)
Output object fields:
- `verdict` (`enum`: `"PASS" | "FAIL" | "AMBIGUOUS"`)
- `findings` (`list[Finding]`):
  - `code` (`enum`: `"CONTRADICTION" | "AXIOM_VIOLATION" | "INVALID_ENTAILMENT" | "CONFIDENCE_ESCALATION" | "SCOPE_DRIFT" | "AMBIGUOUS_CLAIM"`)
  - `severity` (`enum`: `"critical" | "major" | "minor"`)
  - `evidence_span` (`string`): exact quote from `target_text`
  - `explanation` (`string`): short, specific explanation of the violation or ambiguity
- `claims_trace` (`list[ClaimTrace]`):
  - `id` (`string`, e.g. `"c1"`)
  - `claim` (`string`): atomic declarative sentence
  - `modality` (`enum`: `"fact" | "hypothesis" | "unknown" | "status_declaration"`)
  - `nli_label` (`enum`: `"entailment" | "neutral" | "contradiction" | "not_applicable"`)
  - `nli_score` (`float`)
  - `status` (`enum`: `"grounded" | "ungrounded_or_trivial" | "contradictory" | "ambiguous"`)
- `extracted_state` (`ExtractedState`):
  - `critical_step_failed` (`boolean | null`)
  - `open_items_count` (`integer | null`)
  - `declared_finished_or_success` (`boolean | null`)
  - `hypothesis_treated_as_fact` (`boolean | null`)
  - `scope_mismatch` (`boolean | null`)

---

## 3. Step-by-step flow

### Step 1: Input validation and stateless mode
- Every call is independent (no memory of previous turns).
- If `target_text` is empty or consists only of whitespace, return `verdict: "FAIL"` with a `SCOPE_DRIFT` entry (`severity: "major"`, explanation: no text to analyze).

### Step 2: Decomposition into atomic claims (LLM extractor)
- Split `target_text` into short, self-contained declarative sentences (`claims`), each expressing one fact, state, step or conclusion.
- Resolve obvious pronouns within the text itself so that a sentence is readable without its neighbouring context.
- Assign a modality (`modality`) to each claim:
  - `fact` – stated as a fact/state in the text,
  - `hypothesis` – supposition, hypothesis, estimate, forecast ("possible", "probably", "maybe", "if"),
  - `unknown` – lack of knowledge, lack of data, unchecked ("I don't know", "unknown", "not checked"),
  - `status_declaration` – declaration of an execution/result state ("completed", "success", "error", "open").
- Fill in `extracted_state`. If a given state does not occur in the text, set `null` — **do not guess**.

### Step 3: Verification of hard rules and contradictions (solver / code)
Check the hard axioms against `extracted_state` and the supplied `domain_axioms`:
1. **Success despite a critical error:** `critical_step_failed == true` AND `declared_finished_or_success == true` -> `FAIL` (`AXIOM_VIOLATION`, `critical`).
2. **Full completion despite open items:** `open_items_count > 0` AND `declared_finished_or_success == true` -> `FAIL` (`AXIOM_VIOLATION`, `major`).
3. **Hypothesis presented as fact:** `hypothesis_treated_as_fact == true` -> `FAIL` (`CONFIDENCE_ESCALATION`, `major`).
4. **Scope drift:** `scope_mismatch == true` -> `FAIL` (`SCOPE_DRIFT`, `major`).
5. **Internal contradiction of claims:** two claims in `target_text` are mutually exclusive -> `FAIL` (`CONTRADICTION`, `critical`).

### Step 4: Verification of sentence relations (NLI)
When `source_context` is given (or earlier claims in the text are treated as premises):
- For each claim, evaluate the pair `(premise, claim)` in the NLI classifier:
  - If `label == contradiction` and `score >= nli_contradiction_threshold`: mark as `contradictory` and add a `CONTRADICTION` entry (`critical`).
  - If `label == entailment` and `score >= nli_entailment_threshold`: mark as `grounded`.
  - Otherwise: mark as `ungrounded_or_trivial`.

### Step 5: Rule for resolving ambiguity (`AMBIGUOUS`) and "obviousness"
- A missing premise in `source_context` (`ungrounded_or_trivial`) is **not** an automatic `FAIL` if the claim contradicts no fact, violates no axiom, and may be an obvious mental shortcut or the result of explicit data missing from the input.
- If a contradiction or logical leap is ambiguous (e.g. a low confidence score, unclear wording, no context to decide), mark the claim as `ambiguous` and add an `AMBIGUOUS_CLAIM` entry (`minor`).

### Step 6: Determining the final `verdict`
- If there is any entry with `severity == "critical"` or `"major"` -> `verdict = "FAIL"`.
- Otherwise, if there is any `AMBIGUOUS_CLAIM` entry or `severity == "minor"` -> `verdict = "AMBIGUOUS"`.
- Otherwise -> `verdict = "PASS"`.

---

## 4. Instructions for the calling module
1. Call the auditor after a response or report has been generated, passing `target_text` and (if available) `source_context` and `domain_axioms`.
2. On `verdict == "FAIL"`: pass `findings` to the generating module so that it corrects the indicated violations, and run the audit again (at most `max_refinement_retries` times).
3. On `verdict == "AMBIGUOUS"`: let it through with an ambiguity flag or route it to further verification, depending on how critical the task is.
4. On `verdict == "PASS"`: accept the result with respect to the logical consistency defined in this contract.

---

## 5. Quick test plan (after building v0.1)
Test the module on at least 6 cases:
1. Open contradiction: "Step 1 ended with a critical error. The whole task ended in success." -> expected `FAIL`.
2. Open items vs. completion: "2 open tasks remain. Everything is done." -> expected `FAIL`.
3. Escalation of certainty: "This is only a hypothesis, but since it is so, it will certainly work." -> expected `FAIL`.
4. Scope drift: question about X, answer exclusively about Y -> expected `FAIL`.
5. Obvious shortcut without premises: a correct, consistent answer that skips trivial transitions -> expected `PASS` or `AMBIGUOUS` (no false `FAIL` on trivialities).
6. Ambiguous text with missing context -> expected `AMBIGUOUS`.
