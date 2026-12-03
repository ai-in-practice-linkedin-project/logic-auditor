# versions

One frozen folder per approved version (`v0.1`, `v0.2`, `v1.0`), each with `VERSION_NOTES.md`. Never edit a frozen folder.

## Logic auditor versions

All files are English translations of Polish sources; the texts are otherwise unchanged, except that file names
were translated and links between the files were added and later adjusted to this layout. Sizes quoted in the
changes files refer to the Polish originals.

| Version | Requirements and changes | Main change according to the sources |
|---|---|---|
| [v0.1](v0.1/logic-auditor-v0.1.md) | Not delivered | Three-layer module with an extractor, rules or Z3, and NLI |
| [v0.2](v0.2/logic-auditor-v0.2.md) | Not delivered | No NLI or Z3, double extraction, rules in code |
| [v0.3](v0.3/logic-auditor-v0.3.md) | Not delivered | Round-trip audit with `GO`, extractor prompt and test protocol |
| [v0.4](v0.4/logic-auditor-v0.4-draft-4-states.md) | [changes](v0.4/v0.4-draft-4-states.md) | Verdict priority, authorization separated from the verdict |
| [v0.7-rev1](v0.7-rev1/logic-auditor-v0.7-rev1-materiality-4-states.md) | [changes](v0.7-rev1/v0.7-rev1-materiality-4-states.md) | Project materiality and cutting off threads |
| [v0.7-rev2](v0.7-rev2/logic-auditor-v0.7-rev2-materiality-binary.md) | [changes](v0.7-rev2/v0.7-rev2-materiality-binary.md) | Binary verdict |
| [v0.7-rev3](v0.7-rev3/logic-auditor-v0.7-rev3-no-cutting.md) | [changes](v0.7-rev3/v0.7-rev3-no-cutting.md) | Materiality and cutting removed, "errors" restored |
| [v0.7-rev4](v0.7-rev4/logic-auditor-v0.7-rev4-no-intermediate-states.md) | [changes](v0.7-rev4/v0.7-rev4-no-intermediate-states.md) | Remnants of intermediate states removed |
| [v0.7-rev5](v0.7-rev5/logic-auditor-v0.7-rev5-minimized.md) | [changes](v0.7-rev5/v0.7-rev5-minimized.md) | Prompt minimized, binary functionality kept |

Versions v0.5 and v0.6, the v0.3 correction package and the template that preceded rev1 were not delivered.
