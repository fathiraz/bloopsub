# Changelog

## [0.1.2](https://github.com/fathiraz/bloopsub/compare/v0.1.1...v0.1.2) (2027-01-01)


### Bug Fixes

* **broker:** batch streaming nacks and regroup freed keys in one pass ([76390bc](https://github.com/fathiraz/bloopsub/commit/76390bce0283cde775b57d4dc8bc485caf10742e))
* **broker:** keep a push retry first when ordered messages are restored ([e1618fe](https://github.com/fathiraz/bloopsub/commit/e1618fe13a53e31233d3b10ad2f39a416cfd2aa8))
* **broker:** keep publish order across keys when parked messages return ([47af735](https://github.com/fathiraz/bloopsub/commit/47af735e3dcf159e61769dd1a5c6c99641e760a0))
* **broker:** restore parked ordered messages once per ack, nack or expiry batch ([8df3467](https://github.com/fathiraz/bloopsub/commit/8df3467b481fb40b408eaa5c35196c0010f3a9ff))
* **broker:** skip dead letters whose destination has no subscriber ([60df946](https://github.com/fathiraz/bloopsub/commit/60df946d168dc8f1d45ac46160e2c267e5438931))
* **broker:** stop rescanning blocked ordered backlogs every turn ([ecd0b8e](https://github.com/fathiraz/bloopsub/commit/ecd0b8ef7e1fa00a8e3c8c99fccf487890f0d32d))
* report the release version from --version ([354c54f](https://github.com/fathiraz/bloopsub/commit/354c54f9777cf81ab92379b8a1f2cc66345415c2))
* **server:** cap buffered request bytes per connection ([8b5831c](https://github.com/fathiraz/bloopsub/commit/8b5831c3a7d51e34fa8ec7685360d1a98307384b))
* **server:** cap clients and close stalled connections ([8fc62a0](https://github.com/fathiraz/bloopsub/commit/8fc62a03d8a175f3c7c8e4f06bc3260e81ad378e))
* **server:** close connections whose h2 response stops moving ([43ac8e4](https://github.com/fathiraz/bloopsub/commit/43ac8e45dc86b374ec6537d97215e03cb2ffadc5))
* **server:** close three gaps found in review ([18b7f4d](https://github.com/fathiraz/bloopsub/commit/18b7f4d2f3ecf8de3fa233309ca5e9242dc70223))
* **server:** consume pipelined requests once per pass ([e16e844](https://github.com/fathiraz/bloopsub/commit/e16e84493d85f6ffd36456fceb77c192517355b1))
* **server:** free the longest-idle connection when the client cap is reached ([c311b83](https://github.com/fathiraz/bloopsub/commit/c311b83fa86ecba7d59d7da3f143b45b246ae05d))
* **server:** register a newcomer before evicting for it, and serve ready clients first ([0734e94](https://github.com/fathiraz/bloopsub/commit/0734e94b383351d6387aed1d119eebc856fc54a8))
* **server:** reset only the stream whose send failed ([dee6f12](https://github.com/fathiraz/bloopsub/commit/dee6f121a196fa01e1c572e6d45af8f04d52b606))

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
