# Git

- Keep commits atomic and focused

## Commit Messages

### Format

```text
(?:[emoji-prefix]) [overview-message]

Created with AI ([Model Name or *]) in [Platform Name]

[detailed-messages]
```

### Examples

```text
:hammer_and_wrench: Fix type errors in `/script/plopfile.ts`

Created with AI (Claude 3.5 Sonnet) in Cursor
```

```text
Add note kind editing feature

Created with AI (GPT-4.1) in GitHub Copilot

- Let users change the kind of a placed note, which previously required deleting and re-adding it
- Keep the lane selection in the same dialog, since kinds are lane-specific
```

### Rules

- Write commit messages in {{project.commit_message_language}}, with no text in other languages. When {{project.response_language}} differs, show a translation into {{project.response_language}} in your reply instead.
- **Emoji-prefix:** use none for changes that add new features to {{project.main_code}} (excluding tests, stories, and other supporting code). Otherwise, use one prefix defined in `.gitmessage`, in the `:emoji:` format.
- Keep the first line concise.
- Use `*` as the model name when the underlying AI model name is not available.
- Add details only when the change is not self-explanatory. Write them as a bulleted list of what the diff cannot tell: the rationale, the overview, and the intent. When the change adds a document that explains itself, such as a plan, list only its intent.
- End the message with the details, or with the third line when there are none; do not add trailers such as `Co-Authored-By` or `Generated with`.
- Use technically accurate wording.
