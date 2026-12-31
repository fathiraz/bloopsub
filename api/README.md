# Protocol

The wire package converts Pub/Sub JSON, protobuf and status values.
Both transports share its 32 MiB message limit.
It uses proto and the generated google.pubsub member with no host access.
Only tests read captured Java JSON from disk.
See the [binding instructions](gen/README.md) for regeneration.
