# Build and source verification

Clone the development branch with Git.

```sh
git clone --branch develop https://github.com/Fegke12/leonida-patrol.git
cd leonida-patrol
git remote -v
git log -1 --oneline
```

Documentation needs no compilation. The [alpha test guide](../HANDOFF.md) covers Luau overlay builds. Native game build commands remain unknown. Before compiling, verify the upstream tag against the supplied history, inspect manifests, lockfiles, submodules and build scripts, then record compiler versions and SDK sources here. Verify redistribution rights before packaging any dependency.

For a supplied Git bundle, use `git bundle verify /path/to/source.bundle` and `git bundle list-heads /path/to/source.bundle` inside the checkout. Inspect the v1.1.10 reference before importing. A ZIP alone cannot restore Git history.

## Standalone translation prototype

From the repository root run `lua tests/localization.lua` with Lua 5.3+ or `texlua tests/localization.lua` with TeX Live. The test harness uses dofile only on the host. Game module loading is unresolved.

Pass the table returned by localization/catalog.lua and a language code to the factory in localization/translator.lua once at startup or on language change. Call the returned function with a stable key and optional named values. Unsupported languages select English. Both languages are required at initialization. Unknown keys appear in brackets and missing parameters remain visible. Braces are reserved for named parameters.

The sample entries exercise UI categories. They are original examples and do not measure translation coverage. No game or launcher integration is included.

## Test overlay

The [recovery audit](recovery.md) explains the separate private integration. Public tools/overlay contains only the Python 3.9+ installer and bilingual console. A matching private data directory is required beside install.py. Do not copy a recovery archive into this repository.

With the game closed, run `python launcher.py` from the extracted test package or use `python install.py ru "PATH_TO_ROOT" --check`. The root must contain scripts. Remove --check to install. Use restore before changing languages. The en option installs the MDT with the English HUD. Both modes require the matching alpha payload. Restore brings back the installation as found, including any previous preview. Preserve the active .vcpdfr-test-01 directory until restoration. Historical backups remain in .vcpdfr-history-*.
