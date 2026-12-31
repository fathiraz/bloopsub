# Server

One listener accepts HTTP/1.1 and cleartext HTTP/2.
The http and grpc packages handle transport parsing and framing.
REST and RPC calls use the shared broker and protocol types.
The event loop owns sockets, timers, callback requests and shutdown.
Pending pulls leave other connections free to publish.
