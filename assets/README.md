# Launch film

*One publish* follows a red droplet as it starts the emulator, publishes an order, and watches three subscriptions acknowledge delivery. The film compares 30 paired cold starts on macOS arm64, then shows how to switch emulators while keeping the same SDK, project ID and endpoint. The 48-second film uses procedural characters, geometry, lights and camera moves in Bloodshot. It has an original instrumental score and timed sound effects. The [captions](launch-captions.vtt) describe the audio cues.

To render the picture, set up the [Bloodshot 0.1.1 source release](https://github.com/anomalyco/bloodshot/releases/tag/v0.1.1) on Apple Silicon and copy [bloopsub_dispatch.blood](bloopsub_dispatch.blood) into its `src/examples/flagship/` directory. Run these commands from the Bloodshot checkout.

```sh
./scripts/bloodshot build bloopsub_dispatch
./target/bloopsub_dispatch --lint --json
./target/bloopsub_dispatch --render target/bloopsub-picture.mp4
./target/bloopsub_dispatch --foley
./target/bloopsub_dispatch --still target/launch-poster.png --at 4000ms
magick target/launch-poster.png -quality 88 target/launch-poster.webp
```

The scene declares the cuts between the benchmark chart and the 3D board so Bloodshot can verify motion within each shot.

The `--foley` command writes the synchronized sound effects to `target/bloopsub-foley.wav`. To reuse the full mix, extract the audio track from the checked-in film and mux it with the new picture.

```sh
ffmpeg -i /path/to/bloopsub/assets/launch-film.mp4 -vn -c:a copy target/bloopsub-mix.m4a
ffmpeg -i target/bloopsub-picture.mp4 -i target/bloopsub-mix.m4a \
  -map 0:v -map 1:a -c:v libx264 -crf 20 -pix_fmt yuv420p -c:a copy \
  -movflags +faststart target/launch-film.mp4
```
