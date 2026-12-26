# Development rules

- Check origin is Fegke12/leonida-patrol. Target develop with small, independently tested commits. Preserve main, tags, upstream authors, notices and history. Never force-push.
- Inspect source and versioned API evidence before naming native bindings. Target VODKA 0.8.1 and VISE 0.9.1.
- Translate only display values. Preserve IDs, event names, placeholders, controls, paths and serialized keys. Update both catalogs and test parity.
- Keep file reads and catalog construction outside frame callbacks. Never touch story saves. Test installer changes on disposable fixtures with backup and rollback.
- Record changes in CHANGELOG.md. Report static checks, builds and game runs separately. Follow docs/testing.md.
