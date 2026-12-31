# Pub/Sub SDK smoke test, 2026-12-30

This historical run predates the packaged binary. The unmodified Python client ran in a disposable virtual environment. Each run
used a new project, a topic and a pull subscription. The subscriber opened a
stream, the publisher sent two distinct payloads, and the callback collected
both and called `ack()`. Assertions checked distinct publish IDs and the two
received payloads regardless of order. This verifies client interoperability.
It does not establish lease expiry, ACK persistence or redelivery behavior.

## Java emulator 0.8.38

```text
google-cloud-pubsub 2.44.1 endpoint 127.0.0.1:18753
published 2 distinct ids
streamed and acknowledged ['first', 'second']
```

## Historical Blood build

```text
google-cloud-pubsub 2.44.1 endpoint 127.0.0.1:55952
published 2 distinct ids
streamed and acknowledged ['first', 'second']
```

Each process used only `PUBSUB_EMULATOR_HOST` to select the endpoint. Both
exited successfully. The repeatable compatibility tests use Blood.
