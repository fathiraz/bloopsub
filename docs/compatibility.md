# Pub/Sub compatibility evidence

## Running Bloopsub

Build with Blood 0.0.28, Clang 16+ and the packages pinned in `package.lock`.

```sh
blood pkg fetch
mkdir -p target
blood --frozen build bloopsub.app.main --release -o target/bloopsub
./target/bloopsub start --host-port=127.0.0.1:8085
```

The server defaults to 127.0.0.1:8085. Port 0 selects a free port and prints
the bound address on stderr. The CLI supports `start`
with `--host-port`, `--project` and `--setup`, `env-init` with `--host-port` and `--shell`,
`--help` and `--version`. Usage errors exit 2, and runtime failures such as an
occupied port exit 1, both with a `bloopsub: ` message on stderr. SIGINT and
SIGTERM exit 0. See the [process checks](research/evidence/cli.md).
State lasts until shutdown.

`bloopsub start --setup FILE` is a bloopsub extension; the Java emulator has no such flag.
FILE is one JSON object, `{"topics":[...],"subscriptions":[...]}`, where each element is the REST JSON of that
resource with its full resource name. Before anything is announced, bloopsub creates every topic and then every
subscription through the same checks as the API, so the order of the entries does not matter. An entry the API would
refuse (a duplicate, a missing topic or dead-letter topic, an unknown field) or a file that is unreadable or not valid
JSON stops the start: stderr gets `bloopsub: setup FILE: <entry>: <reason>` when one entry is the problem, or `bloopsub: setup FILE: <reason>` when the whole file is (unreadable, not valid JSON, an unknown or repeated key, text after the closing brace), the exit code is 1 and nothing is served.
Every entry needs a `name`; an entry without one is refused instead of being given a generated name.
Without the flag nothing changes.

`GET /bloopsub/stats?project=P` is also a bloopsub extension that the Java emulator does not have. It is served on the
same listener as `/healthz`, is never under `/v1`, and answers
`{"subscriptions":[{"name":"projects/P/subscriptions/S","backlog":N}]}` with each subscription of project `P`, sorted by
name, and the messages it still holds: queued, parked behind an ordering key, leased or waiting to be redelivered. It
carries names and counts only. A missing `project` is a 400 and any method but GET is a 405 with `Allow: GET`.

OpenTelemetry export is a bloopsub extension that the Java emulator does not have, and it is off unless an
`OTEL_EXPORTER_OTLP_*` variable has a value. It never changes what a client sees. When it is on, bloopsub posts OTLP
over plain HTTP to a collector on `127.0.0.1` or `localhost` (`localhost` is sent as `127.0.0.1`): spans named `publish`,
`deliver` and `settle`, joined to the publisher's trace through its `googclient_traceparent` attribute, and the metrics
`bloopsub.messages.published`, `bloopsub.messages.delivered`, `bloopsub.messages.settled` (with an outcome: `acked`, `nacked` or `expired` for how a delivery ended, and
`dead_lettered` for a message forwarded to its dead-letter topic, counted on top of its last delivery, which ended as
`nacked` or `expired`) and `bloopsub.subscription.backlog`, the latest snapshot the server took, which is at most one
metric interval old and never taken more than once a second. Spans and metrics carry names, message IDs, sizes and counts, never message data,
attribute values or push URLs. Any other host, gRPC or an IPv6 address turns telemetry off, and an unusable metrics
setting (`http/json`, which only traces support, or a bad `OTEL_METRIC_EXPORT_INTERVAL`) turns metrics off and keeps
spans; each prints one line on stderr and the server starts anyway. One export waits at most 2 s, whatever
`OTEL_EXPORTER_OTLP_TIMEOUT` says. Events go through a queue of 2,048 and the rest are dropped, so a slow or silent
collector never slows a publish or a pull.

A single event loop serves HTTP/1.1 and cleartext HTTP/2. The server accepts
gRPC POSTs on HTTP/2 with the gRPC media type. It routes unary REST under
`/v1/` with JSON or no Content-Type. GET and HEAD on `/healthz` return 200.
The HTTP/1.1 handler accepts fixed-length and chunked bodies.
REST uses Java's JSON layout and error envelope. [144 recorded cases](research/evidence/2026-12-30-rest-parity.md)
matched the Java emulator in status, Content-Type and body bytes. Like Java,
request bodies may use single-quoted strings and `\'` escapes, and `updateMask`
accepts snake_case field paths. Unquoted names,
which Java also accepts, are rejected. Each protobuf field accepts its JSON
name or its original name. Sending both spellings after setting a value returns
HTTP 400. A leading null or an implicit scalar default such as zero leaves the
field unset, so the second spelling can still supply a value. Query parameters that are not fields of
the request, such as `$alt` and `prettyPrint`, are ignored as on Java.

- Topic and subscription create, get, list, update and delete, ListTopicSubscriptions,
  Publish, Pull, Acknowledge, ModifyAckDeadline, ModifyPushConfig, StreamingPull, snapshot create, get, list and delete, ListTopicSnapshots, Seek and all ten SchemaService calls share broker state.
  UpdateSnapshot, DetachSubscription and IAM return UNIMPLEMENTED, as on Java. See [remaining gaps](features-gap.md).
- List pages use Java's tokens: the next page's first name. Bloopsub rejects a
  negative page size and a token that is not a name in the list's scope with
  INVALID_ARGUMENT. Java ignores both and lists from the start.
- Deleting a topic detaches its subscriptions, which then show
  `_deleted-topic_`, as on Java. A recreated topic starts with none.
- A subscription created without a name gets `sub-<n>` in its topic's project,
  skipping taken names. Recreating a deleted subscription starts a new
  generation. Ack IDs have the form `<generation>.<sha256_hex(sub_name)>-<seq>`,
  using a broker-wide monotonic sequence number so nacked, expired, or
  old-generation IDs on a recreated same-name subscription no-op cleanly (as on
  Java), while foreign subscription IDs fail `INVALID_ARGUMENT` `"Invalid ack id"`
  atomically without echoing the foreign subscription's name. Ack IDs are
  deterministic. After a restart, the same subscription and lease sequence
  can reuse an ID on both Bloopsub and Java. Discard outstanding ACKs when
  restarting the emulator. Replaying an old ACK can settle a new message.
- Bloopsub requires an ack deadline of 0 (meaning 10 s) or 10–600 s. Java also
  stores 1–9 s. UpdateTopic accepts `message_retention_duration`,
  `schema_settings` and its four fields, `ingestion_data_source_settings` and
  `message_transforms`. UpdateSubscription accepts `ack_deadline_seconds`,
  `retain_acked_messages`, `message_retention_duration`,
  `enable_exactly_once_delivery`, and `retry_policy`, `push_config`,
  `dead_letter_policy` and `message_transforms` (set, or clear when omitted).
  Other masks fail with Java's exact `INVALID_ARGUMENT` messages.
- Publish checks run in Java's order, with Java's messages: request size
  (before any name check), topic name, topic existence, message count, empty
  messages, then the state budget. A rejected batch changes nothing and uses no message IDs. Java
  spends IDs on rejected batches.
- A unary or REST Pull parked on a deleted subscription waits until its own
  deadline. A REST Pull then answers 200 `{}` after 90 seconds, as on Java.
  An ordinary empty unary gRPC Pull without `grpc-timeout` caps waiting at
  30 seconds and answers empty `PullResponse` (`OK`).
  A StreamingPull on a deleted subscription ends with NOT_FOUND, and a waiter
  never moves to a subscription recreated under the same name.
- An idle Pull or stream can wake on a publish over a separate connection or
  when ACK, nack, or lease expiry releases credit. StreamingPull enforces
  1,000 active leases per stream (or a lower positive client count limit),
  client byte credit with a singleton exception when the stream has no live
  leases, and 256 logical bytes per additional concurrent stream on the same
  subscription. Follow-up stream frames reject initialization fields
  (`subscription`, flow limits, `protocol_version`), validate all controls
  atomically, and let ACK win over an overlapping deadline change.
  Half-close, cancel, and disconnect preserve committed leases until expiry,
  and reconnect does not transfer a session.
  A timeout before the first stream message sends HTTP/2 CANCEL, as observed
  on Java 0.8.38. The [SDK smoke test](research/evidence/sdk-smoke.md)
  exercised a real streaming subscriber.
- Delivered messages hold active leases tracked in an indexed `std.sys.TimerHeap`
  and stay charged against the 64 MiB logical budget until every referencing
  subscription settles (ACK or deletion). Each subscription allows up to
  10,000 active leases. Lease expiry runs both on the reactor poll deadline and
  at the start of delivery/control RPCs so late controls cannot settle expired
  leases. `ModifyAckDeadline` accepts `0` (immediate nack) through `600` s;
  values above `600` fail `INVALID_ARGUMENT` (Java 0.8.38 accepts `601`).
  `Pull` rejects `max_messages < 0` with `INVALID_ARGUMENT` (Java answers `200 {}`).
  Batch Pull responses stop at 4 MiB for multiple messages and reject a single
  message exceeding 11 MiB (`11_534_336` bytes) without leasing it.
- Pull and push subscriptions support attribute filters (`=`, `!=`, `:`, `hasPrefix`,
  `AND`/`OR` without ungrouped mixes, `NOT`/`-`, quoted keys, literal backslash
  matching, 256-byte cap), compiled at creation and evaluated at publish time so
  nonmatching messages charge zero delivery state. Invalid filters return
  `INVALID_ARGUMENT` (Java 0.8.38 returns `500 UNKNOWN` for empty `hasPrefix` and
  accepts >256-byte filters).
- Subscriptions with `enable_message_ordering: true` block additional pulls for
  a non-empty `ordering_key` while an earlier lease for that key is active,
  allow other keys and same-batch messages to proceed, and requeue nacked or
  expired messages to the back of the FIFO queue (matching Java 0.8.38 on Pull).
  Bloopsub applies this blocking uniformly to both `Pull` and `StreamingPull`
  (Java 0.8.38 enforces it on unary `Pull` only) and preserves FIFO order across
  keys in a single batch (Java regroups by key).
- `retry_policy` defaults omitted bounds to `10s`/`600s`, preserves explicit
  `0s` and fractional nanoseconds, validates `0s <= min <= max <= 600s` with
  Java's exact messages, and schedules deterministic exponential backoff
  `min(max, min * 2^(failures - 2))` starting after the 2nd failure (both nack
  and lease expiry) on the shared `TimerHeap`. Java 0.8.38 adds a ~1–2 s floor
  even for `0s/0s`; Bloopsub honors `0s` immediately.
- Push delivery is configured through CreateSubscription, UpdateSubscription or
  ModifyPushConfig. Responses 200, 201 and 204 acknowledge the message, as on
  Java. Any other status or a failed request is retried after at least 1 s.
  The wrapped JSON body carries both spellings of the message ID and publish
  time and, like Java, omits `orderingKey` and `deliveryAttempt`. OIDC settings
  are stored, but neither server sends an authorization header.
- Bloopsub accepts push endpoints only when its own listener is on loopback, and
  only plain `http` URLs on a loopback IP or `localhost` (always `127.0.0.1`).
  An endpoint on Bloopsub's own address and port is rejected with
  `INVALID_ARGUMENT`. Java accepts HTTPS, remote hosts and its own address.
  Bloopsub treats redirects as failures, while Java followed a 302. Bloopsub allows
  one callback per subscription and four overall, and abandons a callback
  after 2 s. Java was still waiting on a callback that took 6 s. Changing
  `push_config` cancels the callback in flight without counting an attempt.
- `noWrapper` sends the raw bytes. With `writeMetadata`, attributes and the
  `x-goog-*` metadata become headers. Bloopsub drops attributes named `x-goog-*`,
  `proxy-*`, `host`, `connection`, `authorization`, `cookie`, `content-length`,
  `content-type`, `content-encoding`, `transfer-encoding`, `expect`, `upgrade`,
  `te`, `trailer`, `keep-alive`, `origin`, `referer` and `user-agent`, so the
  raw body keeps `Content-Type: application/x-www-form-urlencoded`. Java
  forwards most of these, including `Content-Type`, `Content-Encoding`,
  `Referer`, `User-Agent`, `Authorization` and `Cookie`. Bloopsub rejects a publish
  or push change with `RESOURCE_EXHAUSTED` when a message would exceed 8 KiB of
  metadata headers, a 32 MiB wrapped body or the 11 MiB single-message limit.
- `dead_letter_policy` requires an existing topic (`NOT_FOUND` otherwise) and
  5–100 attempts, defaulting to 5, with Java's `OUT_OF_RANGE` messages. Each
  nack, expiry or failed callback counts once, and Pull reports
  `delivery_attempt`. The forwarded copy gets a new ID, a new publish time and
  the four `CloudPubSubDeadLetterSource*` attributes. As a Bloopsub policy, a
  message that cannot be forwarded (deleted target, no matching subscriber or
  full budget) stays charged and is retried when capacity or subscriptions
  change. A target equal to the source topic, or a second hop of an
  already forwarded message, is held until its subscription is deleted.
- Snapshots can be created, read, listed and deleted, and listed by topic.
  UpdateSnapshot is `UNIMPLEMENTED` and labels are ignored, as on Java. A
  snapshot expires 7 days after its oldest unacknowledged message, or after
  creation when there is none. Creating one with under an hour left, or
  seeking to an expired one, fails `FAILED_PRECONDITION`. Snapshots outlive
  their subscription and topic. A malformed project in ListSnapshots is
  `INVALID_ARGUMENT`; Java answers `UNKNOWN`.
- Seek replaces a subscription's backlog in publish order, cancels its leases
  so older ack IDs do nothing, and resets delivery attempts. A time seek
  acknowledges messages published before that time. A snapshot seek works on
  any subscription of the same topic name. Ordered subscriptions reject time
  seeks with `UNIMPLEMENTED` and snapshots of unordered subscriptions with
  `FAILED_PRECONDITION`. Dead letters waiting to be forwarded stay pending
  and are left out of snapshots and seeks.
- Java keeps every message forever. Bloopsub keeps a message only while something
  can replay it: a snapshot holds its source's unacknowledged messages, and a
  topic with snapshots keeps what is published after the oldest one. Seeking
  the source subscription matches Java. Seeking another subscription does not
  bring back messages from before the snapshot that the source did not hold,
  such as ones its filter excluded.
- `message_retention_duration` must be 10 minutes to 31 days. Neither server
  expires messages by age. With `retain_acked_messages`, acknowledged and
  dead-lettered messages stay available to later time seeks. A subscription
  created on a topic with retention keeps every message it receives. Only a
  topic created with retention delivers earlier messages to new
  subscriptions. An omitted duration in an update means 7 days for a
  subscription and 31 days for a topic. Retained history counts against the
  64 MiB budget until its topic, subscription or snapshot is deleted, and a
  full budget rejects the publish, snapshot, seek or subscription atomically.
  Use isolated test projects.
- Avro schemas support every SchemaService call. Protobuf schemas are
  `UNIMPLEMENTED`. A commit fails once a schema has 20 revisions; a rollback
  adds another even then, as on Java. `<name>@<revision>` selects one
  revision. Revision IDs count up and creation times come from the wall
  clock, where Java uses random IDs and a clock near 1970.
- A topic with `schema_settings` accepts a message only if a revision in its
  range matches, newest first, and stamps `googclient_schemaname`,
  `googclient_schemaencoding` and `googclient_schemarevisionid` before
  filtering. One mismatch rejects the batch. A dead letter the target's
  schema rejects stays held. Deleting a schema or revision marks topics and
  stored messages `_deleted-schema_` or `_deleted-schema-revision_`. Schemas
  and that rewriting count against the budget.
- The validator covers every Avro type in JSON and binary. It is stricter
  than Java's Apache Avro: it rejects trailing bytes, binary booleans other
  than 0 or 1, invalid UTF-8 in binary strings, out-of-range varints, JSON
  integers written as `1.0`, JSON bytes above U+00FF, and invalid enum or
  fixed defaults. Nesting stops at 128 levels and one check visits at most
  about a million values plus eight per input byte.
- With `enable_exactly_once_delivery`, stale ack IDs fail `INVALID_ARGUMENT`
  with `EXACTLY_ONCE_ACKID_FAILURE` details over gRPC, and live IDs in the
  same call still apply. On ordered subscriptions each key's acks must follow
  delivery order. Streams report the flag and attach confirmations to the
  next delivery after a failure. Bloopsub omits the properties Java sends on
  other streams. Bloopsub charges pending confirmations against the broker
  budget and flushes more than 1,000 without waiting for another delivery.
  A blocked flush, a frame with more than 10,000 combined ACK and deadline
  IDs, or insufficient confirmation space causes further exactly-once
  controls with IDs to fail with `RESOURCE_EXHAUSTED` before settlement.
- A stream opened with `protocol_version` 1 or higher gets an empty reply to
  each frame without ack or deadline IDs. Bloopsub merges a burst into one reply.
- Ingestion and transform settings are validated and stored but never run.
  Export, KMS, storage policy, tag, expiry and Analytics Hub settings are
  only stored. Bloopsub also stores `bigtable_config` and `compression`
  transforms, which Java 0.8.38 does not know.
- A subscription created with `detached: true` refuses delivery calls and is
  left out of ListTopicSubscriptions, as on Java. Bloopsub queues nothing for it;
  Java still queues and pushes.
- Neither server keeps topics, subscriptions or messages across a restart.
- The transport caps gRPC messages and REST bodies at 32 MiB. The broker
  allows up to 1,000 messages and 11,000,000 encoded bytes in a Publish.
  [Size tests](../tests/compat/limits_tests.blood) cover the exact boundary
  and a 9 MiB delivery to default and tuned clients. The default 4 MiB client
  rejects that delivery. A 32 MiB client receives the original bytes.
- Bloopsub serves up to 200 clients at once. It closes a client that holds a
  half-sent request, an unread reply or a reply it stopped granting flow-control
  credit for, for 60 seconds. At the cap it closes the idle client that has been
  quiet the longest, and refuses a new client only when every client is busy.
  Each client may hold up to 64 MiB of unfinished requests, so a full house of
  large uploads could hold about 12.5 GiB.

## Run the compatibility suite

Use a fresh loopback instance of Bloopsub or Java emulator 0.8.38. To start the
Java reference with an empty data directory, run

```sh
gcloud beta emulators pubsub start --host-port=127.0.0.1:18753 --data-dir="$(mktemp -d)"
```

The common suite includes the [push and dead-letter workflows](../tests/compat/local_workflow_tests.blood).
Start the callback receiver in another terminal from the repository root.
It prints its loopback URL.

```sh
mkdir -p target
blood --frozen build bloopsub.tests.callback.main -o target/callback
./target/callback "$PWD/target/receipts.jsonl"
```

In the test shell, enter the printed URL when prompted. Set the endpoint to
`127.0.0.1:18753` for the Java run. Required mode fails if the endpoint is
missing or invalid. Disabling the verdict cache makes each run contact the
server again.

```sh
read -r PUBSUB_TEST_CALLBACK_BASE_URL
export PUBSUB_TEST_CALLBACK_BASE_URL PUBSUB_TEST_CALLBACK_LOG="$PWD/target/receipts.jsonl"
export PUBSUB_TEST_REQUIRED=1 PUBSUB_TEST_ENDPOINT=127.0.0.1:8085
export BLOOD_NO_VERDICT_CACHE=1
blood --frozen test -k compat --timeout 180
```

For Bloopsub only, run `blood --frozen test -k 'local callback' --timeout 180`
with the same variables to check redirect refusal and timeout handling.
The offline suite alone cannot establish live compatibility.

See the [feature inventory](features-gap.md) and [original reference probes](research/evidence/index.md).
