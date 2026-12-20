# GMOpenMPT: the guide

1. [What a tracker song is](#1-what-a-tracker-song-is)
2. [Play a song](#2-play-a-song)
3. [The player](#3-the-player)
4. [Music that grows with the action](#4-music-that-grows-with-the-action)
5. [The game follows the music](#5-the-game-follows-the-music)
6. [Notes of the game](#6-notes-of-the-game)
7. [Songs as sounds and files](#7-songs-as-sounds-and-files)
8. [Delay and gaps](#8-delay-and-gaps)
9. [Facts, names and patterns](#9-facts-names-and-patterns)
10. [All functions](#10-all-functions)
11. [The engine without the player](#11-the-engine-without-the-player)
12. [Platforms](#12-platforms)

## 1. What a tracker song is

A tracker file holds short sounds (samples) and the notes to play them with. The sound is worked out while it plays. So a song of several minutes has 10 to 500 KB, every channel can be changed on its own, and the game knows what is played when.

| Word | Means |
|---|---|
| channel | a voice of the song: it plays one note at a time. Counted from 0 |
| pattern | a table of notes: a row for each moment, a column for each channel. Rows and patterns are counted from 0 |
| order | a place in the list that says which pattern comes when. Counted from 0 |
| sample, instrument | what a note is played with. Counted from 1, as in trackers; 0 = none |
| subsong | some files hold several songs. Counted from 0 |

Notes are numbers: 60 = middle C, which trackers write as C-5; 69 = A with 440 Hz.

You make such songs with [OpenMPT](https://openmpt.org) (Windows, free) and others. **Check the licence of songs you find:** most on the well-known sites belong to their authors and have no licence for games.

## 2. Play a song

Add the file to the Included Files.

```gml
// Create
song = openmpt_load("music.it");
if (song == 0) show_debug_message(openmpt_last_error());
player = new OpenMPTPlayer(song, { loops: -1 });   // -1 = for ever, 0 = once
player.play();

// Clean Up
player.destroy();                                  // frees the song too
```

There is nothing to do in the Step event: the player looks after itself.

**HTML5:** the browser needs a moment for the WebAssembly at the start of the game. Wait until `openmpt_is_ready()` is true before you load the first song. It is always true on the other platforms. A browser plays no sound before the first press; the player begins with it.

## 3. The player

`new OpenMPTPlayer(song, options)`. Options, all of them optional, in a struct:

| | | Default |
|---|---|---|
| `loops` | how often it starts again at its end; -1 = for ever | 0 |
| `gain` | volume of the sound | 1 |
| `ahead` | seconds of sound that wait in the queue, at least ([section 8](#8-delay-and-gaps)) | 0.15 |
| `ahead_most` | how far it may grow by itself when frames are slow | 1 |
| `priority` | as in `audio_play_sound` | 100 |
| `emitter` | an audio emitter: a place in the world, or a bus with effects | none |
| `own_song` | `destroy()` frees the song | true |

| | |
|---|---|
| `play()` | from where it is; after the end from the start |
| `pause(on)` | `pause()` stops, `pause(false)` or `play()` goes on |
| `stop()` | silence, and back to the start |
| `seek(seconds)` | to the row at or before that time. Returns the seconds where it is now |
| `seek_order(order, row)` | to a place |
| `select_subsong(number)` | another song of the file |
| `fade_in(seconds)`, `fade_out(seconds)` | fade_out stops at the end |
| `fade(volume, seconds)` | to another volume, times `gain` |
| `fill(seconds)` | puts that much sound into the queue now, before something that stops the game for a while |
| `is_playing()`, `is_paused()` | |
| `destroy()` | call it when you are done |

Read `gain`, `gaps` (how often the queue ran empty) and `waiting` (seconds in the queue now) at any time. `gain` can be changed while it plays.

Several players at once are fine: each has its own song. To play the same file twice, load it twice.

**Buses, effects, positions.** The sound is an ordinary GameMaker sound. Make an emitter, connect it to a bus with `audio_emitter_bus`, and give it as `emitter`. `audio_master_gain` and `audio_falloff_set_model` work as always. Audio groups are the one thing that does not: they hold sounds of the project only, so use a bus, or change `gain`.

## 4. Music that grows with the action

Give the channels names in the tracker. Then:

```gml
// Create
layers = [["Pad 1", "Pad 2"], ["Bass"], ["Kick", "Snare", "Hat"], ["Lead"]];
openmpt_layers(song, layers, 0, 0);                     // only the pads

// when the number of enemies changes
openmpt_layers(song, layers, min(3, enemies), 0.5, OpenMPTWhen.Beat);
```

Level 0 is the first layer alone, 1 the first two, 1.5 half of the third, -1 silence. Muted channels go on silently: they come back in the middle of their music, not at its start.

One channel at a time:

```gml
openmpt_channel_volume(song, 3, 0.5, 2);                // half as loud, over 2 seconds
openmpt_channel_mute(song, 3, true, 0.1, OpenMPTWhen.Measure);
openmpt_channel_pan(song, 3, -1);                       // to the left
openmpt_instrument_mute(song, 5, true);                 // whatever channel it plays in
openmpt_solo(song, [0, 1]);                             // only these; undefined = all again
```

**Another part of the song,** without a break in the sound:

```gml
openmpt_jump(song, 4, 0, OpenMPTWhen.Measure);          // order 4, row 0, when the next measure begins
```

| `OpenMPTWhen` | |
|---|---|
| `Now` | at once |
| `Row`, `Beat`, `Measure` | with the next one, as the song counts them (usually 4 rows a beat, 16 a measure) |
| `Pattern` | when the next order begins |

**The whole song:** `openmpt_set_option(song, option, value, seconds)`.

| `OpenMPTOption` | | Default |
|---|---|---|
| `Volume` | 0 to 4 | 1 |
| `StereoWidth` | 0 = mono, up to 2 | 1 |
| `Tempo` | 0.1 to 4, same pitch | 1 |
| `Pitch` | 0.1 to 4, same tempo | 1 |
| `Loops` | -1 = for ever | 0 |
| `Interpolation` | `OpenMPTInterpolation`: `None` sounds like old sound cards | `Default` = the best |
| `Ramping` | softens the start of notes: -1 = automatic, 0 = off, up to 10 | -1 |
| `Amiga` | `OpenMPTAmiga`: .mod files as an Amiga plays them | `Off` |
| `SampleRate` | 8000 to 192000. The player sets it | 48000 |
| `SeekSamples` | 1 = long notes sound after a seek into them; 0 = seeks are quicker | 1 |

The first four can move over seconds.

## 5. The game follows the music

```gml
openmpt_on_event(song, function(_event)
{
    switch (_event.type)
    {
        case OpenMPTEventType.Beat: pulse = 1; break;
        case OpenMPTEventType.Pattern: show_debug_message(openmpt_get_name(_event.song, OpenMPTName.Pattern, _event.pattern)); break;
        case OpenMPTEventType.End: room_goto_next(); break;
    }
});
```

Events come when the sound is **heard**, not when it is worked out. `_event.late` says how many seconds ago that was: at most about a frame.

The third argument says which events you want: add up values of `OpenMPTEventMask`. Without it you get all but `Row` and `Note`, which come often.

| Event | |
|---|---|
| `Row`, `Beat`, `Measure`, `Pattern` | `order`, `pattern`, `row`, `seconds` |
| `Note` | also `channel`, `note`, `instrument`: one event for each note that starts |
| `Loop` | the song began again; `loops` = how often it did |
| `End` | it is over |

What is heard right now, without events:

```gml
var _s = openmpt_get_state(song);                  // order, pattern, row, seconds, bpm, loops...
var _loud = openmpt_channel_level(song, 3);        // 0 to 1, for a meter
openmpt_get_levels(song, buffer);                  // left and right of all channels: two buffer_f32 each
buffer_set_used_size(buffer, buffer_get_size(buffer));
```

`openmpt_get_levels` writes into your buffer from outside GameMaker: call `buffer_set_used_size` before you copy that buffer or save it. `buffer_peek` works without it, as long as the buffer is a `buffer_fixed`.

## 6. Notes of the game

A coin that always fits the music: a note of the song's own instrument.

```gml
openmpt_note_play(song, 3, 72, 0.9);               // instrument 3, C-6, volume 0.9
```

It joins the song's sound, so it is heard after what waits in the queue (0.15 to 0.2 s), and only while the song plays. In return it can be changed:

```gml
note = openmpt_note_play(song, 3, 72);
openmpt_note_set(song, note, 0.5, -1, 2);          // half as loud, left, two semitones higher (-24 to 24)
openmpt_note_off(song, note);                      // let go of the key
```

For a sound **without that delay**, make a GameMaker sound of the note once, and play it like any other:

```gml
// Create
coin = openmpt_note_sound(song, 3, 72, 0.3);       // the key is held for 0.3 s
// when it happens
audio_play_sound(coin.sound, 10, false);
// Clean Up
coin.destroy();
```

## 7. Songs as sounds and files

```gml
music = openmpt_song_sound(song, true);            // the whole song, as a sound that loops without a seam
audio_play_sound(music.sound, 10, true);
```

That needs no work any more while it plays, has no gaps however slow the game is, and starts at once; but the channels can't be changed and it takes memory: 11 MB a minute. `music.destroy()` frees it. The function needs 0.04 to 0.1 seconds for a minute of music on a desktop, more in a browser.

`openmpt_song_wav(song, "song.wav")` writes a file. `openmpt_song_buffer(song)` gives the buffer.

## 8. Delay and gaps

The music waits in a queue, so that a slow frame does not interrupt it. Because of that, **a change is heard a little later**: `ahead` seconds (0.15) and up to 0.05 more, plus what the device's own output needs.

- For quicker reactions set `ahead: 0.08`. For a game with slow frames set it to 0.3.
- When frames get slow, the player puts more into the queue by itself, up to `ahead_most`, and goes back slowly.
- Before something that stops the game (loading a room, saving), call `player.fill(1)`: the music plays through it.
- If the queue runs empty all the same, there is a gap in the sound; the song goes on from the same place and `player.gaps` counts it.
- **In browsers the sound stops whenever the game stands still.** GameMaker makes its sound on the same thread there; no queue helps against that. It does not say there how far the sound is either: the player goes by the time, and after many minutes the events can be some tens of milliseconds off the sound.

## 9. Facts, names and patterns

```gml
var _i = openmpt_get_info(song);   // title, type, type_long, tracker, duration, bpm, channels, instruments, samples, patterns, orders, subsongs...
show_debug_message(openmpt_get_message(song));                     // the author's comments
openmpt_get_name(song, OpenMPTName.Sample, 1);                     // some authors write whole letters in the sample names
openmpt_find_name(song, OpenMPTName.Channel, "Lead");              // its number, or -1

var _rows = string_split(openmpt_pattern_text(song, 0), "\n", true); // as a tracker shows it
var _cells = string_split(_rows[0], "\t");                           // "C-5 01 v64 A06" for each channel
```

`duration` is that of a song whose `Tempo` is 1.

## 10. All functions

Functions that can fail return an `OpenMPTError`: `Ok` is 0, the others are below 0. `openmpt_last_error()` explains the last one.

**General:** `openmpt_get_version()`, `openmpt_library_version()`, `openmpt_is_ready()`, `openmpt_preferred_rate()`, `openmpt_last_error()`, `openmpt_extensions()`, `openmpt_shutdown()` (frees every song; GameMaker calls it at the end of the game)

**Songs**

| | |
|---|---|
| `openmpt_load(path)` | the song's number, or 0. Included files and files in the save folder |
| `openmpt_load_buffer(buffer, [offset], [size])` | the same from a buffer, which you can delete right after |
| `openmpt_probe(buffer, [offset], [size])` | does this look like a song? |
| `openmpt_free(song)`, `openmpt_exists(song)`, `openmpt_count()` | |
| `openmpt_get_info(song)` | an `OpenMPTInfo` |
| `openmpt_get_message(song)`, `openmpt_get_warnings(song)` | the author's comments; what libopenmpt found odd in the file |
| `openmpt_get_name(song, kind, index)`, `openmpt_find_name(song, kind, name)` | kind: an `OpenMPTName` |
| `openmpt_select_subsong(song, subsong)` | while a player plays it, use `player.select_subsong` |

**Patterns**

| | |
|---|---|
| `openmpt_order_pattern(song, order)` | -1 = the song ends there, -2 = skipped |
| `openmpt_pattern_rows(song, pattern)` | |
| `openmpt_get_cell(song, pattern, row, channel)` | an `OpenMPTCell`: note, instrument, volume, effect |
| `openmpt_pattern_text(song, pattern)` | all of it as text |
| `openmpt_time_at(song, order, row)` | seconds, or -1 when the song never comes there |

**Sound**

| | |
|---|---|
| `openmpt_set_option(song, option, value, [seconds])`, `openmpt_get_option(song, option)` | [section 4](#4-music-that-grows-with-the-action) |
| `openmpt_channel_volume(song, channel, volume, [seconds], [when])` | 0 to 4. channel -1 = all |
| `openmpt_channel_mute(song, channel, muted, [seconds], [when])` | |
| `openmpt_channel_pan(song, channel, pan, [seconds], [when])` | 0 = where the song has it, -1 = left, 1 = right |
| `openmpt_get_channel(song, channel)` | an `OpenMPTStrip`: name, volume, pan, muted |
| `openmpt_channel_level(song, channel)`, `openmpt_get_levels(song, buffer, [offset])` | |
| `openmpt_instrument_volume`, `_mute`, `_pan`, `openmpt_get_instrument` | the same for an instrument. 0 = all |
| `openmpt_jump(song, order, [row], [when])` | |

**Notes**

| | |
|---|---|
| `openmpt_note_play(song, instrument, note, [volume], [pan])` | its number |
| `openmpt_note_set(song, id, volume, pan, semitones)` | no semitones for AdLib instruments |
| `openmpt_note_off`, `openmpt_note_fade`, `openmpt_note_stop(song, id)` | let go; fade; at once |
| `openmpt_note_playing(song, id)` | |

**The engine:** `openmpt_render`, `openmpt_sync`, `openmpt_drop_pending`, `openmpt_seek`, `openmpt_seek_order`, `openmpt_note_render`, `openmpt_on_event`, `openmpt_get_state`: sections 5 and 11

**Tools in GML** (the script `GMOpenMPT_Tools`): `OpenMPTPlayer`, `openmpt_load`, `openmpt_layers`, `openmpt_solo`, `openmpt_note_name(note)`, `openmpt_note_sound(song, instrument, note, [hold], [volume], [longest])`, `openmpt_song_sound(song, [loop], [longest])`, `openmpt_song_buffer(song, [longest])`, `openmpt_song_wav(song, path, [longest])`

`openmpt_song_*` use the song itself: don't call them for a song that a player plays. Load it a second time.

## 11. The engine without the player

For your own queue, or no sound at all:

```gml
var _frames = openmpt_render(song, buffer, 0, 4800);  // stereo, buffer_s16: 4 bytes a frame. 0 = it is over
buffer_set_used_size(buffer, buffer_get_size(buffer)); // before audio_queue_sound or buffer_copy
openmpt_sync(song, frames_heard);                     // events up to there go to the callback
```

There are two places in a song. Changes and seeks work at the first, where the next sound is worked out. Events, `openmpt_get_state` and levels tell about the second, which the player hears: `openmpt_sync` moves it. Frames are counted from the load and never go back. After a seek with an emptied queue, call `openmpt_drop_pending(song)`. Without any `openmpt_sync`, both places are the same.

`openmpt_render(..., OpenMPTFormat.Float32)` writes `buffer_f32`, 8 bytes a frame. A rendered song is the same to the last bit on every tested platform.

## 12. Platforms

- **All:** your project needs the extensions `GMOpenMPT` and `ExtensionCore`, and the scripts `GMOpenMPT_API`, `GMOpenMPT_Tools`, `ExtensionCore_api` and `ExtensionCore_exports`.
- **HTML5:** one JavaScript file with the WebAssembly inside. Chrome or Edge 95, Firefox 100, Safari 15.2 or newer. The sound is made at the rate of the device.
- **Android:** version 6 or newer, all three kinds of processor. **iOS:** 15 or newer.
- **Linux and iPhone** write the names of included files in small letters; `openmpt_load` looks for both.
- File types: `openmpt_extensions()` lists them, about 60. MIDI is not among them. Packed samples in Ogg Vorbis and MP3 work.
