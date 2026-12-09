# Documentation

Write all documentation in {{project.documentation_language}} unless explicitly specified otherwise.
For the structure of Markdown documents, follow the Documentation Structure instructions.

## Code Documentation

- All public APIs MUST have doc comments in the language's standard format
- Doc comments SHOULD be in English
- Include examples in doc comments for non-trivial functions
- Private functions SHOULD have doc comments for complex logic
- Put necessary, non-obvious implementation rationale in a doc comment at the code that owns it
- Omit doc-comment details already clear from names, types, or struct fields

## Project Documentation

- `{{project.architecture_doc}}`: Application structure, flow, and design decisions
- `{{project.todo_doc}}`: Project task tracking and roadmap
- Keep `Readme.md` and `{{project.architecture_doc}}` concise and focused on current usage, workflows, and design constraints; do
  not use them as change logs or validation-history notes
- Keep architecture documentation at the workflow/design level rather than describing source internals in detail
- In every document, describe only the current behavior: when a change removes or moves behavior, delete its old
  description instead of noting what no longer happens or where it moved (e.g. not "`duplicates.json` leaves added
  YMAPs out"). Wording about runtime state, such as an overwrite whose source no longer matches, is current behavior
  and stays

## Documentation Updates

- Update `{{project.todo_doc}}` when tasks change or complete
- Update `{{project.architecture_doc}}` when structure or design changes
