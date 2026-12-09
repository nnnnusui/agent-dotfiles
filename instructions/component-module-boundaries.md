---
description: "Keep shared component modules private by default and expose their supported API through index.tsx."
applyTo: "{{project.shared_components_glob}}"
---

# Component Module Boundaries

- Treat each component directory as a module. Components, contexts, factories, adapters, and implementation types are internal unless intentionally included in that module's public API.
- A single-file component is its own module: tag its public exports `@scope *` and keep the rest unexported or locally scoped.
- Keep internal exports local with `@scope .`. If a helper in a nested directory must be shared with its parent module, use the narrowest parent scope that permits that use; do not make it package-global.
- Keep public API declarations untagged in their implementation files. The module `index.tsx` must declare `@scopeDefault *` and explicitly re-export the supported public values and types.
- Do not use `export *` from implementation files in a public barrel. Explicit exports prevent internal factories, API objects, contexts, and implementation-only types from becoming public accidentally.
- Export only the documented component/factory entry points, their configuration types, and deliberate public hooks. Keep low-level `createApi` functions, inferred API result types, factory argument types, root props, and internal factories private unless a concrete external use case requires them.
- Keep internal imports directed at neighboring implementation files. Consumers outside the module should import from its `index.tsx` barrel, not from internal paths.
- Put shared implementation helpers in a clearly named module-local directory (for example `lib/`) and keep their scope limited to the containing module.
- Preserve API behavior while changing export scope. Verify export-scope lint, package type checks, unit tests, and the relevant Storybook tests.
