# Read a public file over NFC

This demo makes the Flipper answer as a fixed DESFire application. A reader selects AID `44454D` and reads file `1`: twelve ASCII bytes, `Flipper demo`. The USB host controls the session, but the Flipper answers each RF command locally.

The responder supports native and ISO-wrapped GetVersion (three frames), GetApplicationIDs, SelectApplication, GetFileIDs, GetFileSettings, and ReadData. It has no keys, authentication, secure messaging, write commands, or card-dump input.

## Install the bridge

1. Run `uv run --locked flipper-agent info` and check for Unleashed `097`, API 88.30. Do not install the plugin on older firmware.
2. [Build the native components](native.md#build-for-unleashed-097). Copy `dist/cli_agent.fal` to `/ext/apps_data/cli/plugins/cli_agent.fal` on the SD card. In the Flipper's USB console, run `reload_ext_cmds`, then close the console.
3. Run `uv run --locked flipper-agent status`. A JSON reply with `battery_pct` and `free_heap_bytes` confirms the plugin loaded. It does not verify NFC.

## Run a session

Start `uv run --locked flipper-agent bridge`. Enter one JSON string per line. Leave the process open between commands.

```text
"nfc.emulate.start"
{"active":true,"aid":"44454D","file":1}
```

Hold the reader against the Flipper. Send `"nfc.apdu.events"` to drain the queue, then `"nfc.emulate.stop"` to release NFC. Remaining events can be read until the next start or session exit. Each event names the command, the byte lengths, the status, and whether the reply was sent. The queue holds 16 events; `dropped` counts omitted events since the last drain. Reader payloads are not retained.

From Python, use `with flipper_agent.device.agent_bridge(port) as bridge:` and `bridge.call("nfc.emulate.start")`. Leaving the session stops its listener. For clients using the USB console directly, enter `agent` and wait for its versioned JSON greeting before sending newline-terminated method strings. Send `"exit"` to close.

## Test with Android

The [test reader](../examples/pixel-reader/) needs NFC-A and ISO-DEP, not root. With one unlocked Android reader attached over ADB, the matching plugin installed on the Flipper, JDK tools, Android SDK Platform 35, and Build Tools 35.0.0:

```sh
ANDROID_HOME=/path/to/android-sdk python3 examples/pixel-reader/build.py dist/pixel-demo-reader.apk
adb install -t dist/pixel-demo-reader.apk
FLIPPER_TEST_PIXEL=1 uv run --locked pytest -q tests/test_pixel.py
```

Keep the devices together and close any interactive bridge before running pytest. The test starts its own listener. It requires a fresh reader-side success for that run, stops emulation, and checks the two corresponding Flipper events. The exchange passed on a Pixel 7 Pro with a Flipper running `unlshd-097e`:

```text
SelectApplication   90 5A 00 00 03 4D 45 44 00
Expected            91 00
ReadData (file 1)   90 BD 00 00 07 01 00 00 00 00 00 00 00
Expected            46 6C 69 70 70 65 72 20 64 65 6D 6F 91 00
```

If the test times out, `READY` without `DETECTED` means Android did not deliver a tag to the reader app. Try moving the devices relative to each other. `DETECTED: other UID, ignored` means a tag was discovered but the reader sent no commands. A tag notification alone is not a successful file read.

Each APK build uses a temporary test signing key. To replace or remove the app, run `adb uninstall org.flipperagent.demoreader`. The hardware test itself does not install firmware or apps.
