# Feature benchmarks

Compare bloopsub against Java emulator 0.8.38. [Feature IDs](features-gap.md) identify the contract for each trial.

The [Java probe log](research/evidence/2026-12-30-java-inventory.md), [REST comparison](research/evidence/2026-12-30-rest-parity.md) and [reference fixtures](research/evidence/index.md) describe the comparison target.

## Protocol

One Blood client drives both servers in turn on the same host, as ordinary processes on loopback with fresh projects and no resource limits. Each pair alternates which server runs first. Every trial validates responses and deliveries. Comparisons use the median of at least three matched pairs; latencies are nearest-rank percentiles within a trial.

| Profile | Parameters |
|---|---|
| Smoke | 100 messages of 1 KiB in batches of 10, run offline with the test suite and as a 3-second warm-up before measured suites |
| Finite | 1,000 messages of 1 KiB in batches of 100. Publish, drain and ACK every ID |
| Sustained | Warm for 5 seconds, count fully settled work in 30 seconds |
| Size | 128 bytes, 1 MiB, 9 MiB and the 11,000,000 encoded byte boundary |
| Concurrency | 1, 10 and 100 clients |
| Startup | 30 alternating pairs per probe from process spawn. First HTTP 200 for GET /v1/projects/demo/topics and first successful gRPC ListTopics use separate processes. Java includes gcloud. |
| Process | 5 seconds idle RSS and CPU, peak and recovery after load, binary and jar size |

Improvement is 100 × (Blood − Java) / Java for rates and 100 × (Java − Blood) / Java for costs. Negative values are regressions. A failed trial, a timeout or mismatched inputs leaves the whole suite without figures. A zero Java median and timings governed by retry policy carry no ratio. Unsupported methods compare rejection latency. There is no minimum speedup.

`docs/research/benchmarks/<ID>/` holds `manifest.json`, the raw trials in `java.json` and `blood.json`, and `comparison.json`. The [runner](../tests/benchmark/README.md) generates everything below.

## Dashboard

### Features

| ID | Metric | Java | Blood | Improvement | Status / evidence |
|---|---|---:|---:|---:|---|
| SCH-01 | CommitSchema p50 ms | 0.480 | 0.212 | 55.9% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| SCH-02 | CreateSchema p50 ms | 0.540 | 0.215 | 60.1% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| SCH-03 | DeleteSchema p50 ms | 0.604 | 0.209 | 65.5% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| SCH-04 | DeleteSchemaRevision p50 ms | 0.430 | 0.207 | 51.9% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| SCH-05 | GetSchema p50 ms | 0.404 | 0.206 | 49.1% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| SCH-06 | ListSchemas p50 ms (50 schemas) | 0.571 | 0.285 | 50.1% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| SCH-07 | ListSchemaRevisions p50 ms | 0.407 | 0.206 | 49.3% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| SCH-08 | RollbackSchema p50 ms | 0.467 | 0.212 | 54.8% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| SCH-09 | ValidateSchema p50 ms | 0.490 | 0.209 | 57.4% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| SCH-10 | ValidateMessage p50 ms | 0.436 | 0.206 | 52.8% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| SNAP-01 | CreateSnapshot p50 ms | 0.547 | 0.276 | 49.6% | [Trials](research/benchmarks/REPLAY/comparison.json) |
| SNAP-02 | DeleteSnapshot p50 ms | 0.467 | 0.257 | 44.9% | [Trials](research/benchmarks/REPLAY/comparison.json) |
| SNAP-03 | GetSnapshot p50 ms | 0.405 | 0.207 | 49.0% | [Trials](research/benchmarks/REPLAY/comparison.json) |
| IAM-01 | INVALID_ARGUMENT rejection p50 ms | 0.335 | 0.147 | 56.1% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| SNAP-04 | ListSnapshots p50 ms (50 snapshots) | 0.525 | 0.230 | 56.1% | [Trials](research/benchmarks/REPLAY/comparison.json) |
| SNAP-05 | UNIMPLEMENTED rejection p50 ms | 0.357 | 0.149 | 58.2% | [Trials](research/benchmarks/REPLAY/comparison.json) |
| IAM-02 | INVALID_ARGUMENT rejection p50 ms | 0.336 | 0.147 | 56.3% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| IAM-03 | INVALID_ARGUMENT rejection p50 ms | 0.340 | 0.147 | 56.8% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| ACK-01 | Acknowledge p50 ms | 0.422 | 0.207 | 50.8% | [Trials](research/benchmarks/DELIVERY/comparison.json) |
| SUB-01 | CreateSubscription p50 ms | 0.487 | 0.206 | 57.7% | [Trials](research/benchmarks/META/comparison.json) |
| SUB-02 | DeleteSubscription p50 ms | 0.493 | 0.208 | 57.7% | [Trials](research/benchmarks/META/comparison.json) |
| DET-01 | UNIMPLEMENTED rejection p50 ms | 0.340 | 0.147 | 56.8% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| SUB-03 | GetSubscription p50 ms | 0.401 | 0.206 | 48.6% | [Trials](research/benchmarks/META/comparison.json) |
| IAM-04 | UNIMPLEMENTED rejection p50 ms | 0.343 | 0.146 | 57.4% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| SUB-04 | ListSubscriptions p50 ms | 0.473 | 0.236 | 50.1% | [Trials](research/benchmarks/META/comparison.json) |
| ACK-02 | ModifyAckDeadline p50 ms | 0.446 | 0.207 | 53.6% | [Trials](research/benchmarks/DELIVERY/comparison.json) |
| PUSH-01 | ModifyPushConfig median ms | 2.335 | 0.459 | 80.4% | [Trials](research/benchmarks/PUSH/comparison.json) |
| SUB-05 | UpdateSubscription p50 ms | 0.413 | 0.206 | 50.1% | [Trials](research/benchmarks/META/comparison.json) |
| PULL-01 | Pull p50 ms | 0.437 | 0.208 | 52.3% | [Trials](research/benchmarks/DELIVERY/comparison.json) |
| SEEK-01 | Snapshot seek + replay msg/s | 61292 | 96089 | 56.8% | [Trials](research/benchmarks/REPLAY/comparison.json) |
| IAM-05 | UNIMPLEMENTED rejection p50 ms | 0.338 | 0.146 | 56.7% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| IAM-06 | UNIMPLEMENTED rejection p50 ms | 0.339 | 0.146 | 57.0% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| TOP-01 | CreateTopic p50 ms | 0.411 | 0.208 | 49.4% | [Trials](research/benchmarks/META/comparison.json) |
| TOP-02 | DeleteTopic p50 ms | 0.419 | 0.207 | 50.6% | [Trials](research/benchmarks/META/comparison.json) |
| TOP-03 | GetTopic p50 ms | 0.402 | 0.215 | 46.5% | [Trials](research/benchmarks/META/comparison.json) |
| IAM-07 | UNIMPLEMENTED rejection p50 ms | 0.348 | 0.146 | 58.1% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| TOP-04 | ListTopics p50 ms | 0.427 | 0.227 | 46.9% | [Trials](research/benchmarks/META/comparison.json) |
| TOP-05 | UpdateTopic p50 ms | 0.420 | 0.212 | 49.6% | [Trials](research/benchmarks/META/comparison.json) |
| PUB-01 | Publish msg/s (1 KiB) | 117129 | 187004 | 59.7% | [Trials](research/benchmarks/FINITE/comparison.json) |
| IAM-08 | UNIMPLEMENTED rejection p50 ms | 0.348 | 0.146 | 58.1% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| IAM-09 | UNIMPLEMENTED rejection p50 ms | 0.341 | 0.145 | 57.6% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| SNAP-06 | ListTopicSnapshots p50 ms (50 snapshots) | 0.519 | 0.215 | 58.5% | [Trials](research/benchmarks/REPLAY/comparison.json) |
| TOP-06 | ListTopicSubscriptions p50 ms | 0.496 | 0.214 | 56.8% | [Trials](research/benchmarks/META/comparison.json) |
| STR | Finite StreamingPull+inline ACK msg/s | 1627 | 72757 | 4371.9% | [Trials](research/benchmarks/DELIVERY/comparison.json) |
| CLI | First successful ListTopics median ms | 1008.712 | 5.731 | 99.4% | [Trials](research/benchmarks/STARTUP/comparison.json) · 30 starts each |
| NET | gRPC ListTopics p50 ms | 0.840 | 0.299 | 64.4% | [Trials](research/benchmarks/NET/comparison.json) |
| NET | gRPC ListTopics p95 ms | 2.465 | 0.413 | 83.3% | [Trials](research/benchmarks/NET/comparison.json) |
| NET | gRPC ListTopics p99 ms | 5.654 | 0.565 | 90.0% | [Trials](research/benchmarks/NET/comparison.json) |
| NET | REST ListTopics p50 ms | 2.124 | 0.519 | 75.6% | [Trials](research/benchmarks/NET/comparison.json) |
| NET | REST ListTopics p95 ms | 11.098 | 1.382 | 87.5% | [Trials](research/benchmarks/NET/comparison.json) |
| NET | REST ListTopics p99 ms | 16.336 | 4.165 | 74.5% | [Trials](research/benchmarks/NET/comparison.json) |
| META | UpdateTopic retention mask p50 ms | 0.420 | 0.212 | 49.6% | [Trials](research/benchmarks/META/comparison.json) |
| BATCH | Batched publish, pull and ack msg/s | 37832 | 64816 | 71.3% | [Trials](research/benchmarks/FINITE/comparison.json) |
| LEASE | Nack and redeliver cycle p50 ms | 2.282 | 1.042 | 54.3% | [Trials](research/benchmarks/DELIVERY/comparison.json) |
| LEASE | Nack and redeliver cycle p99 ms | 4.637 | 1.302 | 71.9% | [Trials](research/benchmarks/DELIVERY/comparison.json) |
| FIL | Matched+filtered msg/s (50% match, 1 KiB) | 28476 | 50062 | 75.8% | [Trials](research/benchmarks/POLICIES/comparison.json) |
| ORD | Ordered Pull+ACK msg/s (10 keys, 1 KiB) | 23506 | 44462 | 89.2% | [Trials](research/benchmarks/POLICIES/comparison.json) |
| EOD | Exactly-once pull + ACK msg/s | 46355 | 132229 | 185.3% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| PUSH | Wrapped callback median ms | 100.836 | 5.441 | 94.6% | [Trials](research/benchmarks/PUSH/comparison.json) |
| PUSH | Gap before first retry ms | 1027.005 | 1007.539 | — | [Trials](research/benchmarks/PUSH/comparison.json) |
| UNWRAP | Raw callback with metadata median ms | 100.506 | 9.954 | 90.1% | [Trials](research/benchmarks/PUSH/comparison.json) |
| OIDC | Callback median ms with OIDC configured | 101.990 | 9.482 | 90.7% | [Trials](research/benchmarks/PUSH/comparison.json) · no token sent |
| DLQ | Forwarded delivery median ms after 5 failures | 5271.920 | 4045.474 | 23.3% | [Trials](research/benchmarks/PUSH/comparison.json) · 5 attempts on both |
| RETRY | Third attempt wait ms, 0s/0s | 1026 | 0 | — | [Trials](research/benchmarks/POLICIES/comparison.json) · Java adds a floor |
| RETRY | Third attempt wait ms, 1s/4s | 2000 | 1017 | — | [Trials](research/benchmarks/POLICIES/comparison.json) · Java adds a floor |
| HISTORY | Backfilled create + drain msg/s | 56598 | 96832 | 71.1% | [Trials](research/benchmarks/REPLAY/comparison.json) |
| EXP | INVALID_ARGUMENT rejection p50 ms | 0.350 | 0.150 | 57.0% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| SEEK | Time seek + replay msg/s | 55721 | 96444 | 73.1% | [Trials](research/benchmarks/REPLAY/comparison.json) |
| AVRO | Validated JSON publish msg/s | 53179 | 271662 | 410.8% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| AVRO | Validated binary publish msg/s | 114473 | 323432 | 182.5% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| PROTO | UNIMPLEMENTED rejection p50 ms | 0.344 | 0.147 | 57.3% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| BQ | Configured create p50 ms | 0.500 | 0.208 | 58.4% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| GCS | Configured create p50 ms | 0.451 | 0.207 | 54.1% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| BT | Configured create | — | — | — | Comparison unavailable: Java 0.8.38 lacks `bigtable_config` |
| SMT | Configured create p50 ms | 0.409 | 0.206 | 49.7% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| ING | Configured create p50 ms | 0.577 | 0.206 | 64.2% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| PROTECT | Configured create p50 ms | 0.402 | 0.206 | 48.9% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| LINK | Configured create p50 ms | 0.467 | 0.206 | 55.9% | [Trials](research/benchmarks/ADVANCED/comparison.json) |
| DISK | Surviving resources | — | — | — | Neither server persists resources |
| OPS | Managed service only | — | — | — | Cloud-only |
| LIMIT | Peak RSS MiB under load | 557.4 | 36.5 | 93.4% | [Trials](research/benchmarks/PROCESS/comparison.json) |

### Finite

| ID | Metric | Java | Blood | Improvement | Status / evidence |
|---|---|---:|---:|---:|---|
| FINITE | Publish msg/s | 117129 | 187004 | 59.7% | [Trials](research/benchmarks/FINITE/comparison.json) |
| FINITE | Round trip msg/s | 37832 | 64816 | 71.3% | [Trials](research/benchmarks/FINITE/comparison.json) |
| FINITE | Publish to receipt p50 ms | 11.438 | 7.357 | 35.7% | [Trials](research/benchmarks/FINITE/comparison.json) |
| FINITE | Publish to receipt p95 ms | 17.241 | 9.758 | 43.4% | [Trials](research/benchmarks/FINITE/comparison.json) |
| FINITE | Publish to receipt p99 ms | 17.241 | 9.758 | 43.4% | [Trials](research/benchmarks/FINITE/comparison.json) |

### Sustained

| ID | Metric | Java | Blood | Improvement | Status / evidence |
|---|---|---:|---:|---:|---|
| SUSTAINED | Settled msg/s | 37883 | 65720 | 73.5% | [Trials](research/benchmarks/SUSTAINED/comparison.json) |

### Size

| ID | Metric | Java | Blood | Improvement | Status / evidence |
|---|---|---:|---:|---:|---|
| SIZE | 128 B round trip KiB/s | 4951 | 13763 | 178.0% | [Trials](research/benchmarks/SIZE/comparison.json) |
| SIZE | 1 MiB round trip KiB/s | 76745 | 129473 | 68.7% | [Trials](research/benchmarks/SIZE/comparison.json) |
| SIZE | 9 MiB round trip KiB/s | 76136 | 131873 | 73.2% | [Trials](research/benchmarks/SIZE/comparison.json) |
| SIZE | 11,000,000 encoded bytes round trip KiB/s | 76670 | 135000 | 76.1% | [Trials](research/benchmarks/SIZE/comparison.json) |

### Concurrency

| ID | Metric | Java | Blood | Improvement | Status / evidence |
|---|---|---:|---:|---:|---|
| CONCURRENCY | 1 client msg/s | 8809 | 17612 | 99.9% | [Trials](research/benchmarks/CONCURRENCY/comparison.json) |
| CONCURRENCY | 10 clients msg/s | 21776 | 49606 | 127.8% | [Trials](research/benchmarks/CONCURRENCY/comparison.json) |
| CONCURRENCY | 100 clients msg/s | 17667 | 51860 | 193.5% | [Trials](research/benchmarks/CONCURRENCY/comparison.json) |

### Startup

| ID | Metric | Java | Blood | Improvement | Status / evidence |
|---|---|---:|---:|---:|---|
| STARTUP | First successful ListTopics median ms | 1008.712 | 5.731 | 99.4% | [Trials](research/benchmarks/STARTUP/comparison.json) |
| STARTUP | First HTTP 200 median ms | 1155.538 | 5.474 | 99.5% | [Trials](research/benchmarks/STARTUP/comparison.json) · GET /v1/projects/demo/topics |

### Process

| ID | Metric | Java | Blood | Improvement | Status / evidence |
|---|---|---:|---:|---:|---|
| PROCESS | Idle RSS MiB | 127.2 | 3.3 | 97.4% | [Trials](research/benchmarks/PROCESS/comparison.json) |
| PROCESS | Idle CPU % of one core | 0.1 | 0.0 | 100.0% | [Trials](research/benchmarks/PROCESS/comparison.json) |
| PROCESS | gcloud wrapper RSS MiB | 69.9 | 0.0 | — | [Trials](research/benchmarks/PROCESS/comparison.json) · excluded from Java |
| PROCESS | Peak RSS MiB | 557.4 | 36.5 | 93.4% | [Trials](research/benchmarks/PROCESS/comparison.json) |
| PROCESS | CPU under load % of one core | 179.9 | 41.5 | 76.9% | [Trials](research/benchmarks/PROCESS/comparison.json) |
| PROCESS | Recovered RSS MiB | 557.4 | 36.5 | 93.4% | [Trials](research/benchmarks/PROCESS/comparison.json) |
| PROCESS | Binary or jar MiB | 54.5 | 2.8 | 94.9% | [Trials](research/benchmarks/PROCESS/comparison.json) · jar excludes the JVM |

### Runs

Recorded 2026-12-30T20:57:34.61449Z on Darwin arm64, Mac15,12, 8 CPUs, 16 GiB RAM, no resource limits; blood 0.0.26 (#26b18274, store vintage #33f2e756) / Google Cloud SDK 596.0.2 / pubsub-emulator 0.8.38; binary `d0361ec8348b0f61d8ffbda5391061d5e648ade47bc8ecdcf37eefc60358b06e`.

- **NET** ([manifest](research/benchmarks/NET/manifest.json), [Java](research/benchmarks/NET/java.json), [Blood](research/benchmarks/NET/blood.json)). 1,000 empty ListTopics calls per protocol. gRPC reuses one channel; REST timing includes HTTP/1.1 connection setup.
- **META** ([manifest](research/benchmarks/META/manifest.json), [Java](research/benchmarks/META/java.json), [Blood](research/benchmarks/META/blood.json)). \*_ns are medians of 50 calls. Lists hold 50 resources. Updates set topic retention and the subscription ack deadline.
- **DELIVERY** ([manifest](research/benchmarks/DELIVERY/manifest.json), [Java](research/benchmarks/DELIVERY/java.json), [Blood](research/benchmarks/DELIVERY/blood.json)). \*_rate is messages per second for publishing, draining and acknowledging 1,000 x 1 KiB in batches of 100. \*_ns come from 100 single-message publish, pull, nack, redeliver and ack cycles.
- **POLICIES** ([manifest](research/benchmarks/POLICIES/manifest.json), [Java](research/benchmarks/POLICIES/java.json), [Blood](research/benchmarks/POLICIES/blood.json)). \*_rate is messages per second for 1,000 x 1 KiB in batches of 100 through a 50% filter or across 10 ordering keys. retry_\* is the wait in ms for attempts 1-3 under 0s/0s and 1s/4s backoff; Java adds a floor of about 1-2 s, so no ratio is given.
- **PUSH** ([manifest](research/benchmarks/PUSH/manifest.json), [Java](research/benchmarks/PUSH/java.json), [Blood](research/benchmarks/PUSH/blood.json)). One gRPC publish of 1 KiB to four subscribers. One wrapped, one raw with metadata, one OIDC configuration without credentials, five HTTP 500s and one forwarded delivery. Receipt times from publish start. retry_\*_ns_raw are the gaps between rejected callbacks.
- **REPLAY** ([manifest](research/benchmarks/REPLAY/manifest.json), [Java](research/benchmarks/REPLAY/java.json), [Blood](research/benchmarks/REPLAY/blood.json)). 1,000 x 1 KiB messages on a topic with retention. \*_ns are medians of 50 calls; \*_rate is messages per second for seek or create plus drain and ACK.
- **ADVANCED** ([manifest](research/benchmarks/ADVANCED/manifest.json), [Java](research/benchmarks/ADVANCED/java.json), [Blood](research/benchmarks/ADVANCED/blood.json)). \*_ns are medians of 50 calls. \*_validate_rate is messages per second publishing 1,000 six-field Avro records in batches of 100; exactly_once_rate is pull plus ACK of those messages.
- **FINITE** ([manifest](research/benchmarks/FINITE/manifest.json), [Java](research/benchmarks/FINITE/java.json), [Blood](research/benchmarks/FINITE/blood.json)). 1,000 x 1 KiB in batches of 100. \*_rate is messages per second, equal to KiB per second, for publish alone and for the whole publish, pull and ack trip. delivery_\* is the time from publish to receipt.
- **SUSTAINED** ([manifest](research/benchmarks/SUSTAINED/manifest.json), [Java](research/benchmarks/SUSTAINED/java.json), [Blood](research/benchmarks/SUSTAINED/blood.json)). Batches of 100 x 1 KiB, each published, pulled and acknowledged before the next. After 5 s of warm-up, only batches settled wholly inside the following 30 s count.
- **SIZE** ([manifest](research/benchmarks/SIZE/manifest.json), [Java](research/benchmarks/SIZE/java.json), [Blood](research/benchmarks/SIZE/blood.json)). KiB per second for publish, pull and ack: 1,000 x 128 B in batches of 100, then single messages of 1 MiB (20), 9 MiB (3) and the 11,000,000 encoded byte boundary (3). Publishes above 2 MiB open their own connection.
- **CONCURRENCY** ([manifest](research/benchmarks/CONCURRENCY/manifest.json), [Java](research/benchmarks/CONCURRENCY/java.json), [Blood](research/benchmarks/CONCURRENCY/blood.json)). Aggregate messages per second with 1, 10 and 100 clients. Each has its own connection, topic and subscription, starts together with the others and settles 200 x 1 KiB in batches of 20.
- **STARTUP** ([manifest](research/benchmarks/STARTUP/manifest.json), [Java](research/benchmarks/STARTUP/java.json), [Blood](research/benchmarks/STARTUP/blood.json)). One warm-up and 30 cold starts per server per probe. Time from spawn to first successful gRPC ListTopics and, on a separate fresh process, first HTTP 200 for GET /v1/projects/demo/topics. Each probe has 10 s. Java starts through gcloud.
- **PROCESS** ([manifest](research/benchmarks/PROCESS/manifest.json), [Java](research/benchmarks/PROCESS/java.json), [Blood](research/benchmarks/PROCESS/blood.json)). A fresh process per trial, sampled with ps. Idle RSS and CPU over 5 s; peak RSS with a 20,000 x 1 KiB backlog and after 5 s of sustained load; CPU over that load; recovered RSS 5 s later. CPU is thousandths of one core. wrapper_kib_raw is gcloud's RSS, excluded from Java's. artifact_kib is the binary or the emulator jar without a JVM.
