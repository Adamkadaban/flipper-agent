#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 /path/to/unleashed-firmware (unlshd-097)" >&2
    exit 2
fi

project=$(cd "$(dirname "$0")/.." && pwd -P)
sdk=$(cd "$1" && pwd -P)
if [ "$(git -C "$sdk" rev-parse HEAD)" != "e3b4af94f13482980da53df8b35194c8d621c6a2" ]; then
    echo "Expected the unlshd-097 SDK checkout (API 88.30); not building." >&2
    exit 1
fi

for app in agent_probe cli_agent; do
    src="$project/device/$app"
    dest="$sdk/applications_user/$app"
    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
        continue
    fi
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        echo "Not replacing existing app: $dest" >&2
        exit 1
    fi
    ln -s "$src" "$dest"
done

cd "$sdk"
FBT_GIT_SUBMODULE_SHALLOW=1 ./fbt DEBUG=1 COMPACT=1 fap_agent_probe fap_cli_agent
artifacts=build/f7-firmware-DC/.extapps
mkdir -p "$project/dist"
cp "$artifacts/agent_probe.fap" "$artifacts/cli_agent.fal" "$project/dist/"
printf 'Built %s/dist/agent_probe.fap and cli_agent.fal\n' "$project"
