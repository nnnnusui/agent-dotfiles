---
description: "Tag the export scope of exported symbols in TSDoc comments."
applyTo: "**/*.{ts,tsx}"
---

# TSDoc Export Scope

- When exporting a symbol globally, add `@scope *` at the end of its TSDoc comment.
- When exporting an internal function only for validation tests, add `export` to the target and append `@scope .` to its TSDoc comment. This exposes it with the smallest scope needed for access from `*.spec.ts` files.

For a one-section comment, use a single line:

```ts
/** @scope . */
```

For a comment with descriptive text, put the scope tag at the end:

```ts
/**
 * Any comments.
 * @scope *
 */
```
