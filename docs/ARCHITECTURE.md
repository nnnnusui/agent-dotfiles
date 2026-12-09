# Architecture

install reads the project's `.agent-config.yaml` and writes each agent's files from the shared docs. Values stay as
`{key}` in the bodies and are resolved through the Project facts table in the entry file, so the distributed docs are
the same in every project.

```text
docs_skills                               project
├── agents/<agent>/header.md  ─┐
├── instructions/*.md          ├─ install ─→ entry file (AGENTS.md, ...): generated block
│     (no applyTo)            ─┘              └─ Project facts table ← facts in .agent-config.yaml
├── instructions/*.md          ── install ─→ rules directory of the agent, or the entry file
│     (with applyTo)                          (frontmatter {key} substituted)
└── skills/<name>/             ── install ─→ skills directory of the agent
```

## Design Decisions

### Placeholders Resolved Through a Table

install does not substitute `{key}` in bodies; it lists the values in the entry file's Project facts table.

- The entry file is always in context, so the table also resolves placeholders in skills, which load only when needed.
- The distributed docs are identical across projects, which keeps updates and diffs simple.
- A missing value can be written as "none" with a reason, and the agent adapts to the context.

Files read by tools cannot use the table, so install substitutes `{key}` there. Today this applies to the frontmatter of
scoped instructions (`applyTo`, `description`).

`{key}` is reserved for these placeholders; other template variables are written as `<name>`. Before writing anything,
install fails if a `{key}` outside fenced code blocks has no value. Inside fenced code blocks it only warns, since code
may use braces itself.

### Generated Entry Files

Agents differ in whether an entry file can include other files, so install generates every entry file by concatenating
the instructions. The generated part is wrapped in markers (`<!-- agent-config:begin -->` to
`<!-- agent-config:end -->`). Re-running install rewrites only the part between them and keeps project-specific text
outside.

### Scoped Instructions

Instructions with `applyTo` in their frontmatter apply only to matching files, and each agent loads them its own way, as
`rules_format` in `agent.conf` selects:

| `rules_format` | Output |
| --- | --- |
| `copilot` | `<rules_dir>/<name>.instructions.md` with `applyTo` |
| `claude` | `<rules_dir>/<name>.md` with `paths` |
| `inline` | A section of the entry file, with the globs each instruction applies to |

Files that install writes carry a generated marker. install removes generated files that are no longer selected and
refuses to overwrite a file without the marker.

### Per-Agent Text

Text that differs per agent, such as the platform name in commit messages, goes to `agents/<agent>/header.md`, which
install puts at the top of the generated block.

### Config in the Project

Values live in `.agent-config.yaml`, committed in the project, rather than in command-line arguments, so re-running
install gives the same result. The format is limited to a small subset of YAML (inline lists and one level of mapping)
so that bash and PowerShell can read it without external tools.
