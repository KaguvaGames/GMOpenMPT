# Notes for developers

## Where things are

E = `source/GMOpenMPT_gml/extensions/GMOpenMPT`, S = `E/source`.

| | |
|---|---|
| `S/spec.gmidl` | the functions. extgen makes `S/code_gen`, the script `GMOpenMPT_API` and most of `E/*.yy` from it |
| `S/src/core/om_song.*` | the engine: one `Song`, no GameMaker in it. `tests/core_test.cpp` tests it alone |
| `S/src/native/GMOpenMPT_native.cpp` | the functions of the spec: numbers of songs, checks of arguments, buffers, events |
| `S/third_party/libopenmpt` | made by `tools/vendor_libopenmpt.py` from the official archive. Never edit it: the script puts in the hook |
| `tools/web` | the same C++ as WebAssembly: `build_wasm.sh` (on the Mac), `bridge.js`, `make_web.py` -> `E/GMOpenMPT.js` |
| `scripts/GMOpenMPT_Tools` | the player and the tools, in GML |
| `scripts/scr_om_*`, `objects/obj_om_app` | demo and self-test. `tools/gen_demo_yy.py` makes their .yy files |
| `tools/music` | writes the test modules and the two songs, byte by byte (`trackers.py` knows .it .xm .s3m .mod) |
| `tools/measure` | records the demo and measures delay and gaps |

## How it works

- **The hook.** libopenmpt's own interface has only 65 volume steps for a channel, and the song overwrites them. Six small additions to its source call `Song` on each tick: before it, after it, at a loop, and for each channel, whose volume and place it may change then. Everything else is libopenmpt as it comes.
- **Two places in a song.** `render` works out the next sound; `sync` says how much of it was heard. Each tick leaves a note of itself (row, events, levels) with its frame number; `sync` goes through them. So events and the pattern view match the ear, whatever the queue holds.
- **Frames never go back.** After a seek they count on, so the player can always say "this many frames were heard".
- **The player** renders in the game's own step, in pieces of 0.05 seconds or more, into `buffer_fixed` buffers for an audio queue. With a piece for every frame the Linux recordings had more dropouts.
- **How much was heard** (`__clock`): the game's time, pulled towards `audio_sound_get_track_position`. GameMaker gives the place inside the piece that plays, not which piece it is: `__clock` takes the one that fits the time best, and looks further around when none does. `tools/measure/clock_model.py` tries this against made-up devices. Browsers always say 0, so there it is the time alone.
- **When the queue runs empty** GameMaker ends its sound, and the player makes a new queue. The sound can also end just as new pieces come in: those were never played, and `__queue_again` puts them into the new queue.
- **The same sound everywhere.** 16 bits without dither, a fixed seed for random effects, `-ffp-contract=off`. The self-test compares checksums.
- **HTML5:** GameMaker changes the rate of queues badly, so the song is rendered at the rate of the browser's AudioContext (`openmpt_preferred_rate`). `audio_play_sound` of a queue gives no useful number there: the player uses the queue itself.

## Build

| | |
|---|---|
| after a change of `spec.gmidl` | `bash tools/mac/extgen.sh` (runs extgen on the Mac, takes the result back, then runs the patches that extgen's output needs) |
| Windows | `tools/windows/om_build.ps1` |
| Linux | `tools/linux/om_build.sh` (Ubuntu 22.04 for its older glibc) |
| macOS, with the self-test | `tools/mac/om_run_mac.sh` |
| Android | `tools/windows/om_android.ps1`, then `tools/windows/om_apk.ps1` (`-Android` and `-Runtime` say where the tools are) |
| iOS | `tools/mac/om_ios_build.sh`, then `tools/mac/om_ios_sim.sh` |
| HTML5 | `tools/web/build_wasm.sh`, then `tools/web/run_web.sh` |

Never run `gm-cli resourcetool` on the project. Igor builds a copy, never this folder.

## Test

- `bash tests/run.sh fast` and `safe` (address and undefined behaviour sanitizers): the engine alone. More than 2000 broken files are part of it; give more modules as arguments.
- The demo tests itself with `GMOPENMPT_AUTOTEST=1`, `-autotest` or `?autotest=1`, writes `gmopenmpt_autotest_log.txt` (last line `RESULT=PASS` or `FAIL`) and a picture of each page.
- `GMOPENMPT_DELAY=1` opens the page for measuring. `tools/measure/linux.sh` records it, `tools/measure/analyse.py` reads the recording.

## A newer libopenmpt

Download the makefile archive from lib.openmpt.org, note its sha512, run `tools/vendor_libopenmpt.py`. It stops where the places of the hook have changed. Then run the engine's tests. The checksums in `om_same_everywhere` may change: take them from one platform and compare the others.

## Traps that cost time

- Files of libopenmpt need `common/stdafx.h` first.
- A glue function whose arguments differ from `code_gen/native/*_native.h` compiles: it is an overload. Only the link shows it, and the WebAssembly link does not; `make_web.py` looks at the module's imports for that reason.
- extgen's C++ writes into buffers without telling GameMaker how much: `buffer_set_used_size` before `buffer_copy`, `audio_queue_sound` and `buffer_save`.
- `set_position_seconds` of libopenmpt goes to the first row **after** that time. `Song::seek` goes one back.
- `note.set_note_finetune` depends on the instrument's midi settings: `Song` bends notes itself.

## Open: one gap on the Pixel 9 (2026-12-22)
The first silent run on a real Pixel 9 had one gap in the 40 s long-play test, about 6 s in, with no frame over 24 ms and nothing in the
phone's log. GameMaker said the queue had ended while the player still counted about 0.17 s in it, and `__queue_again` queued that
part again (the clock was then 0.24 s behind). The second run passed with no gap. The long-play test now prints the last 40 frames
(`GOM: trace` in logcat) when a gap comes: run it a few times on a real Android phone, also with the screen dimming, to find the cause.
