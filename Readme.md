# docs_skills

Shared docs for AI coding agents (instructions and skills), with install scripts that distribute them to projects.
Project-dependent values are written as `{{project.<key>}}` placeholders and resolved through a table that install adds to each
agent's entry file.

## Layout

| Path | Contents |
| --- | --- |
| `instructions/` | Instructions for every agent. Those with `applyTo` in their frontmatter apply only to matching files |
| `skills/` | Skills that agents load when needed (`<name>/SKILL.md`) |
| `agents/` | Per-agent settings: where files go (`agent.conf`) and the text at the top of the entry file (`header.md`) |
| `templates/agent-config.yaml` | Template of the project-side config |
| `install/` | Install scripts (`install.sh`, `install.ps1`) |

## Installing Into a Project

1. Copy `templates/agent-config.yaml` to the project root as `.agent-config.yaml` and fill in the values.
2. Run install:

   ```sh
   install/install.sh path/to/project
   ```

   On Windows, run `pwsh install/install.ps1 path/to/project`.
3. Commit the generated files and `.agent-config.yaml` in the project.

Re-run install when a value changes or when the docs in this repository are updated.

## Writing Shared Docs

- Write a project-dependent value as `{{project.<key>}}`, with `<key>` in lowercase snake_case and no spaces, and add
  the key with a comment to `templates/agent-config.yaml`.
- Write other template variables as `<name>`, such as `docs/plan/<timestamp>_<plan_name>.md`.
- In frontmatter, quote a value that contains a placeholder (`applyTo: "{{project.<key>}}"`), since an unquoted `{{`
  starts a YAML mapping.

## This Repository's Own Instructions

This repository installs its own docs: `CLAUDE.md`, `.github/copilot-instructions.md`, `.claude/` and the generated
files under `.github/` come from `.agent-config.yaml`. Edit the sources and run `install/install.sh` to update them.
