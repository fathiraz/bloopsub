# bloopsub-tui

A terminal browser for any Pub/Sub emulator: the subscription table with backlog, a publish box, a peek that hands the messages back and a save of the project's setup to a file (`save FILE`, or the `s` key).
`model.blood` holds the logic that needs no terminal (table rows, stats parsing, peek rules, the last-good table), `app.blood` the screen and its keys, `client.blood` the gRPC calls and the stats request, and `main.blood` the refresh task and the entry point.
It is the only package that uses the `tui` and `terminal` packages, so the server binary needs neither (see [ADR 0002](../docs/adr/0002-extras.md)).
Build it from the workspace root with `blood --frozen build bloopsub.tui.main --release -o target/bloopsub-tui`.
