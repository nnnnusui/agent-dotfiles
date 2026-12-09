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
Ensure `Wve#partial()` infers undefineable type when the target is a record

Created with AI (GPT-4.1) in GitHub Copilot
```

```text
Add note kind editing feature

Created with AI (Claude 3.5 Sonnet) in Cursor

- Add `<EditNote/>` component for note editing functionality
- Implement note kind selection with visual feedback
- Add lane selection for note placement
```

### Rules

- Write commit messages in English.
- **Emoji-prefix usage:**
  - **No prefix** for changes that add new features to {{project.main_code}} (excluding tests, stories, and other supporting code).
  - If a valid emoji-prefix is defined in `.gitmessage`, add it at the beginning of the first line.
- Use only one emoji-prefix.
- Use the emoji-prefix as a placeholder in the `:emoji:` format.
- Keep the first line concise whenever possible.
- Insert an empty line as the second line.
- Write the third line in the exact format: `Created with AI ([Model Name or *]) in [Platform Name]`.
- Use `*` as the model name when the underlying AI model name is not available.
- From the fourth line onward, add details or notes only when needed.
- Omit lines from the fourth line onward when the change is self-explanatory.
- In the details, write what the diff cannot tell: the rationale, the overview, and the intent, which would otherwise be
  lost. Implementation details are usually unnecessary, as the diff itself shows them.
- Write the details as a bulleted list.
- When the change adds a document that explains itself, such as a plan, list only its intent in a few bullets,
  without repeating its content.
- Use technically accurate wording.
- Show Japanese translations of commit messages only in prompts, never in the commit message body itself.
- Do not include Japanese text in the commit message body.
