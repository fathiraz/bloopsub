# ADR 0001 — Use a bounded in-memory Blood engine

Accepted. Bloopsub runs as one native process. A single event loop owns the broker and serves gRPC, unary REST and `/healthz` on the same listener. It defaults to loopback and needs neither credentials, an external broker nor a JVM.

The [server](../../server/README.md) uses Blood’s `http` package for HTTP/1.1 parsing and HTTP/2 connections and `grpc` for RPC framing and status. Requests can wait for messages while other streams publish and acknowledge. The broker receives a clock from its caller. Its production package and the protocol package cannot provide host services.

The logical broker budget is 64 MiB. Admission accounts for fan-out before mutating state. This bounds retained data, while transport buffers and allocator overhead also contribute to process memory. A restart discards all resources. Discard old ACK IDs after restart because IDs can repeat.

[Compatibility](../compatibility.md) records where this design differs from Java emulator 0.8.38, including loopback-only push, OIDC and seek history. The [feature inventory](../features-gap.md) links specific observations to regression tests.
