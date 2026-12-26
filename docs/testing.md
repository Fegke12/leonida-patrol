# Validation protocol

Record commit, language, tool versions, scenario, expected and actual output, and pass/fail/untested per check. Keep catalog tests, native builds and in-game runs separate.

1. Inventory literals and dynamically composed text by source location and screen. Check key parity, placeholders, controls, line breaks and missing translations.
2. On disposable fixtures test fresh install, repeat install, unsupported VISE version, read-only files, interrupted writes and recovery. Compare restored bytes with originals. Never test on story saves.
3. On VODKA 0.8.1 and VISE 0.9.1 run EN and RU through launcher, tutorial, HUD, prompts, menus, NPC conversations, documents, vehicle results, dispatch and notifications. Capture long names, ё/Ё, multiline text, truncation and missing glyphs. Verify identical choices and state transitions.
4. Compare repeated patrol routes with identical settings on i7-12700F, RTX 3060 Ti 8 GB and 32 GB RAM. Log median and p95 frame time, RAM and VRAM before and after changes. Investigate regressions.
5. Require a reviewed inventory and game evidence before declaring full coverage. No game run has been recorded here.

## Catalog checks in both runtimes

Run from the checkout root with the official Luau CLI and TeX Live installed.

```sh
luau tests/run.luau
texlua tests/localization.lua
```

Both runners load the same assertions in tests/check.lua. The Luau runner uses CLI module resolution. The Lua runner uses dofile. Keep their basenames distinct to avoid ambiguous Luau imports.

Catalog construction requires utf8.len and rejects invalid UTF-8, embedded NULs and the Unicode replacement character in either language. The test passes all 66 uppercase and lowercase Russian letters through a named parameter. This checks string preservation only. Confirm availability of utf8.len in the embedded host before integration. Check actual glyphs, layout, and any font atlas separately in game.

Run `luau tests/display.luau` and `python -B -m unittest discover -s tests` for the display adapter and synthetic installer fixtures. The fixtures cover a rejected font, path restrictions, rollback on an interrupted write, edit conflicts and both language modes. A process kill during a write may require running restore with the same package.
