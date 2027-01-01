# bloopsub

Local Pub/Sub for development. Keep your SDK, project ID, and emulator host, and run without a JVM.

[Documentation](docs/compatibility.md) · [Feature coverage](docs/features-gap.md) · [Benchmarks](docs/feature-benchmark.md) · [Releases](https://github.com/fathiraz/bloopsub/releases)

Run gRPC and REST on one loopback listener with an in-memory broker.

## Launch film

https://github.com/user-attachments/assets/6c5f1e40-ca60-4f2e-8ff6-f1c5f869a9c6

[Open the site](https://fathiraz.github.io/bloopsub/) · [How the film was made](assets/README.md)

## Install

Install with Homebrew on Apple Silicon Macs running macOS 15 or later, or on Linux x86-64.

```sh
brew tap fathiraz/tap
brew install fathiraz/tap/bloopsub
```

<details>
<summary>Download and verify a release binary</summary>

Download in an empty directory with curl and shasum.

```sh
set -eu
version=v0.1.0
case "$(uname -s)-$(uname -m)" in
  Darwin-arm64) platform=macos-arm64 ;;
  Linux-x86_64) platform=linux-x86_64 ;;
  *) echo "Build from source for this platform" >&2; exit 1 ;;
esac
name=bloopsub-$version-$platform
url=https://github.com/fathiraz/bloopsub/releases/download/$version
curl -fsSLO "$url/$name"
curl -fsSLO "$url/SHA256SUMS"
awk -v file="$name" '$2 == file {print; count++} END {exit count != 1}' SHA256SUMS > "$name.sha256"
shasum -a 256 -c "$name.sha256"
chmod +x "$name"
mv "$name" bloopsub
./bloopsub --help
```

Use `./bloopsub` in the examples below.

</details>

For other platforms, see [Build from source](#build-from-source).

## Quick start

Start the emulator in one terminal.

```sh
bloopsub start --host-port=127.0.0.1:8085
```

In a second terminal, select the same listener and create a topic.

```sh
eval "$(bloopsub env-init --host-port=127.0.0.1:8085)"
curl -fsS "http://$PUBSUB_EMULATOR_HOST/healthz"
curl -fsS -X PUT "http://$PUBSUB_EMULATOR_HOST/v1/projects/demo/topics/orders" \
  -H 'Content-Type: application/json' -d '{}'
```

## Start from a saved setup

Keep your topics and subscriptions in one JSON file and bloopsub creates them before it serves anything.

```sh
bloopsub start --setup setup.json
```

```json
{
  "topics": [{"name": "projects/demo/topics/orders"}],
  "subscriptions": [{
    "name": "projects/demo/subscriptions/orders-worker",
    "topic": "projects/demo/topics/orders",
    "ackDeadlineSeconds": 30
  }]
}
```

Each entry is the REST JSON of the resource, with its full name. Topics are created first, so the order in the file does not matter. If an entry is invalid, bloopsub prints `bloopsub: setup FILE: <entry>: <reason>`, exits 1 and serves nothing. The Java emulator has no such flag.

## Browse from a terminal

`bloopsub-tui` lists the subscriptions of a project with their backlog, publishes a message to a subscription's topic and peeks at its messages. It works against any Pub/Sub emulator.

```sh
blood --frozen build bloopsub.tui.main --release -o target/bloopsub-tui
target/bloopsub-tui --host-port 127.0.0.1:8085 --project demo
```

`--host-port` and `--project` default to `PUBSUB_EMULATOR_HOST` and `PUBSUB_PROJECT_ID`. The table refreshes every two seconds. The top bar says whether it is live; when the server cannot be reached it turns to out of date, keeps the last table and says how to recover (it retries every two seconds, or press `r`).

| Key | What it does |
|---|---|
| up, down, PgUp, PgDn, Home, End | move the selection; a long table scrolls and the line under it says where you are, for example `1–40 of 220` |
| `/` | filter the subscriptions by name or topic as you type; `enter` keeps the filter, `esc` clears it |
| `r` | refresh now |
| `p` | publish a message to the topic of the selected subscription |
| `k` | peek at the messages of the selected subscription |
| `s` | save the setup to a file |
| `t` | switch between the dark and the light theme |
| `ctrl+p` | open the command list: every command with its key, narrowed as you type |
| `?` | list every key |
| `q` | quit |

Color is never the only signal. Pull subscriptions are blue and push ones green, a backlog above zero is amber, a failure is red with a cross, a success is green with a tick and a table that is out of date is amber with a hollow dot. The selected row has a bar and a `>` marker. On a terminal tall enough, a box under the table shows the selected subscription in full: its topic, delivery, dead-letter topic and filter.

![bloopsub-tui listing the three subscriptions of project demo-shop with their kind, ack deadline and backlog, a box under the table with the selected subscription in full, and the same screen marked out of date after the server stopped](assets/tui-table.png)

`/` narrows the table while you type and says how many subscriptions match. A filter that matches nothing says so and how to clear it.

![bloopsub-tui with the letters or typed into the filter and the two matching subscriptions listed, then with orx typed and a line saying that no subscription matches and how to clear the filter](assets/tui-filter.png)

`ctrl+p` opens the command list and `?` the list of keys, so nothing has to be remembered.

![bloopsub-tui showing the command list with each command and its key, the list narrowed to Switch theme by typing thm, and the list of every key](assets/tui-palette.png)

`t` switches to a light theme for light terminals.

![bloopsub-tui in the light theme, with the same table, selected row and box under the table](assets/tui-light.png)

`p` opens a box for the text, publishes it to the topic of the selected subscription and shows the message ID the server returned.

![bloopsub-tui with the publish box open and the text order 1007 paid typed in, then the table after sending with a green tick and the line published to orders: message 9](assets/tui-publish.png)

`k` peeks: it pulls up to ten messages and hands them straight back unacknowledged, but each peek counts as a delivery attempt, so on a subscription with a dead-letter policy the tool asks first.

![bloopsub-tui asking, in a box with an amber border, whether to peek at a subscription that has a dead-letter topic, then listing the eight messages it peeked at](assets/tui-peek.png)

`bloopsub-tui save setup.json --project demo` writes every topic and subscription of the project to a file without opening the screen, and the `s` key does the same after asking for the file name (and asks again before it replaces a file that exists). A project that `start --setup` would refuse, for example a subscription whose topic was deleted, is not saved: the command says which entry is the problem. The file is the one `start --setup` reads: saving, starting with it and saving again gives the same file, byte for byte. A subscription whose topic lives in another project is saved, but `--setup` refuses it unless that topic is in the file too, and schemas are not saved.

![bloopsub-tui asking for a file name to save the setup to, confirming with a green tick that the setup of demo-shop was saved, and asking whether to replace a file that already exists, saying that replacing it cannot be undone](assets/tui-save.png)

The backlog column comes from bloopsub's [stats route](docs/compatibility.md) and shows `-` against the Java emulator. See [ADR 0002](docs/adr/0002-extras.md) for why this is a separate binary.

## Measured on loopback

<!-- launch:start -->
**211× faster startup** to the first HTTP 200 on loopback. bloopsub took 5.47 ms and Java took 1155.54 ms.

<details>
<summary>Full benchmark results and methodology</summary>

| Measurement | Java | bloopsub |
|---|---:|---:|
| HTTP 200 (ms) | 1155.54 | 5.47 |
| gRPC ListTopics (ms) | 1008.71 | 5.73 |
| Idle RSS (MiB) | 127.22 | 3.31 |
| gcloud wrapper (MiB) | 69.94 | — |
| Jar or executable (MiB) | 54.46 | 2.77 |

Medians on loopback. 30 fresh starts per probe from spawn to GET /v1/projects/demo/topics returning HTTP 200 or first successful gRPC ListTopics. Java includes gcloud. Three process pairs, idle RSS after five seconds. Jar size excludes the JVM.

2026-12-30T20:57:34.61449Z · Darwin arm64, Mac15,12, 8 CPUs, 16 GiB RAM, no resource limits · blood 0.0.26 (#26b18274, store vintage #33f2e756) / Google Cloud SDK 596.0.2 / pubsub-emulator 0.8.38 · SHA-256 `d0361ec8348b0f61d8ffbda5391061d5e648ade47bc8ecdcf37eefc60358b06e`

</details>
<!-- launch:end -->

[Method and raw trials](docs/feature-benchmark.md) · [Launch data](docs/research/benchmarks/launch.json)

## Switch an existing app

Stop the previous emulator. Start bloopsub with the same host and port. Keep your SDK, project ID and `PUBSUB_EMULATOR_HOST` setting. Recreate topics and subscriptions before starting publishers, or list them in a file and start with `--setup`. Use `--host-port=127.0.0.1:0` to choose a free port and give the printed address to `env-init`.

## Changelog

See the [version history](docs/changelog.md) and [release downloads](https://github.com/fathiraz/bloopsub/releases).

## Compatibility

The reference is Google’s Java emulator 0.8.38. The [compatibility guide](docs/compatibility.md) covers streaming, filters, ordering keys, retry and dead-letter policies, schemas, snapshots and limits. Check [feature coverage](docs/features-gap.md) for differences from managed Pub/Sub, including IAM and export destinations.

## Agent setup

Copy [the skill](skills/bloopsub/SKILL.md) to `~/.agents/skills/bloopsub/SKILL.md`. It includes a complete publish, pull and ACK session using curl and jq.

## FAQ

### Does anything survive a restart?

No. The broker keeps resources and messages in memory. Discard old ACK IDs after restarting. Seek can only replay retained history.

### Can I push to a webhook?

Use a loopback HTTP listener and a loopback callback on a different port. OIDC settings are stored without issuing tokens. Redirects count as failures.

### How much can I publish?

The broker enforces a 64 MiB logical budget across projects. The transport accepts up to 32 MiB per request. The broker applies smaller per-message limits. See the [engine decision](docs/adr/0001-engine.md).

## Build from source

Install [Blood 0.0.28](https://github.com/anomalyco/blood/releases/tag/v0.0.28) and Clang 16 or newer. Run these commands at the repository root.

```sh
mkdir -p target
blood pkg fetch
blood --frozen check
blood --frozen lint
BLOOD_NO_VERDICT_CACHE=1 blood --frozen test
blood --frozen run bloopsub.tools.bindings.main -- check
blood --frozen build bloopsub.app.main --release -o target/bloopsub
blood --frozen run bloopsub.tools.site.main
```

Run `./target/bloopsub` in place of `bloopsub` in the examples. [Benchmark instructions](tests/benchmark/README.md) describe how to refresh results.

## License

[Apache 2.0](LICENSE). See [NOTICE](NOTICE) for third-party licenses.
