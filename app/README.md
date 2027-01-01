# Command line

The app parses start, env-init, help and version requests. `start --setup FILE` creates the topics and subscriptions in FILE before serving.
It grants the server access to host services and reports the bound address.
Shell assignments use standard output and diagnostics use standard error.
Build the executable from the workspace root with
`blood --frozen build bloopsub.app.main --release -o target/bloopsub`.
