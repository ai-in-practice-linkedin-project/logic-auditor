# Logic Auditor specifications

The product of this project is the logic auditor model. Its current version is [v0.7 rev5](history/logic-auditor-v0.7-rev5-minimized.md).

- [history/](history/): every specification version
- [changes/](changes/): the user requirements and the changes made for each version

All files are English translations of Polish sources; the texts are otherwise unchanged, except that file names were translated and links to the matching specification were added. Sizes quoted in `changes/` refer to the Polish originals.

| Version | Requirements and changes | Main change according to the sources |
| :--- | :--- | :--- |
| [v0.1](history/logic-auditor-v0.1.md) | Not delivered | Three-layer module with an extractor, rules or Z3, and NLI |
| [v0.2](history/logic-auditor-v0.2.md) | Not delivered | No NLI or Z3, double extraction, rules in code |
| [v0.3](history/logic-auditor-v0.3.md) | Not delivered | Round-trip audit with `GO`, extractor prompt and test protocol |
| [v0.4](history/logic-auditor-v0.4-draft-4-states.md) | [v0.4](changes/v0.4-draft-4-states.md) | Verdict priority, authorization separated from the verdict |
| [v0.7 rev1](history/logic-auditor-v0.7-rev1-materiality-4-states.md) | [rev1](changes/v0.7-rev1-materiality-4-states.md) | Project materiality and cutting off threads |
| [v0.7 rev2](history/logic-auditor-v0.7-rev2-materiality-binary.md) | [rev2](changes/v0.7-rev2-materiality-binary.md) | Binary verdict |
| [v0.7 rev3](history/logic-auditor-v0.7-rev3-no-cutting.md) | [rev3](changes/v0.7-rev3-no-cutting.md) | Materiality and cutting removed, "errors" restored |
| [v0.7 rev4](history/logic-auditor-v0.7-rev4-no-intermediate-states.md) | [rev4](changes/v0.7-rev4-no-intermediate-states.md) | Remnants of intermediate states removed |
| [v0.7 rev5](history/logic-auditor-v0.7-rev5-minimized.md) | [rev5](changes/v0.7-rev5-minimized.md) | Prompt minimized, binary functionality kept |

Versions v0.5 and v0.6, the v0.3 correction package and the template that preceded rev1 were not delivered.
