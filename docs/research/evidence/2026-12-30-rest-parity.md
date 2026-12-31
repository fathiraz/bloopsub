# REST parity

The [144 requests](../../../tests/compat/rest-parity.json) matched the Java emulator 0.8.38 in sequence, including status, content type and response bytes. The gate repeated the original requests on a fresh Java process. Use empty state on both sides and start Java on 127.0.0.1:18754. Use the first candidate port for replay and a fresh process on the second for the gate.

```sh
blood-anything app record tests/compat/rest-parity.json .ports/rest-parity
blood-anything app inspect .ports/rest-parity
blood-anything app replay .ports/rest-parity --port 18757
# Restart both endpoints with empty state before the gate.
blood-anything app gate .ports/rest-parity --port 18758
```
