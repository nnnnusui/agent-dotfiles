---
description: "Keep initialization explicit at product entry points."
applyTo: "**/*.{ts,tsx}"
---

# Initialization

Importing an implementation module should not register handlers, change global state, or start work. Expose explicit initialization functions and call them from the product's entry point, preserving the required order.

CSS imports and test setup are exceptions. A bootstrap import may also be necessary when a dependency requires a polyfill during module evaluation; document the dependency and preserve the order. Declare package `sideEffects` accurately for entry points and necessary exceptions, and verify bundling before marking modules side-effect-free.
