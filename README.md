# VCPDFR · Vice City Police Department First Response

[Русский](README.ru.md) · [Roadmap](ROADMAP.md) · [Contributing](CONTRIBUTING.md) · [Changes](CHANGELOG.md)

VCPDFR is a GTA VI police simulation project. The 0.2.0-alpha development build adds a bilingual mobile data terminal (MDT), checked records, reports, dispatch monitoring and shift history to a local patrol installation.

## Current status

[Alpha review (RU)](docs/alpha-review.ru.md) · [Reproduction and next checks (RU)](HANDOFF.md) · [Source audit](docs/recovery.md)

Open the patrol menu in F4, select **VCPDFR / MDT** and close F4. The list uses the existing game controls. A supplemental panel uses the UI kit. Search starts with data from previous document and plate checks.

The private overlay passed offline fixtures. Windows and live game testing are pending. This branch includes original modules and test tools only. Applying it requires the matching private payload and an existing installation. No public game build or stable version is available.

The requested baseline is [Leonida Patrol by Zockernext](https://github.com/Zockernext/leonida-patrol), v1.1.10. Its exact version, license and history are pending verification. No ownership of upstream code or assets is claimed.

## Development

Use [develop](https://github.com/Fegke12/leonida-patrol/tree/develop) for work in progress. Main holds reviewed documentation and is reserved for stable integrations. No stable version has been tagged. VCPDFR numbering is independent of upstream.

Start with the [source audit and architecture](docs/architecture.md), [build guide](docs/build.md) and [test protocol](docs/testing.md). Target compatibility is VODKA 0.8.1 with VISE 0.9.1. Report reproducible problems through [Issues](https://github.com/Fegke12/leonida-patrol/issues). Remove personal paths and never upload game binaries or story saves.
