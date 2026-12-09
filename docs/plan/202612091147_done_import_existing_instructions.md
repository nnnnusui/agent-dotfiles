# Import Existing Instructions and Install Into This Repository

Bring the instructions collected in `_/` into the shared docs, and generate this repository's own instruction files
with `install/install.sh`.

## Decisions

- Instructions with an `applyTo` frontmatter are scoped: install writes them to each agent's rules directory
  (`.github/instructions/` for Copilot, `.claude/rules/` for Claude Code) or, for agents without one (Codex), into the
  entry file with the files they apply to.
- Frontmatter is read by tools, so install substitutes `{key}` there. Bodies keep `{key}` for the Project facts table.
- The platform name of the `Created with AI` line differs per agent, so it goes to `agents/<agent>/header.md`.
- `skills/git` is replaced by `instructions/git.md`, since commit rules must be in context whenever an agent commits.
- With the Japanese-only rule removed, documents are written in `{documentation_language}`, which is English here.

## Steps

1. [x] Ignore `_/` and remove the Japanese-only rule from `CLAUDE.md`
2. [x] Move the contents of `_/` and of `.github/copilot-instructions.md` into `instructions/` and `skills/`, with
   project-dependent values as placeholders
3. [x] Support scoped instructions and frontmatter substitution in `install.sh` and `install.ps1`
4. [x] Add `.agent-config.yaml` for this repository and generate its instruction files with `install.sh`
5. [x] Update `Readme.md`, `docs/ARCHITECTURE.md`, `docs/TODO.md` and the template
