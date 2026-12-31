# CLI process checks

Build the release as described in [compatibility](../../compatibility.md). The [CLI tests](../../../app/cli_tests.blood) cover parsing and shell output. Check the following behavior with a loopback listener.

| Probe | Result |
|---|---|
| `bloopsub --version` | stdout `bloopsub (devel)`, exit 0 |
| `bloopsub` (no args) | root usage on stdout, exit 0 |
| `bloopsub nope` | stderr `bloopsub: unknown command "nope"`, exit 2 |
| `bloopsub env-init` | stdout `export PUBSUB_EMULATOR_HOST=127.0.0.1:8085`, exit 0 |
| `bloopsub env-init --host-port=0.0.0.0:8085` | stdout empty, stderr `bloopsub: --host-port: cannot advertise a wildcard address`, exit 2 |
| `bloopsub start --host-port=127.0.0.1:0` | stderr `listening on 127.0.0.1:<port>` and `INFO: Server started, listening on <port>`, stdout empty |
| `GET /healthz` on that port | 200 |
| A second `start` on the same port | stdout empty, stderr `bloopsub: cannot listen on 127.0.0.1:<port>: address unavailable or in use`, exit 1 |
| `kill -TERM` / `kill -INT` | exit 0 |
