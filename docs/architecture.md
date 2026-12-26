# Source audit and proposed boundaries

See the [subsequent recovery audit](recovery.md) for current findings. The checklist below describes the initial empty repository.

GitHub reported an empty branch list, no parent and no releases for Fegke12/leonida-patrol before initialization. Both Git and the repository API failed to resolve Zockernext/leonida-patrol (HTTP 404 from the API). This does not establish whether the source is private, moved or removed. No original files were available for code review. See [recovery issue](https://github.com/Fegke12/leonida-patrol/issues/8).

## Audit checklist for v1.1.10

These are open questions and proposed safeguards. No binding or file layout is assumed.

| Area | Evidence to collect | Proposed safeguard |
|---|---|---|
| Luau | Entry points, module loading, frame callbacks, teardown | Load translations once and cache static labels |
| Rust and C++ | Manifests, exports, calling conventions, ownership and string encoding | Check UTF-8 round trips at each boundary and keep ABI stable |
| VISE 0.9.1 | Match every call to versioned headers, examples or documentation | Record signatures and thread restrictions before integration |
| HUD and menus | Trace each visible string to its renderer and font | Measure glyph coverage and clipping separately per surface |
| NPC and dispatch | Trace dialogue choices, call states, timers and entity cleanup | Keep state IDs independent of translated captions |
| Economy and career | Identify balance, rank and unlock rules | Compare identical event sequences across languages |
| Persistence | Map all file reads, writes and migrations | Isolate mod data and exclude story saves |
| Launcher and installer | Inspect both Python experiments and identify affected files, hashes and font rights | Back up verified originals once, stage replacements, verify and roll back on failure |

For every finding record the revision, path, symbol, reproduction, impact and regression test. Preserve recovered upstream commits via a history-preserving merge after license review. Reconcile documentation conflicts manually and retain original notices.
