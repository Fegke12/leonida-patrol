# Validation protocol

Record commit, language, tool versions, scenario, expected and actual output, and pass/fail/untested per check. Keep catalog tests, native builds and in-game runs separate.

1. Inventory literals and dynamically composed text by source location and screen. Check key parity, placeholders, controls, line breaks and missing translations.
2. On disposable fixtures test fresh install, repeat install, unsupported VISE version, read-only files, interrupted writes and recovery. Compare restored bytes with originals. Never test on story saves.
3. On VODKA 0.8.1 and VISE 0.9.1 run EN and RU through launcher, tutorial, HUD, prompts, menus, NPC conversations, documents, vehicle results, dispatch and notifications. Capture long names, ё/Ё, multiline text, truncation and missing glyphs. Verify identical choices and state transitions.
4. Compare repeated patrol routes with identical settings on i7-12700F, RTX 3060 Ti 8 GB and 32 GB RAM. Log median and p95 frame time, RAM and VRAM before and after changes. Investigate regressions.
5. Require a reviewed inventory and game evidence before declaring full coverage. No game run has been recorded here.
