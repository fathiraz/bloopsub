# Changelog

## [0.1.1](https://github.com/fathiraz/bloopsub/compare/v0.1.0...v0.1.1) (2026-12-31)


### Bug Fixes

* drop the launch film noise bed and publish the quieter cut ([fa10ca2](https://github.com/fathiraz/bloopsub/commit/fa10ca23e647535a5b6a6cdb47564dd6d336dcb9))

## v0.1.0

First public release of bloopsub, an in-memory Google Pub/Sub emulator written in Blood.

- Use your existing SDK, project ID and `PUBSUB_EMULATOR_HOST`. One loopback listener serves gRPC and REST.
- Run local pull, streaming and push workflows with filters, ordering keys, retries, dead-letter policies, schemas, snapshots and seek. See the [compatibility guide](https://fathiraz.github.io/bloopsub/docs/compatibility.html) for differences from the Java emulator and managed Pub/Sub.
- Download native executables for macOS arm64 (macOS 15 or later) and Linux x86-64 with SHA-256 checksums.

The executable prints `bloopsub (devel)` with `--version` in this release.

[Release downloads](https://github.com/fathiraz/bloopsub/releases/tag/v0.1.0)
