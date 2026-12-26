# Recovery audit · 0.1.0 test overlay

## Scope and evidence

All 51 entries of the supplied manifest matched SHA-256. The two separately supplied patchers matched the archived copies. The installation snapshot has 45 active Luau files, two backup scripts, a font atlas and its license. It has no Git history, native plugin source, launcher, complete UI kit, SDK, original installer or release manifest. The reported v1.1.10 remains unverified. Only the supplied installation can be targeted by byte offset.

The upstream license endpoint returned HTTP 404. A license claim in a helper script cannot establish redistribution rights for the snapshot. No recovered source, literal catalog, font files, generated deltas or release assets are in this repository. Do not merge the snapshot into a public branch without verifying provenance and terms.

The normalized backup of ui_kit_draw.luau matches the [VISE 0.9.1 source](https://github.com/letilav0/VISE/blob/9fea479fcf67e9f4b1d04b67640e50acb59873b8/scripts/lib/ui_kit_draw.luau) at SHA-256 `715d220b21d4b2cec2cc82c6d280d7f067ff3d3a3c3e8c47acc65bd9ee615ddb`. The [MIT license](https://github.com/letilav0/VISE/blob/v0.9.1/LICENSE) and Noto SIL OFL notice accompany the private test. The atlas supplements missing Russian glyphs. Native menus, the overlay renderer and external plugins can use different fonts.

## Findings and integration

| Path or module | Finding | Action and residual risk |
|---|---|---|
| leonida_patrol.luau | The main chunk coordinates ticks, duty, traffic stops, voice and callbacks. The original is 241,444 bytes. | Keep catalog and index in separate modules. Patched main is 241,942 bytes. The [default source limit](https://github.com/letilav0/VISE/blob/v0.9.1/plugins/luau/README.md) is 262,144 per file. The watcher tracks 64 distinct imports. Restart after changes. |
| hud, intro, screens, checks | The previous patch translated selected HUD calls. Cards, measurements and tutorial wrapping have separate paths. Toast titles influence classification. | Use the pre-preview HUD as baseline. Translate after classification and before drawing, measuring and wrapping. Test clipping in both document layouts and fallback HUD. |
| menu, teleport, menu_bridge | F4 uses IDs, regenerated toggle keys and labels limited to 80 bytes. Descriptions allow 240 bytes. | Translate labels and descriptions before sanitization. Never translate action IDs. Check long dynamic rows and native font coverage. |
| game_ui, list_menu_helpers, prompt_helpers, foot, partner, scene | Selection handlers use position. Row objects may also have an enabled flag. | Copy rows and translate text, retaining indexes, numeric labels and metadata. Check live prompt updates. |
| calls, voice, places, officerdown, backup, backupmenu | 23 call definitions combine briefings, locations and radio clip IDs. Distant variants strip suffixes. | Preserve selection weights, coordinates and voice tokens. Handle alternate briefings and distance at presentation. Audio remains original. |
| talk, types, mind, armed, command, suspect, pool, group | Dialogue depends on persona, history, aggression and current state. NPC behavior includes staged scenes and asynchronous cleanup. | Preserve RNG, entity handles and transitions. Test composed replies and interrupted calls. Individual fragments can disagree in gender or case. |
| career, settings, tuning | Rank names participate in settings. XP, pay, reputation and shift state are persistent. | Keep storage keys and values unchanged. Compare shift reports in both languages. External editor text is out of scope of this snapshot. |
| locker, uniform, modify, shop, showroom, kits, modscan | Equipment, paint and inventory carry numeric values, models and part identifiers. | Translate display values only. Verify prices and locks against EN. Do not change part IDs or experimental behavior. |
| lights, yield, radar, spawn, device, measure | Controls, timing, filtering and telemetry are shared by gameplay and overlays. | Keep bindings and native arguments intact. Profile the two locales on the same route. No FPS or memory claim. |
| native and plugin boundaries | Luau writes native_cmd and native_seq through vise.storage and polls game state. Rust/C++ implementations are absent. | No ABI changes or added native calls. Check plugin timeouts with matching binaries. Binary safety and compatibility remain unverified. |

## Translation approach and limitations

English mode uses the original presentation, removing the recognized HUD preview. Russian mode applies display wrappers in 14 modules. The private payload contains the indexed EN/RU table, generated wrappers and font changes. The generic display adapter prefers exact phrases, then optional composed templates, then longest matching token sequences. It keeps a bounded cache and leaves unknown text unchanged. English is selected at installation time. The keyed prototype remains separate for new features.

Catalog generation used local Argos EN→RU draft translations, the supplied HUD vocabulary and manual terminology edits. Aliases, fragments and uppercase forms count as separate lookup keys. This is not a percentage of player-visible coverage. Dynamic combinations, names colliding with ordinary words, grammar, non-kit fonts and frame cost need game review. No upstream launcher was available. The included console utility only selects an overlay and restores files.

## Validation record

- Compiled the 45 recovered Luau files and both 48-file fixture installations with Luau CLI 0.751. The fixtures supply the absent active drawing file from its verified backup or a reconstructed patched copy.
- Exercised 3,450 catalog lookups and all 23 base distant-call templates under the CLI with local require paths. This does not execute VISE.
- Simulated clean and legacy installs, repeat runs, English selection, unknown font refusal, an injected write error, external edits and byte-for-byte rollback.
- Windows, GTA VI, VODKA 0.8.1 and VISE 0.9.1 were not run. Follow [the game test protocol](testing.md) before promotion.
