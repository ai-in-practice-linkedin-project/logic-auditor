# ADR-0011: The procedure is a skill of a plugin, installed through a shared list

- **Status:** Accepted by the owner on 2026-12-31; amends ADR-0004

## Context
The "Use logic agent" procedure was a section of `AGENTS.md`. Other projects reached it through a line with an absolute
path in the settings of one computer, so nobody else could use it. The owner wants anyone who downloads a project to be
able to install and use it, without hooks, and wants all projects in one place while each stays a separate project.

## Decision
- The procedure and a copy of the approved Logic Agent definition are in `plugin/skills/logic-agent/SKILL.md`. The
  section in `AGENTS.md` only points to that file. For this one procedure, `AGENTS.md` is no longer the only source of
  rules (ADR-0004).
- The plugin is the subfolder `plugin/`, named `logic-auditor`.
- One list, `ai-in-practice`, in the separate repository `ai-in-practice-linkedin-project/plugins`, points to the
  plugins of all projects that are on it. Each project stays in its own repository.
- The list names an exact commit (`sha`). It is changed after every merge that changes anything in `plugin/`.
- The check at the start of a session for a line in `~/.claude/CLAUDE.md` is removed.

## Reason
- A plugin installs from GitHub without a path of one computer, and its skill loads in chat, Cowork and Claude Code.
- With a subfolder, users get only the plugin files. Users also report that the app accepts plugins of other
  repositories given as a subfolder; the documentation does not say so for a list that a person adds.
- With one list, users add one address. Moving to a shared list after publication would mean installing again.
- With an exact commit, users get what was entered in the list on purpose, not every change on `main`. According to a
  user's report, the app also fetches a changed plugin only after a change in the list itself.

## Consequences
- The definition exists twice. `scripts/check-structure.ps1` fails when the two copies differ.
- Every change of the plugin needs one more step: the new commit in the list. This rule says only what must be entered;
  how changes are sent stays in the shared procedure (ADR-0006).
- The names `logic-auditor` and `ai-in-practice` are treated as permanent once published.
- Loaded from a local folder, the plugin recognised a request and completed one examination in Claude Code
  (2026-12-31). The same day it installed from the list in Claude Code. The app, chat, Cowork and an update have not
  been tried yet.
