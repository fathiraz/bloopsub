# Benchmarks

Compares Bloopsub with the gcloud Pub/Sub emulator. Needs Blood, `gcloud` with the
`pubsub-emulator` component, and free loopback ports 18760 and 18761.

```sh
blood --frozen build bloopsub.app.main --release -o target/bloopsub
blood --frozen build bloopsub.tests.callback.main -o target/callback
blood --frozen build bloopsub.tests.benchmark.main -o target/bench
target/bench              # every suite, includes 30 starts per protocol per server
target/bench finite net   # only these suites
```

The runner in [`tests/benchmark`](../../tests/benchmark) starts both servers and the
callback receiver, runs each `bench <suite>` test here in its own process,
replaces that suite's evidence under `docs/research/benchmarks/`, and
regenerates the dashboard in [`feature-benchmark.md`](../../docs/feature-benchmark.md).
It stops what it started, also on Ctrl-C, and exits nonzero if a suite failed.

Each trial returns a flat map of metrics. `in_*` keys are inputs that must
match across trials, `_rate` keys are higher-better, `_raw` keys get no ratio,
and all others are lower-better. Add dashboard rows in
[`dashboard.blood`](dashboard.blood).

After a complete release run, refresh the launch comparison with
`blood --frozen run bloopsub.tools.site.main -- --refresh`. Review the updated
README and launch.json together. The regular site build rejects stale data.
