# Pub/Sub bindings

The [Blood generator](../../tools/bindings.blood) reads the checked-in
[protocol files](../../proto/) and verifies their [SHA-256 hashes](../../proto/SHA256SUMS).
From the repository root, run the read-only check with Blood 0.0.26 and the
locked packages installed.

```sh
blood --frozen run bloopsub.tools.bindings.main -- check
```

After changing the pinned inputs or generator, regenerate and check the diff.

```sh
blood --frozen run bloopsub.tools.bindings.main -- write
blood --frozen run bloopsub.tools.bindings.main -- check
git diff -- api/gen
```

Keep the generated package in place when running `blood --frozen run`.
Blood cannot load an empty `google.pubsub` package. To recreate all outputs
from scratch, first build the generator in an intact checkout with
`blood --frozen build bloopsub.tools.bindings.main -o target/bindings`. Run that
binary with `write` from the destination root containing `proto/` and
`api/gen/google/package.blood`.

The generator extracts HTTP routes before removing option-only API imports
for `proto.gen`. It writes protobuf codecs, gRPC method descriptors, the manifest,
`routes.blood` and `json_types.blood`. Keep `google/package.blood` under manual
control. The check fails on stale, missing or unexpected generated files.

The Pub/Sub and schema contracts come from [googleapis at 25fb8ea](https://github.com/googleapis/googleapis/tree/25fb8ea2d4bfa8fd41e24b28029e34a4adc35db0/google/pubsub/v1).
The well-known types come from [Protocol Buffers v29.3](https://github.com/protocolbuffers/protobuf/tree/v29.3/src/google/protobuf).
See [NOTICE](../../NOTICE) for licenses.
