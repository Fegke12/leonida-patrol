# VCPDFR · Vice City Police Department First Response

[Русский](README.ru.md) · [Roadmap](ROADMAP.md) · [Contributing](CONTRIBUTING.md) · [Changes](CHANGELOG.md)

VCPDFR aims to build a police simulation for GTA VI with bilingual interfaces, dispatch, records and career progression. LSPDFR is a design reference. All gameplay milestones are proposals.

## Current status

A private installation snapshot has been [audited](docs/recovery.md). The development branch contains the display adapter, installer logic and tests. The test payload is private pending upstream license verification. No in-game validation or stable release yet.

The requested baseline is [Leonida Patrol by Zockernext](https://github.com/Zockernext/leonida-patrol), v1.1.10. Its exact version, license and history are pending verification. No ownership of upstream code or assets is claimed.

## Development

Use [develop](https://github.com/Fegke12/leonida-patrol/tree/develop) for work in progress. Main holds reviewed documentation and is reserved for stable integrations. No stable version has been tagged. VCPDFR numbering is independent of upstream.

Start with the [source audit and architecture](docs/architecture.md), [build guide](docs/build.md) and [test protocol](docs/testing.md). Target compatibility is VODKA 0.8.1 with VISE 0.9.1. Report reproducible problems through [Issues](https://github.com/Fegke12/leonida-patrol/issues). Remove personal paths and never upload game binaries or story saves.
