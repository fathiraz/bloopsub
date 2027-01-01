# ADR 0002 — Keep bloopsub's extras out of the server binary

Accepted. Bloopsub's server stays what it is: one native process that serves the Pub/Sub API and `/healthz`, with no native-library linking. Everything beyond the emulator API is an extra, and an extra must not change what a client of the Java emulator sees.

- **Saved setup.** `bloopsub start --setup FILE` creates topics and subscriptions from a JSON file before the server reports that it is listening. It needs only a file read and the broker's own create calls. Without the flag nothing changes.
- **Stats route.** `GET /bloopsub/stats?project=P` on the same listener answers each subscription's backlog. It sits outside `/v1`, takes GET only, and carries names and counts, never message data.
- **Terminal browser.** `bloopsub-tui` is a separate binary, built from the `tui` package. It is the only package that uses the `tui` and `terminal` packages, which need `Env` and foreign-function access, so the server binary has neither. Those two grants belong to that one package and are approved in its `package.blood`. The tool talks to any Pub/Sub emulator over gRPC; the backlog column needs the stats route and shows a dash against the Java emulator.

The browser reads and publishes like any client. Peeking leases messages and hands them straight back with an ack deadline of 0, so each peek counts as a delivery attempt, and the tool asks first on a subscription with a dead-letter policy. It also saves a project's setup (`bloopsub-tui save FILE`), in the format `start --setup` reads. It builds in CI and is not yet a release asset.
