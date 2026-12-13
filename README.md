# Flipper Agent

Run code on a Flipper Zero over USB and get JSON back. A Python program, shell script, or MCP client can use the device without pressing buttons or reading its screen.

The host talks to [Unleashed](https://github.com/DarkFlippers/unleashed-firmware). Running a JavaScript file uses the firmware's existing `storage` and `js` commands. Native apps and the optional NFC plugin install on the SD card, not in the firmware image.

## Try it

You'll need Linux, [uv](https://docs.astral.sh/uv/), and a USB data cable. Close qFlipper and other serial clients. For the script example, the Flipper needs a working SD card and the Unleashed JavaScript runner.

```sh
git clone https://github.com/Adamkadaban/flipper-agent.git
cd flipper-agent
uv run --locked flipper-agent info
uv run --locked flipper-agent run examples/public-files.js \
  --input '{"steps":[{"op":"select","app":"demo"},{"op":"read","file":1}]}'
```

```json
{"result":[{"selected":true},{"text":"Flipper demo"}]}
```

That result comes from JavaScript running **on the Flipper**. The example uses an in-memory file; it does not turn on NFC. To answer a physical reader instead, see the [NFC demo](docs/nfc.md).

## Pick an interface

- **[JavaScript and Python](docs/scripts.md):** write `main(input)` in mJS, pass it a JSON object, and return a value to the host. No compilation or plugin required.
- **[MCP](docs/scripts.md#mcp):** expose device info and, optionally, a script you select at server startup. The client supplies arguments, not executable code.
- **[Native apps](docs/native.md):** build a `.fap` when you need an SDK function that JavaScript doesn't expose. Pin the binary by SHA-256, then invoke its methods from the CLI or MCP.
- **[NFC bridge](docs/nfc.md):** start a listener, read command summaries, and stop it in the same USB session. A Pixel 7 Pro independently read `Flipper demo` from the fixed DESFire application over RF. The demo is read-only and does not implement authentication.

## Compatibility

The script runner was tested on `unlshd-079e` (API 78.1). The NFC plugin targets `unlshd-097` (API 88.30); the RF test ran on `unlshd-097e`. Check your device with `flipper-agent info` before installing native code. You do not need to flash the [original prototype fork](https://github.com/Adamkadaban/flipper-agent-cli/tree/bb020c951bd5d6db35899ddd85a464df3f6f1697) for any example here.

## Development

```sh
uv run --locked ruff check
uv run --locked pytest -q
```

The tests compile the C demo responder with `cc` and check its replies without hardware. The [Pixel test](docs/nfc.md#test-with-android) is opt-in and checks the actual radio path. The Python package is in [`src/flipper_agent`](src/flipper_agent/); the two on-device components are in [`device`](device/).

License: [GPLv3](LICENSE).
