# Launch film

*One publish* follows a walking red droplet as it names the measured package size, startup and idle memory, publishes an order, and watches three subscriptions acknowledge delivery. The film then shows the drop-in swap that keeps the same SDK, project ID and endpoint. The 56-second film uses procedural characters, geometry, lights and camera moves in Bloodshot. Samantha speaks the captions from [launch-voice.wav](launch-voice.wav). The [captions](launch-captions.vtt) match those spoken lines.

To render the picture, set up the [Bloodshot 0.1.1 source release](https://github.com/anomalyco/bloodshot/releases/tag/v0.1.1) on Apple Silicon and copy [bloopsub_dispatch.blood](bloopsub_dispatch.blood) into its `src/examples/flagship/` directory. Run these commands from the Bloodshot checkout.

```sh
./scripts/bloodshot build bloopsub_dispatch
./target/bloopsub_dispatch --lint --json
./target/bloopsub_dispatch --render target/bloopsub-picture.mp4
./target/bloopsub_dispatch --foley
./target/bloopsub_dispatch --still target/launch-poster.png --at 2000ms
magick target/launch-poster.png -quality 88 target/launch-poster.webp
```

The scene declares cuts at beat changes and caption edges so Bloodshot can verify motion within each shot.

The `--foley` command writes the synchronized sound effects to `target/bloopsub-foley.wav`. Leave the gaps between cues silent. Mix that file with `assets/launch-voice.wav` and the score bed, then mux the result with the new picture.

```sh
ffmpeg -i target/bloopsub-picture.mp4 -i target/bloopsub-mix.wav \
  -map 0:v -map 1:a -c:v libx264 -crf 20 -pix_fmt yuv420p -c:a aac -b:a 192k \
  -movflags +faststart target/launch-film.mp4
```

## Terminal screenshots

`tui-table.png`, `tui-filter.png`, `tui-palette.png`, `tui-light.png`, `tui-publish.png`, `tui-peek.png` and `tui-save.png` show `bloopsub-tui` against a bloopsub server started with `--setup` from a synthetic `demo-shop` setup: three topics, three subscriptions and a few messages such as `order 1001 paid`. Each frame is a capture of the real screen in a terminal, with its colors, cropped to the text, drawn at twice the size on the terminal's own background (the light one for `tui-light.png`). The blank rows between the table and a box are dropped, and the frames of one picture run in the order the keys were pressed. Nothing in them comes from a real project.
