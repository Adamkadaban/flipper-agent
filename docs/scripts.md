# Scripts and MCP

`flipper-agent run` uploads a UTF-8 mJS file, checks its contents on the SD card, runs `main(input)` in a fresh interpreter, and removes the temporary file. Use `print()` for diagnostics and `die("reason")` for errors. On success the CLI prints one JSON result to stdout. On failure it writes an error to stderr and exits nonzero.

From Python, the return value is already decoded:

```python
from pathlib import Path
from flipper_agent.device import run_script

source = Path("examples/public-files.js").read_text()
result = run_script(source, {"steps": [{"op": "select", "app": "demo"}]})
assert result == [{"selected": True}]
```

Input must be an object. Results can be strings, signed 32-bit integers, booleans, null, arrays, or objects. Scripts are limited to 8 KiB, input to 2 KiB, and nested values to eight levels and 128 values. The default timeout is 10 seconds; use `--timeout` to allow up to 60. If USB disconnects mid-transfer, the error identifies the temporary file that may remain on SD.

Run only scripts you trust: mJS runs with the same privileges as other Flipper scripts. With multiple Flippers attached, pass `--port /dev/ttyACM0` **before** the subcommand, using the port for the device you intend to use.

## MCP

Configure a local stdio server in your MCP client. For clients that use `mcpServers`, the entry looks like this (replace the absolute path):

```json
{
  "mcpServers": {
    "flipper": {
      "command": "uv",
      "args": ["--directory", "/absolute/path/to/flipper-agent", "run", "--locked", "flipper-agent", "mcp"]
    }
  }
}
```

By default the only tool is `flipper_info`. Append `--script /absolute/path/to/reviewed.js` to `args` to enable `flipper_run`. The server reads this file once at startup. The client passes an `input` object; it cannot change the path or supply new code. Restart the server to load edits. For compiled tools, see [native method approval](native.md#expose-a-native-method).

To include the script round trip in the host tests, close other serial clients and run `FLIPPER_TEST_USB=1 uv run --locked pytest -q tests/test_device.py`.
