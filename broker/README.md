# Broker

This package owns resources, message fan-out, leases, snapshots and retry state.
It depends on the protocol types, wire helpers and proto.
The server supplies time and carries out network operations.
The broker cannot provide host services.
A logical 64 MiB budget limits retained state across projects.
