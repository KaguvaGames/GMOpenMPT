# GMOpenMPT

Tracker music for GameMaker: .mod, .xm, .s3m, .it, .mptm and about 60 other kinds, played by [libopenmpt](https://lib.openmpt.org/libopenmpt/) 0.8.10. A song of a minute has 10 to 50 KB, and the game has every channel of it in its hands. Every function starts with `openmpt_`.

- **Play:** any number of songs at once, loops, fades, seeks, tempo and pitch on their own, stereo width, subsongs.
- **Music that grows with the action:** volume, mute and place of every channel and every instrument, at once or on the next beat, measure or pattern. Jumps to another part of the song in time with it.
- **The game follows the music:** events on rows, beats, measures, patterns, notes and the end, at the moment they are heard; levels of the channels; the patterns themselves, to show them.
- **Notes of the game** with the instruments of the song, inside the music or as a GameMaker sound of their own.
- **GameMaker's own audio:** the sound goes through an audio queue, so gains, emitters, buses and effects work. A player in GML keeps it filled, and fills more when frames are slow.
- **Songs as sounds or WAV files,** for when they only have to play.

```gml
// Create
song = openmpt_load("rising_action.it");
player = new OpenMPTPlayer(song, { loops: -1 });
player.play();
layers = [["Pad 1", "Pad 2"], ["Bass"], ["Kick", "Snare", "Hat"], ["Lead"]];

// when there is more to do
openmpt_layers(song, layers, min(3, instance_number(obj_enemy)), 0.5, OpenMPTWhen.Beat);

// Clean Up
player.destroy();
```

**[The guide](docs/GUIDE.md)** has every function. [Notes for developers](docs/HANDOFF.md) tell how it is built.

![The player](docs/pictures/player.png)
![The action scene](docs/pictures/action.png)

## When to use it

**A good choice for:**

- Tracker songs of 10 to 50 KB a minute, for games that must stay small.
- Music that changes with the action: turn single channels or instruments up, down or off, in time with the beat.
- Games that react to the song's own beats, rows and notes, such as rhythm games.

**Better with something else:**

- Music that only has to play and is already an OGG file: GameMaker's own audio_play_sound is enough, with no extension.
- Changes that must be heard at once: they wait in the sound queue, about 0.15 to 0.2 seconds by default.
- MIDI files are not supported: use GMFluidSynth, which plays them with a SoundFont (not in web games).

## Status

Version 1.0.0, 2026-12-19, GameMaker runtime 2024.14.4.268. The demo tests itself with 443 checks (six are new since the runs with 437: sounds made after another one was freed); the same songs give the same samples, bit for bit, on every platform in the table.

| Platform | Self-test | Where |
|---|---|---|
| Windows x64 | 443 passed, 0 failed | a PC, 2027-01-01 |
| macOS (Apple processor) | 436 passed, 0 failed (one check was left out because a frame took 0.7 s; 437 the run before) | a Mac mini |
| Linux x64 | 437 passed, 0 failed | Ubuntu 24.04, a virtual machine |
| HTML5 | 441 passed, 0 failed (two checks need what browsers do not tell) | Edge without a window, drawing without a graphics card, 2027-01-01 |
| Android | 437 passed, 0 failed | emulator, Android 15, arm64 |
| iOS | 437 passed, 0 failed | iPhone 17 simulator |
| iOS, real phone | 437 passed, 0 failed (silent: volume 0) | iPhone 13 |
| Android, real phone | 437 passed, 0 failed (silent). An earlier run had 435 passed, 1 failed: one gap in 40 s of play with no slow frame, not seen again; the test now prints what each frame saw when a gap comes | Pixel 9, Android 17 |

The engine alone has 263 more checks, with 2523 broken or cut files: no crash.

**Not tried:** other phones than these two, Intel Macs, 32-bit Android, YYC, Firefox and Safari, songs from real trackers of every kind, and nobody has listened to it yet: the sound was measured.

- **Speed:** a second of music takes 0.6 to 1.8 ms on the Mac mini, 24 to 52 ms on a slow PC, for 4 and 11 channels.
- **Delay and gaps:** 0.15 to 0.2 s of sound wait in the queue. 40 seconds of play had no gap on any platform as long as no frame took longer than what waits. Recorded, from the call to the sound: 0.21 s on Linux (0.14 to 0.36), 0.2 to 0.4 s in Edge on a page with slow frames. The recordings had one dropout of 43 ms on the Linux virtual machine, where a plain GameMaker sound had seven, and none in Edge. Windows, Mac and phones were not recorded (the phones ran silent): there the game's own numbers say 0.15 to 0.2 s, plus what the device needs.
- **Size:** 1.8 MB on Windows, 2.4 MB on Linux, 3.3 MB on a phone's Android processor; 0.6 MB compressed in a browser.

## The demo

The project in `source/GMOpenMPT_gml`: a player with the moving pattern, levels and mutes; a small game whose music gains layers as more enemies come; a keyboard for the song's instruments; and the self-test. The two songs were written for it by `tools/music/make_songs.py` and belong to this repository, with its licence.

## Know before you use it

- A change to the music is heard after what waits in the queue: 0.15 to 0.2 seconds, or what you choose ([delay and gaps](docs/GUIDE.md#8-delay-and-gaps)).
- In browsers the sound stops whenever the game stands still, as all of GameMaker's sound does there.
- Songs from the well-known module sites mostly belong to their authors. Ask them before you ship one.
- No VST plugins: songs of OpenMPT that need them play without. MIDI files are not supported.

## Support

GMOpenMPT is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

[LICENSE](LICENSE). The libraries inside are free ones (BSD, MIT, zlib, CC0, public domain): [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt) has their texts, which belong into the credits of your game.
