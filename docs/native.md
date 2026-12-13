# Native apps

[`agent_probe`](../device/agent_probe/) is a small FAP with two methods: `describe` lists the methods and `status` returns the kernel tick and free heap. It doesn't use the radio or open a UI. [`cli_agent`](../device/cli_agent/) is a separate CLI plugin for sessions that need to stay open between calls.

## Build for Unleashed 097

From the project root on Linux:

```sh
git clone --branch unlshd-097 --depth 1 \
  https://github.com/DarkFlippers/unleashed-firmware.git .build/unleashed
./scripts/build-device.sh .build/unleashed
```

The helper checks the firmware commit, links the two source directories into `applications_user/`, and runs fbt's app targets. The first build downloads the upstream toolchain and submodules. Outputs are `dist/agent_probe.fap` and `dist/cli_agent.fal`, both for API 88.30. It does not build or flash a firmware image. Rerun the second command after editing the sources; the helper will not replace another app in the checkout.

The probe can also be built for API 78.1: place `device/agent_probe` under `applications_user/` in an `unlshd-079` checkout and run `./fbt fap_agent_probe` there. If fbt reports missing protobuf version tags on that release, run `git -C assets/protobuf fetch https://github.com/flipperdevices/flipperzero-protobuf.git tag 0.24` and rebuild. The `097` CLI plugin does **not** run on `079`.

## Install and call the probe

```sh
sha256sum dist/agent_probe.fap
uv run --locked flipper-agent native dist/agent_probe.fap --sha256 APPROVED_DIGEST
uv run --locked flipper-agent native dist/agent_probe.fap --sha256 APPROVED_DIGEST --method status
```

Replace `APPROVED_DIGEST` with the digest of the specific build you reviewed. This identifies the bytes, not a trusted publisher. Native apps have firmware-level privileges. The host checks the manifest, target, and device API before writing; it won't interrupt a foreground app or overwrite a mismatched cache entry. Verified builds are reused from `/ext/apps_data/flipper_agent/SHA256.fap`. Remove obsolete builds only while idle.

## Expose a native method

For your own app, start with Agent Probe, give it its own `appid` and entry point, implement a method, and build `fap_YOUR_APPID` in a matching SDK checkout. The CLI accepts that method through `--method`. You only need a firmware change if the SDK doesn't export a function your app needs.

For MCP, append `--native /path/to/app.fap --sha256 APPROVED_DIGEST` to the [server arguments](scripts.md#mcp). This enables `native_describe` and `native_status`. To expose more methods, add `--native-method NAME` for each one. The `native_invoke` tool accepts only those names on the pinned build. After a rebuild, approve the new digest and restart the server.

## One-shot reply format

The loader passes a 24-character lowercase hex request ID, a space, then a method name. Methods take no parameters in v1. The app writes one UTF-8 object (up to 4096 bytes) to `/ext/apps_data/flipper_agent/REQUEST_ID.json`, closes it, and exits:

```json
{"v":1,"id":"REQUEST_ID","result":{"free_heap_bytes":100000}}
```

For failure, replace `result` with `"error":"reason"`. The host checks the request ID and removes the reply. A timeout does not forcibly kill the app.

Set `FLIPPER_TEST_FAP` to the compiled probe path and `FLIPPER_FAP_SHA256` to its approved digest to include the on-device cases in `uv run --locked pytest -q tests/test_native.py`.
