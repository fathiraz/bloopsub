# Local reference probes, 2026-12-30

Project names are normalized. Host Google Cloud SDK 596.0.2, Pub/Sub emulator 0.8.38, macOS arm64. Start with `gcloud beta emulators pubsub start --host-port=127.0.0.1:18753 --data-dir=<fresh-directory>`. Use application/json and prefix each path with `http://127.0.0.1:18753/v1/projects/demo-inventory/`. These are sequential observations from one session. Substitute IDs returned by the fresh run in subsequent requests. Response column retains HTTP status and selected IDs or error status only.

| # | Request | Body | Observed |
|---|---|---|---|
| 1 | `PUT topics/events` | `{}` | 200 projects/demo-inventory/topics/events |
| 2 | `PUT subscriptions/reader` | `{"topic":"projects/demo-inventory/topics/events"}` | 200 projects/demo-inventory/subscriptions/reader |
| 3 | `PUT subscriptions/ordered` | `{"topic":"projects/demo-inventory/topics/events","enableMessageOrdering":true}` | 200 projects/demo-inventory/subscriptions/ordered |
| 4 | `PUT subscriptions/once` | `{"topic":"projects/demo-inventory/topics/events","enableExactlyOnceDelivery":true}` | 200 projects/demo-inventory/subscriptions/once |
| 5 | `PUT subscriptions/retained` | `{"topic":"projects/demo-inventory/topics/events","retainAckedMessages":true}` | 200 projects/demo-inventory/subscriptions/retained |
| 6 | `PUT subscriptions/warehouse` | `{"topic":"projects/demo-inventory/topics/events","bigqueryConfig":{"table":"demo-inventory.dataset.table"}}` | 200 projects/demo-inventory/subscriptions/warehouse |
| 7 | `PUT subscriptions/bucket` | `{"topic":"projects/demo-inventory/topics/events","cloudStorageConfig":{"bucket":"sample-bucket"}}` | 200 projects/demo-inventory/subscriptions/bucket |
| 8 | `PUT subscriptions/dead` | `{"topic":"projects/demo-inventory/topics/events","deadLetterPolicy":{"deadLetterTopic":"projects/demo-inventory/topics/events","maxDeliveryAttempts":7}}` | 200 projects/demo-inventory/subscriptions/dead |
| 9 | `POST subscriptions/reader:modifyPushConfig` | `{"pushConfig":{}}` | 200  |
| 10 | `PUT snapshots/checkpoint` | `{"subscription":"projects/demo-inventory/subscriptions/reader"}` | 200 projects/demo-inventory/snapshots/checkpoint |
| 11 | `GET topics/events/snapshots` | — | 200  |
| 12 | `GET snapshots/checkpoint` | — | 200 projects/demo-inventory/snapshots/checkpoint |
| 13 | `GET snapshots` | — | 200  |
| 14 | `POST subscriptions/reader:seek` | `{"snapshot":"projects/demo-inventory/snapshots/checkpoint"}` | 200  |
| 15 | `POST subscriptions/ordered:seek` | `{"time":"2026-12-01T00:00:00Z"}` | 501  |
| 16 | `POST schemas:validate` | `{"schema":{"type":"AVRO","definition":"{\"type\":\"record\",\"name\":\"Record\",\"fields\":[{\"name\":\"text\",\"type\":\"string\"}]}"}}` | 200  |
| 17 | `POST schemas?schemaId=events` | `{"type":"AVRO","definition":"{\"type\":\"record\",\"name\":\"Record\",\"fields\":[{\"name\":\"text\",\"type\":\"string\"}]}"}` | 200 feb0b271 |
| 18 | `GET schemas/events` | — | 200 feb0b271 |
| 19 | `GET schemas` | — | 200 feb0b271 |
| 20 | `GET schemas/events:revisions` | — | 400  |
| 21 | `POST schemas/events:commit` | `{"schema":{"type":"AVRO","definition":"{\"type\":\"record\",\"name\":\"Record\",\"fields\":[{\"name\":\"text\",\"type\":\"string\"}]}"}}` | 200 1301a8d6 |
| 22 | `PUT topics/validated` | `{"schemaSettings":{"schema":"projects/demo-inventory/schemas/events","encoding":"JSON"}}` | 200 projects/demo-inventory/topics/validated |
| 23 | `POST topics/validated:publish` | `{"messages":[{"data":"e30="}]}` | 400  |
| 24 | `POST subscriptions/reader:detach` | `{}` | 501  |
| 25 | `GET topics/events:getIamPolicy` | — | 501  |
| 26 | `DELETE snapshots/checkpoint` | — | 200  |
| 27 | `DELETE schemas/events` | — | 200  |
| 28 | `POST schemas?schemaId=events` | `{"type":"AVRO","definition":"{\"type\":\"record\",\"name\":\"Record\",\"fields\":[{\"name\":\"text\",\"type\":\"string\"}]}"}` | 200 c5524bac |
| 29 | `POST schemas/events:commit` | `{"schema":{"type":"AVRO","definition":"{\"type\":\"record\",\"name\":\"Record\",\"fields\":[{\"name\":\"text\",\"type\":\"string\"}]}"}}` | 200 f8c40d97 |
| 30 | `GET schemas/events:listRevisions` | — | 200 c5524bac, f8c40d97 |
| 31 | `POST schemas:validateMessage` | `{"name":"projects/demo-inventory/schemas/events","encoding":"JSON","message":"eyJ0ZXh0IjoiYSJ9"}` | 200  |
| 32 | `POST schemas:validate` | `{"schema":{"type":"PROTOCOL_BUFFER","definition":"syntax = \"proto3\"; message Test { string text = 1; }"}}` | 501  |
| 33 | `POST subscriptions/reader:seek` | `{"time":"2026-12-01T00:00:00Z"}` | 200  |
| 34 | `POST topics/events:publish` | `{"messages":[{"data":"YQ==","orderingKey":"A"}]}` | 200 2 |
| 35 | `POST subscriptions/once:pull` | `{"returnImmediately":true,"maxMessages":1}` | 200 projects/demo-inventory/subscriptions/once:1 (2) |
| 36 | `POST subscriptions/ordered:pull` | `{"returnImmediately":true,"maxMessages":1}` | 200 projects/demo-inventory/subscriptions/ordered:2 (2) |
| 37 | `PUT snapshots/checkpoint` | `{"subscription":"projects/demo-inventory/subscriptions/reader"}` | 200 projects/demo-inventory/snapshots/checkpoint |
| 38 | `PATCH snapshots/checkpoint` | `{"labels":{"env":"local"}}` | 400  |
| 39 | `PUT subscriptions/unwrapped` | `{"topic":"projects/demo-inventory/topics/events","pushConfig":{"pushEndpoint":"http://127.0.0.1:18754/","noWrapper":{"writeMetadata":true}}}` | 200 projects/demo-inventory/subscriptions/unwrapped |
| 40 | `POST schemas/events:rollback` | `{"revisionId":"c5524bac"}` | 200 0b59a185 |
| 41 | `DELETE schemas/events@f8c40d97:deleteRevision` | — | 200 f8c40d97 |
| 42 | `PATCH snapshots/checkpoint` | `{"snapshot":{"name":"projects/demo-inventory/snapshots/checkpoint","labels":{"key":"tag"}},"updateMask":"labels"}` | 501  |
| 43 | `POST subscriptions/reader:pull` | `{"returnImmediately":true,"maxMessages":1}` | 200 projects/demo-inventory/subscriptions/reader:3 (2) |
| 44 | `POST subscriptions/reader:acknowledge` | `{"ackIds":["projects/demo-inventory/subscriptions/reader:3"]}` | 200  |
| 45 | `POST subscriptions/reader:pull` | `{"returnImmediately":true,"maxMessages":1}` | 200  |
| 46 | `POST subscriptions/reader:seek` | `{"snapshot":"projects/demo-inventory/snapshots/checkpoint"}` | 200  |
| 47 | `POST subscriptions/reader:pull` | `{"returnImmediately":true,"maxMessages":1}` | 200 projects/demo-inventory/subscriptions/reader:4 (2) |

The create responses echoed the flags in 3–8 and the no-wrapper option in 39. Steps 35–36 returned the published key A. A single delivery cannot prove ordering, exactly-once settlement or export behavior. Step 20 used a wrong suffix. Step 30 used the documented listRevisions route. Step 38 omitted the update envelope, corrected in 42. Steps 43–47 show ACK, empty Pull, snapshot seek and redelivery of the same message under a new ACK ID.
