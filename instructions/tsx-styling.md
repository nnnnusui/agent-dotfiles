---
description: "Use when designing state-dependent Tailwind styling in TSX that cannot be safely autofixed."
applyTo: "**/*.tsx"
---

# TSX Styling

- Express conditional styling through `data-*` attributes and Tailwind data variants, not JavaScript/TypeScript branches in `class`, `classList`, or class-producing helpers.
- Keep Tailwind class names as complete, static strings rather than constructing utilities dynamically.
- Choose meaningful state attribute names and preserve expression evaluation and runtime behavior when moving conditions out of class expressions. Let SolidJS handle boolean attribute serialization.
- Resolve lint review diagnostics manually when sorting or introducing `cn()` would change Tailwind merge precedence; preserve the intended styling rather than forcing the proposed order.

Class formatting, sorting, boolean variant normalization, and JSX attribute layout are handled by lint autofixes. See the plugin documentation (`{{project.jsx_class_plugin_doc}}`) for configuration and safe-fix limitations.
