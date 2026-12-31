# Security

bloopsub is an in-memory, loopback-only local emulator for Google Cloud Pub/Sub intended for development and integration tests.

- Do not expose bloopsub beyond loopback or use it as a production broker. State is lost when the process stops, and IAM and remote push callbacks are unavailable.
- bloopsub pins Blood `0.0.26`, an early pre-alpha compiler with no backward compatibility guarantees before 1.0 and unaudited cryptography and TLS. Do not use it with production secrets or sensitive traffic.

## Reporting a vulnerability

Report suspected security issues privately via [GitHub Security Advisories](https://github.com/fathiraz/bloopsub/security/advisories/new). Please avoid posting sensitive exploit details in public issues.
