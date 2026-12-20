#!/bin/bash
# On the Linux desktop: plays the delay page of the game in ~/run/<name> and records what reaches the sound server.
# linux.sh <name> <out.wav>
export XDG_RUNTIME_DIR=/run/user/$(id -u)
pw-record --target 0 --channels 1 --rate 48000 /tmp/om_dummy.wav >/dev/null 2>&1 & P0=$!; sleep 0.3; kill $P0 2>/dev/null; rm -f /tmp/om_dummy.wav
SINK=$(pw-cli ls Node | grep -B12 'Audio/Sink' | grep -o 'node.name = "[^"]*"' | tail -1 | cut -d'"' -f2)
echo "sink: $SINK"
pw-record -P '{ stream.capture.sink = true }' --target "$SINK" --format s16 --rate 48000 --channels 2 "$2" & P=$!
LXRUN_TIMEOUT=60 lxrun "$1" GMOPENMPT_DELAY=1 | tail -3
kill -INT $P; wait $P 2>/dev/null
grep -a "GOM: " ~/run/"$1".runner.log
