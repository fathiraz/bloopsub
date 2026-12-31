# Tests

The test programs exercise the server through HTTP and gRPC.
They use protocol types and loopback sockets for compatibility checks.
The callback receiver writes receipts to a caller-specified file.
The benchmark runner starts local processes and writes evidence.
See [live checks](../docs/compatibility.md) and [benchmarks](benchmark/README.md).
