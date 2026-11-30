# ADR-0002: Logic Auditor Baseline and Delivery

- **Status:** Accepted for delivery. The v0.8 specification itself remains a draft.
- **Date:** 2026-11-30

## Context
Nine Polish versions of a logic auditor specification (v0.1 to v0.7 rev5) were delivered in one archive. The owner asked for a project whose main product is developing that agent, with everything in English, and delegated naming, structure and main-branch decisions.

## Decision
1. **Name:** `logic-auditor`. The v0.3 and v0.4 sources call the agent "Logic Auditor", and the name is free of version numbers.
2. **Baseline:** v0.7 rev5 for rules and report format, because it is the latest revision. It is also the least complete, so v0.2, v0.3, v0.4 and rev4 fill in the input, extraction, freeze and test parts. No version is complete on its own.
3. **History:** every translated version is kept unchanged under `docs/specs/history/`, following the v0.3 rule against overwriting versions. The Polish originals are not committed.
4. **Main branch:** the generated scaffold went to the empty remote as the initial commit, with local gates, a Gitleaks scan and a green CI run. Specifications and all later work go through a branch, a pull request, green CI and a squash merge.
5. **No code yet:** the scaffold's placeholder `AnalysisRequest -> AnalysisResponse` contract stays until the v0.8 open questions are answered. Replacing it earlier would fix disputed decisions in code.

## Consequences
- The repository documents the agent but does not run it. The demo still uses the template's mock.
- Conflicts between versions are listed in `docs/specs/README.md`, and additions without a source are marked "Proposed" in the specification.
- The next step is to replace the placeholder contract with the audit contract and the rule engine, offline first.
