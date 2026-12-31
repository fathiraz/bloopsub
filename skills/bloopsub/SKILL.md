---
name: bloopsub
description: Start a local Pub/Sub emulator, set up synthetic topics and subscriptions, verify ACKs and check push configuration with bloopsub.
---

# Bloopsub

Use the [release instructions](https://github.com/fathiraz/bloopsub#install) to download and verify the binary. To install this skill, save this file as `~/.agents/skills/bloopsub/SKILL.md`. The recipes use curl and jq. Use a fresh emulator with synthetic data. Never change production endpoint settings or send credentials.

## Start a clean instance

Run `./bloopsub start --host-port=127.0.0.1:18085` in a separate terminal. Wait for HTTP 200 on `/healthz` before creating resources. Set the emulator variable only in the client shell.

```sh
curl -fsS --retry 10 --retry-connrefused http://127.0.0.1:18085/healthz
eval "$(./bloopsub env-init --host-port=127.0.0.1:18085)"
```

## Publish and acknowledge

Create the subscription before publishing. Pub/Sub encodes message data as base64. Match the message ID, then use the delivery's ACK ID. An immediate empty pull confirms that nothing else is ready.

```sh
set -eu
base=http://127.0.0.1:18085/v1/projects/demo
topic=$base/topics/orders
sub=$base/subscriptions/worker
curl -fsS -X PUT "$topic" -H 'Content-Type: application/json' -d '{}'
curl -fsS -X PUT "$sub" -H 'Content-Type: application/json' \
  -d '{"topic":"projects/demo/topics/orders","ackDeadlineSeconds":60}'
id=$(curl -fsS "$topic:publish" -H 'Content-Type: application/json' \
  -d '{"messages":[{"data":"aGk="}]}' | jq -er '.messageIds[0]')
delivery=$(curl -fsS "$sub:pull" -H 'Content-Type: application/json' \
  -d '{"maxMessages":1,"returnImmediately":true}')
echo "$delivery" | jq -e --arg id "$id" '.receivedMessages[0].message | .messageId == $id and .data == "aGk="'
ack=$(echo "$delivery" | jq -er '.receivedMessages[0].ackId | select(length > 0)')
curl -fsS "$sub:acknowledge" -H 'Content-Type: application/json' \
  -d "$(jq -nc --arg id "$ack" '{ackIds:[$id]}')"
curl -fsS "$sub:pull" -H 'Content-Type: application/json' \
  -d '{"maxMessages":1,"returnImmediately":true}' | jq -e '(.receivedMessages | length) == 0'
```

## Inspect push and dead-letter settings

Continue in the same shell. This reads back the configuration. To receive events, start a loopback HTTP receiver on port 18086 before publishing more messages. OIDC tokens are never issued.

```sh
curl -fsS -X PUT "$base/topics/failed" -H 'Content-Type: application/json' -d '{}'
curl -fsS -X PUT "$base/subscriptions/webhook" -H 'Content-Type: application/json' \
  -d '{"topic":"projects/demo/topics/orders","pushConfig":{"pushEndpoint":"http://127.0.0.1:18086/events"},"deadLetterPolicy":{"deadLetterTopic":"projects/demo/topics/failed","maxDeliveryAttempts":5}}'
curl -fsS "$base/subscriptions/webhook" | jq -e '
  .pushConfig.pushEndpoint == "http://127.0.0.1:18086/events" and
  .deadLetterPolicy.deadLetterTopic == "projects/demo/topics/failed" and
  .deadLetterPolicy.maxDeliveryAttempts == 5'
curl -sS -X PUT "$base/topics/x" -H 'Content-Type: application/json' -d '{}' |
  jq -e '.error.code == 400 and .error.status == "INVALID_ARGUMENT"'
```

A one-character topic name returns HTTP 400. A duplicate resource returns 409 and a missing resource returns 404. Inspect the JSON error code and message before retrying. The broker enforces a 64 MiB logical budget, and requests over 32 MiB exceed the transport limit. Stop your own instance with Ctrl-C. All resources disappear. Discard ACK IDs and run `unset PUBSUB_EMULATOR_HOST` when finished.
