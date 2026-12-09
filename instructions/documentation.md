# Documentation

Write all documentation in {{project.documentation_language}} unless explicitly specified otherwise.
For the structure of Markdown documents, follow the Documentation Structure instructions.

## Code Documentation

- All public APIs MUST have doc comments in the language's standard format, in English
- Include examples in doc comments for non-trivial functions
- Put non-obvious logic and rationale in a doc comment at the code that owns it, private code included
- Omit doc-comment details already clear from names, types, or struct fields

## Project Documentation

- `{{project.architecture_doc}}`: structure, flow, and design decisions, at the workflow/design level rather than
  source internals. Update it when the structure or design changes
- `{{project.todo_doc}}`: tasks and roadmap. Update it when tasks change or complete
- Keep `Readme.md` and `{{project.architecture_doc}}` concise and about current usage, workflows, and design
  constraints, not change logs or validation history
- In every document, describe only the current behavior: when a change removes or moves behavior, delete its old
  description instead of noting what no longer happens or where it moved. Wording about runtime state, such as an
  overwrite whose source no longer matches, is current behavior and stays
