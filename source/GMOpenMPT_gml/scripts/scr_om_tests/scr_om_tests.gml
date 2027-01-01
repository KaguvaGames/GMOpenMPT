// The autotest. The test songs have known notes at known times (tools/music/make_tests.py), and the sound that comes out is
// measured: pitch, time, silence, sides. A part is a list of steps; between two steps some frames pass, so that events arrive.

#macro OM_HZ [220, 329.63, 440, 659.26] // the four channels of the test songs

function om_start()
{
    global.om_state = { passed: 0, failed: 0, lines: [], part: "", index: -1, steps: [], at: 0, frames: 0, done: false, before: 0, bad: 0, time: 0, parts: [], events: [], shared: {}, wait: undefined, since: 0 };
    array_push(global.om_state.parts, ["before any song", om_before], ["facts", om_facts], ["patterns", om_patterns], ["pitch and time", om_sound], ["the same everywhere", om_same_everywhere]);
    array_push(global.om_state.parts, ["mute, volume, pan", om_channels], ["tempo, pitch, rate", om_options], ["seek and subsongs", om_seek], ["events", om_events], ["waiting for the beat", om_when]);
    array_push(global.om_state.parts, ["notes of the game", om_notes], ["broken files", om_broken], ["wrong arguments", om_wrong], ["tools", om_tools], ["sounds and files", om_sounds]);
    array_push(global.om_state.parts, ["the player", om_player], ["slow frames", om_slow], ["several at once", om_several], ["emitter and bus", om_bus], ["long play", om_long], ["speed", om_speed], ["shutdown", om_shutdown]);
}
/// Frees what a part left open when the page is closed in the middle
function om_stop()
{
    var _s = global.om_state.shared;
    if (variable_struct_exists(_s, "player") && _s.player != undefined) _s.player.destroy();
    global.om_state.done = true;
}
/// Call every frame until global.om_state.done
function om_step()
{
    var _t = global.om_state;
    if (_t.done) return;
    _t.frames++;
    if (_t.wait != undefined)
    {
        var _w = _t.wait;
        if (!_w())
        {
            if (current_time - _t.since < 90000) return;
            om_ok(false, "this never ended");
        }
        _t.wait = undefined;
        _t.frames = 0;
    }
    if (_t.frames < 3) return;
    _t.frames = 0;
    if (_t.at < array_length(_t.steps))
    {
        var _s = _t.steps[_t.at];
        _t.at++;
        _s();
        return;
    }
    if (_t.index >= 0)
    {
        om_same(openmpt_count(), 0, "songs left open");
        om_log($"{_t.part}: {_t.passed + _t.failed - _t.before} checks, {_t.failed - _t.bad} bad, {(get_timer() - _t.time) div 1000} ms");
    }
    _t.index++;
    if (_t.index >= array_length(_t.parts))
    {
        _t.part = "";
        _t.done = true;
        return;
    }
    _t.part = _t.parts[_t.index][0];
    _t.before = _t.passed + _t.failed;
    _t.bad = _t.failed;
    _t.time = get_timer();
    _t.shared = {};
    _t.events = [];
    _t.at = 0;
    _t.steps = [function() { var _f = global.om_state.parts[global.om_state.index][1]; _f(); }];
}
function om_log(_line)
{
    array_push(global.om_state.lines, _line);
    show_debug_message("GOM: " + _line);
}
function om_ok(_good, _what)
{
    if (_good)
    {
        global.om_state.passed++;
        return true;
    }
    global.om_state.failed++;
    if (global.om_state.failed - global.om_state.bad <= 12) om_log($"  FAILED {global.om_state.part}: {_what}   [{openmpt_last_error()}]");
    return false;
}
function om_same(_value, _expected, _what) { return om_ok(_value == _expected, $"{_what}: \"{_value}\", expected \"{_expected}\""); }
function om_near(_value, _expected, _error, _what) { return om_ok(is_numeric(_value) && abs(_value - _expected) <= _error, $"{_what}: {_value}, expected {_expected}"); }
/// A song's clock against the game's. Behind is right where the sound device starts late or stumbles (a plain sound is late there
/// too), ahead never is
function om_clock(_value, _expected, _ahead, _what)
{
    var _web = os_browser != browser_not_a_browser, _off = _value - _expected;
    return om_ok(_off <= (_web ? 0.8 : _ahead) && _off >= (_web ? -0.8 : -0.5), $"{_what}: {_value}, expected {_expected}");
}
/// An OpenMPTError, with words in openmpt_last_error when it isn't Ok
function om_code(_code, _expected, _what) { return om_ok(_code == _expected && (openmpt_last_error() != "") == (_expected != 0), $"{_what}: {_code}, expected {_expected}"); }
/// Another step of this part
function om_then(_step) { array_push(global.om_state.steps, _step); }
/// The next step waits until this returns true
function om_until(_test)
{
    global.om_state.wait = _test;
    global.om_state.since = current_time;
}
function om_open(_name, _rate = 24000)
{
    var _song = openmpt_load("openmpt_test/" + _name);
    om_ok(_song != 0, "open " + _name);
    openmpt_set_option(_song, OpenMPTOption.SampleRate, _rate);
    return _song;
}
/// Plays some seconds into a buffer. Returns { buffer, frames, rate }; give it to om_drop
function om_play(_song, _seconds, _block = 4000)
{
    var _rate = openmpt_get_option(_song, OpenMPTOption.SampleRate);
    var _want = round(_seconds * _rate);
    var _b = buffer_create(_want * 4 + 4, buffer_fixed, 4);
    var _n = 0;
    while (_n < _want)
    {
        var _got = openmpt_render(_song, _b, _n * 4, min(_block, _want - _n));
        if (_got <= 0) break;
        _n += _got;
    }
    buffer_set_used_size(_b, buffer_get_size(_b));
    return { buffer: _b, frames: _n, rate: _rate };
}
function om_drop(_sound) { buffer_delete(_sound.buffer); }
/// How strong one pitch is in a piece of 0.2 seconds, 0 to 1. side: 0 = left, 1 = right
function om_tone(_sound, _hz, _from, _side = 0, _long = 0.2)
{
    var _a = floor(_from * _sound.rate), _n = floor(_long * _sound.rate);
    if (_a + _n > _sound.frames) return 0;
    var _turn = 2 * pi * _hz / _sound.rate, _bell = 2 * pi / _n, _s = 0, _c = 0;
    for (var _i = 0; _i < _n; _i++)
    {
        var _x = buffer_peek(_sound.buffer, (_a + _i) * 4 + _side * 2, buffer_s16) * (0.5 - 0.5 * cos(_bell * _i));
        _s += _x * sin(_turn * _i);
        _c += _x * cos(_turn * _i);
    }
    return 4 * sqrt(_s * _s + _c * _c) / _n / 32768;
}
/// The strongest pitch near _hz, in cents from it. Looks from -40 to 40
function om_cents(_sound, _hz, _from)
{
    var _best = 0, _at = 99;
    for (var _k = -40; _k <= 40; _k += 4)
    {
        var _t = om_tone(_sound, _hz * power(2, _k / 1200), _from, 0, 0.5);
        if (_t > _best)
        {
            _best = _t;
            _at = _k;
        }
    }
    return _at;
}
function om_peak(_sound, _from, _to, _side = 0)
{
    var _m = 0;
    for (var _i = floor(_from * _sound.rate); _i < min(_sound.frames, floor(_to * _sound.rate)); _i++) _m = max(_m, abs(buffer_peek(_sound.buffer, _i * 4 + _side * 2, buffer_s16)));
    return _m / 32768;
}
/// The second of the first sample that is louder than _level, or -1
function om_onset(_sound, _from, _level)
{
    for (var _i = floor(_from * _sound.rate); _i < _sound.frames; _i++) if (abs(buffer_peek(_sound.buffer, _i * 4, buffer_s16)) > _level * 32768) return _i / _sound.rate;
    return -1;
}
function om_listen(_event) { array_push(global.om_state.events, _event); }
function om_count(_type)
{
    var _n = 0, _e = global.om_state.events;
    for (var _i = 0; _i < array_length(_e); _i++) if (_e[_i].type == _type) _n++;
    return _n;
}

// ------------------------------------------------------------------------------------------------ the engine

function om_before()
{
    om_same(openmpt_get_version(), "1.0.0", "version");
    om_ok(string_pos("0.8.10", openmpt_library_version()) == 1, "libopenmpt " + openmpt_library_version());
    om_ok(openmpt_is_ready(), "ready");
    om_ok(openmpt_preferred_rate() >= 22050 && openmpt_preferred_rate() <= 48000, $"rate {openmpt_preferred_rate()}");
    var _all = ";" + openmpt_extensions() + ";", _want = ["mod", "xm", "it", "s3m", "mptm", "mtm", "669", "med", "umx"];
    for (var _i = 0; _i < array_length(_want); _i++) om_ok(string_pos(";" + _want[_i] + ";", _all) > 0, "knows ." + _want[_i]);
    om_same(openmpt_count(), 0, "no songs");
    om_ok(!openmpt_exists(1) && !openmpt_free(1) && !openmpt_free(0), "song 1 is not there");
    om_same(openmpt_load("openmpt_test/not_there.it"), 0, "a file that is not there");
    om_ok(openmpt_last_error() != "", "and says so");
    openmpt_shutdown();
}
function om_facts()
{
    var _kinds = ["it", "xm", "s3m", "mod"];
    for (var _i = 0; _i < 4; _i++)
    {
        var _kind = _kinds[_i], _song = om_open("tone." + _kind), _f = openmpt_get_info(_song);
        om_same(_f.title, "GMOpenMPT test " + _kind, "title");
        om_same(_f.type, _kind, "type");
        om_ok(_f.type_long != "" && _f.container == "", "long type " + _f.type_long);
        om_same(_f.channels, 4, "channels");
        om_same(_f.patterns, 2, "patterns");
        om_ok(_f.samples >= 5 && _f.orders >= 2 && _f.subsongs == 1 && _f.subsong == 0, "samples, orders, subsongs");
        om_near(_f.duration, 15.36, 0.001, "duration");
        om_near(_f.bpm, 125, 0.01, "bpm");
        if (_kind != "xm") om_same(openmpt_get_name(_song, OpenMPTName.Sample, 5), "click", "sample 5");
        om_same(openmpt_get_name(_song, OpenMPTName.Sample, 900), "", "no sample 900");
        if (_kind == "it")
        {
            om_same(openmpt_get_name(_song, OpenMPTName.Channel, 1), "Fifth", "channel name");
            om_same(openmpt_get_name(_song, OpenMPTName.Pattern, 1), "Clicks", "pattern name");
            om_same(openmpt_find_name(_song, OpenMPTName.Channel, "HIGH"), 3, "find a channel");
            om_same(openmpt_find_name(_song, OpenMPTName.Channel, "Nobody"), -1, "find nobody");
            om_same(openmpt_get_message(_song), "A test of GMOpenMPT.\nSecond line.", "comments");
        }
        om_ok(openmpt_free(_song), "free");
        om_ok(!openmpt_exists(_song) && openmpt_seek(_song, 1) < 0, "gone");
    }
    var _b = buffer_load("openmpt_test/tone.it");
    om_ok(openmpt_probe(_b), "probe");
    var _more = buffer_create(buffer_get_size(_b) + 100, buffer_fixed, 1);
    buffer_fill(_more, 0, buffer_u8, 77, 100);
    buffer_copy(_b, 0, buffer_get_size(_b), _more, 100);
    om_ok(!openmpt_probe(_more), "no song at the start of this one");
    om_ok(openmpt_probe(_more, 100), "but 100 bytes later");
    var _song = openmpt_load_buffer(_more, 100, buffer_get_size(_b));
    om_ok(_song != 0, "from the middle of a buffer");
    openmpt_free(_song);
    buffer_delete(_b);
    buffer_delete(_more);
}
function om_patterns()
{
    var _song = om_open("tone.it"), _c = openmpt_get_cell(_song, 0, 0, 3);
    om_ok(_c.note == 76 && _c.instrument == 4 && _c.effect == 0, $"cell {_c.note} {_c.instrument}");
    _c = openmpt_get_cell(_song, 1, 4, 0);
    om_ok(_c.note == 60 && _c.instrument == 5 && _c.volume == 64 && _c.volume_command == 1, $"cell {_c.note} {_c.instrument} {_c.volume}");
    om_same(openmpt_get_cell(_song, 1, 5, 0).note, OpenMPTNote.None, "an empty cell");
    om_same(openmpt_get_cell(_song, 1, 0, 2).note, OpenMPTNote.Cut, "a cut");
    om_same(openmpt_order_pattern(_song, 1), 1, "order 1");
    om_same(openmpt_order_pattern(_song, 400), -1, "order 400");
    om_same(openmpt_pattern_rows(_song, 0), 64, "rows");
    var _rows = string_split(openmpt_pattern_text(_song, 0), "\n", true);
    om_same(array_length(_rows), 64, "rows as text");
    var _cells = string_split(_rows[0], "\t");
    om_same(array_length(_cells), 4, "cells as text");
    om_same(string_copy(_cells[0], 1, 6), "A-4 01", "a cell as text");
    om_near(openmpt_time_at(_song, 1, 4), 8.16, 0.0001, "time of order 1, row 4");
    om_same(openmpt_time_at(_song, 77, 0), -1, "time of a place it never comes to");
    openmpt_free(_song);
}
function om_sound()
{
    var _kinds = ["it", "xm", "s3m", "mod"], _hz = OM_HZ;
    for (var _i = 0; _i < 4; _i++)
    {
        var _song = om_open("tone." + _kinds[_i]), _s = om_play(_song, 17);
        om_near(_s.frames / _s.rate, 15.4, 0.15, "it ends");
        for (var _k = 0; _k < 4; _k++) om_near(om_cents(_s, _hz[_k], 2), 0, _kinds[_i] == "mod" ? 24 : 8, $"{_kinds[_i]}: cents of channel {_k}");
        om_near(om_onset(_s, 0, 0.001), 0, 0.01, "starts at once");
        om_near(om_onset(_s, 7.80, 0.01), 8.16, 0.001, "the second click");
        om_near(om_onset(_s, 12.2, 0.01), 12.48, 0.001, "a later click");
        om_ok(om_peak(_s, 8, 8.15) < 0.0003, "silence between the clicks");
        var _state = openmpt_get_state(_song);
        om_ok(_state.finished && _state.ended && _state.order == 1 && _state.row == 63, "the end");
        om_same(openmpt_render(_song, _s.buffer, 0, 100), 0, "no more sound");
        om_drop(_s);
        openmpt_free(_song);
    }
    // float has the same sound
    var _a = om_open("tone.it"), _c = om_open("tone.it");
    var _x = om_play(_a, 0.5), _f = buffer_create(12000 * 8, buffer_fixed, 4), _most = 0;
    om_same(openmpt_render(_c, _f, 0, 12000, OpenMPTFormat.Float32), 12000, "float");
    buffer_set_used_size(_f, buffer_get_size(_f));
    for (var _i = 0; _i < 24000; _i += 7) _most = max(_most, abs(buffer_peek(_f, _i * 4, buffer_f32) * 32768 - buffer_peek(_x.buffer, _i * 2, buffer_s16)));
    om_ok(_most <= 1.01, $"float and int differ by {_most}");
    buffer_delete(_f);
    om_drop(_x);
    openmpt_free(_a);
    openmpt_free(_c);
}
/// The same sound to the last bit on every platform
function om_same_everywhere()
{
    static _files = ["tone.it", "tone.xm", "tone.s3m", "tone.mod", "songs.it", "adlib.s3m"];
    static _sums = ["a1137e32", "f87d375c", "16b224d1", "e678e003", "2978a168", "097185ff"];
    for (var _i = 0; _i < array_length(_files); _i++)
    {
        var _song = om_open(_files[_i], 48000), _s = om_play(_song, 10);
        var _sum = string_copy(buffer_md5(_s.buffer, 0, _s.frames * 4), 1, 8);
        if (_sums[_i] == "") om_log($"  {_files[_i]}: {_sum}");
        else om_same(_sum, _sums[_i], _files[_i]);
        om_drop(_s);
        openmpt_free(_song);
    }
}
function om_channels()
{
    var _hz = OM_HZ, _song = om_open("tone.it"), _s = om_play(_song, 1.5), _full = om_tone(_s, _hz[1], 1);
    om_ok(_full > 0.05, $"loud enough: {_full}");
    om_drop(_s);
    om_code(openmpt_channel_mute(_song, 2, true), 0, "mute");
    om_code(openmpt_channel_volume(_song, 1, 0.5), 0, "volume");
    om_code(openmpt_channel_pan(_song, 0, -1), 0, "pan");
    om_code(openmpt_channel_pan(_song, 3, 1), 0, "pan");
    openmpt_seek(_song, 0);
    _s = om_play(_song, 1.5);
    om_ok(om_tone(_s, _hz[2], 1) < 0.0003, $"a muted channel is silent: {om_tone(_s, _hz[2], 1)}");
    om_near(om_tone(_s, _hz[1], 1) / _full, 0.5, 0.02, "half the volume");
    om_ok(om_tone(_s, _hz[0], 1, 1) < 0.0005 && om_tone(_s, _hz[0], 1, 0) > 0.1, "left");
    om_ok(om_tone(_s, _hz[3], 1, 0) < 0.0005 && om_tone(_s, _hz[3], 1, 1) > 0.1, "right");
    om_drop(_s);
    var _c = openmpt_get_channel(_song, 2), _d = openmpt_get_channel(_song, 3);
    om_ok(_c.muted && _c.volume == 1 && _c.pan == 0 && _c.name == "Middle", "what channel 2 says");
    om_ok(!_d.muted && _d.pan == 1, "what channel 3 says");
    // it comes back in the middle of its note, softly
    openmpt_channel_mute(_song, 2, false, 0.4);
    _s = om_play(_song, 1);
    om_ok(om_tone(_s, _hz[2], 0) < om_tone(_s, _hz[2], 0.15) && om_tone(_s, _hz[2], 0.15) < om_tone(_s, _hz[2], 0.5) && om_tone(_s, _hz[2], 0.6) > 0.05, "it fades in");
    om_drop(_s);
    openmpt_channel_volume(_song, -1, 0);
    _s = om_play(_song, 1);
    om_ok(om_peak(_s, 0.1, 1) < 0.0003, "all silent");
    om_drop(_s);
    openmpt_channel_volume(_song, -1, 1);
    openmpt_channel_pan(_song, -1, 0);
    // instruments
    om_code(openmpt_instrument_mute(_song, 4, true), 0, "mute an instrument");
    om_code(openmpt_instrument_volume(_song, 2, 0.25), 0, "instrument volume");
    om_code(openmpt_instrument_pan(_song, 1, 1), 0, "instrument pan");
    openmpt_seek(_song, 0);
    _s = om_play(_song, 1.5);
    om_ok(om_tone(_s, _hz[3], 1) < 0.0003 && om_tone(_s, _hz[2], 1) > 0.05, "instrument 4 is silent");
    om_near(om_tone(_s, _hz[1], 1) / _full, 0.25, 0.02, "instrument 2");
    om_ok(om_tone(_s, _hz[0], 1, 0) < 0.0005, "instrument 1 is on the right");
    om_ok(openmpt_get_instrument(_song, 4).muted, "what instrument 4 says");
    om_drop(_s);
    // levels
    var _b = buffer_create(32, buffer_fixed, 4);
    om_same(openmpt_get_levels(_song, _b), 4, "levels");
    buffer_set_used_size(_b, 32);
    om_ok(buffer_peek(_b, 0, buffer_f32) < buffer_peek(_b, 4, buffer_f32), "channel 0 is on the right");
    om_ok(buffer_peek(_b, 24, buffer_f32) == 0 && openmpt_channel_level(_song, 3) == 0, "channel 3 is silent");
    om_near(openmpt_channel_level(_song, 2), max(buffer_peek(_b, 16, buffer_f32), buffer_peek(_b, 20, buffer_f32)), 0.0001, "level of channel 2");
    buffer_delete(_b);
    openmpt_free(_song);
}
function om_options()
{
    var _hz = OM_HZ, _song = om_open("tone.it"), _s;
    om_code(openmpt_set_option(_song, OpenMPTOption.Pitch, 1.5), 0, "pitch");
    _s = om_play(_song, 1);
    om_ok(om_tone(_s, _hz[0] * 1.5, 0.5) > 0.05 && om_tone(_s, _hz[0], 0.5) < 0.001, "higher");
    om_drop(_s);
    openmpt_set_option(_song, OpenMPTOption.Pitch, 1);
    om_code(openmpt_set_option(_song, OpenMPTOption.Tempo, 2), 0, "tempo");
    openmpt_seek(_song, 0);
    _s = om_play(_song, 20);
    om_near(_s.frames / _s.rate, 7.7, 0.15, "twice as fast");
    om_near(om_onset(_s, 3.9, 0.01), 4.08, 0.002, "the click comes sooner");
    om_drop(_s);
    openmpt_set_option(_song, OpenMPTOption.Tempo, 1);
    om_near(openmpt_get_option(_song, OpenMPTOption.Tempo), 1, 0.0001, "tempo says 1");
    openmpt_set_option(_song, OpenMPTOption.SampleRate, 44100);
    openmpt_seek(_song, 0);
    _s = om_play(_song, 1);
    om_near(om_cents(_s, _hz[2], 0.4), 0, 4, "another rate, the same pitch");
    om_drop(_s);
    openmpt_set_option(_song, OpenMPTOption.Volume, 0);
    _s = om_play(_song, 0.5);
    om_ok(om_peak(_s, 0.1, 0.5) == 0, "volume 0");
    om_drop(_s);
    openmpt_set_option(_song, OpenMPTOption.Volume, 1);
    om_code(openmpt_channel_pan(_song, 0, -1), 0, "pan");
    openmpt_set_option(_song, OpenMPTOption.StereoWidth, 0);
    _s = om_play(_song, 0.6);
    om_near(om_tone(_s, _hz[0], 0.3, 0), om_tone(_s, _hz[0], 0.3, 1), 0.001, "mono");
    om_drop(_s);
    var _kinds = [OpenMPTInterpolation.None, OpenMPTInterpolation.Linear, OpenMPTInterpolation.Cubic, OpenMPTInterpolation.Sinc, OpenMPTInterpolation.Default];
    for (var _i = 0; _i < 5; _i++)
    {
        om_code(openmpt_set_option(_song, OpenMPTOption.Interpolation, _kinds[_i]), 0, "interpolation");
        om_same(openmpt_get_option(_song, OpenMPTOption.Interpolation), _kinds[_i] == 0 ? OpenMPTInterpolation.Sinc : _kinds[_i], "interpolation says");
    }
    om_code(openmpt_set_option(_song, OpenMPTOption.Interpolation, 3), OpenMPTError.InvalidArgument, "no interpolation 3");
    om_code(openmpt_set_option(_song, OpenMPTOption.Amiga, OpenMPTAmiga.A500), 0, "Amiga");
    om_code(openmpt_set_option(_song, OpenMPTOption.Ramping, 5), 0, "ramping");
    om_code(openmpt_set_option(_song, OpenMPTOption.Tempo, 9), OpenMPTError.InvalidArgument, "tempo 9");
    om_code(openmpt_set_option(_song, OpenMPTOption.SampleRate, 10), OpenMPTError.InvalidArgument, "rate 10");
    om_code(openmpt_set_option(_song, 77, 1), OpenMPTError.InvalidArgument, "option 77");
    openmpt_free(_song);
}
function om_seek()
{
    var _song = om_open("tone.it"), _s;
    om_near(openmpt_seek(_song, 8.2), 8.16, 0.0001, "seek goes to a row");
    var _t = openmpt_get_state(_song);
    om_ok(_t.order == 1 && _t.row == 4 && !_t.finished, $"order {_t.order}, row {_t.row}");
    om_near(openmpt_seek_order(_song, 1, 8), 8.64, 0.0001, "seek to a row");
    _s = om_play(_song, 0.4);
    om_near(om_onset(_s, 0, 0.01), 0, 0.001, "its click is there at once");
    om_drop(_s);
    openmpt_seek(_song, 3);
    _s = om_play(_song, 0.5);
    om_ok(om_tone(_s, 220, 0.2) > 0.05, "a long note sounds after a seek into it");
    om_drop(_s);
    openmpt_seek(_song, 99999);
    om_ok(openmpt_get_state(_song).seconds < 15.4, "a seek behind the end");
    om_same(openmpt_seek(_song, -5), OpenMPTError.InvalidArgument, "a seek before the start");
    om_same(openmpt_seek(_song, 0), 0, "to the start");
    openmpt_set_option(_song, OpenMPTOption.Loops, 2);
    _s = om_play(_song, 60);
    om_near(_s.frames / _s.rate, 3 * 15.36, 0.15, "played three times");
    om_same(openmpt_get_state(_song).loops, 2, "loops");
    om_drop(_s);
    openmpt_free(_song);

    _song = om_open("songs.it");
    var _i = openmpt_get_info(_song);
    om_ok(_i.subsongs == 2 && _i.instruments == 2, "two songs, two instruments");
    om_near(_i.duration, 2.88, 0.001, "the first one");
    om_code(openmpt_select_subsong(_song, 1), 0, "the other one");
    _i = openmpt_get_info(_song);
    om_ok(_i.subsong == 1, "subsong 1");
    om_near(_i.duration, 4.8, 0.001, "and how long it is");
    _t = openmpt_get_state(_song);
    om_ok(_t.order == 3 && _t.pattern == 2 && _t.row == 0, "where it starts");
    _s = om_play(_song, 1);
    om_near(om_cents(_s, 130.81, 0), 0, 12, "its first note");
    om_drop(_s);
    om_code(openmpt_select_subsong(_song, 2), OpenMPTError.InvalidArgument, "no third one");
    openmpt_free(_song);
}
function om_events()
{
    var _t = global.om_state.shared;
    _t.song = om_open("tone.it");
    om_code(openmpt_on_event(_t.song, om_listen, OpenMPTEventMask.All), 0, "on event");
    _t.buffer = buffer_create(48000 * 4, buffer_fixed, 4);
    openmpt_render(_t.song, _t.buffer, 0, 24000);
    om_then(function()
    {
        om_same(array_length(global.om_state.events), 0, "nothing was heard yet");
        om_ok(openmpt_sync(global.om_state.shared.song, 12000) > 0, "half a second was heard");
    });
    om_then(function()
    {
        var _t = global.om_state.shared, _e = global.om_state.events;
        om_same(om_count(OpenMPTEventType.Row), 5, "rows");
        om_same(om_count(OpenMPTEventType.Beat), 2, "beats");
        om_same(om_count(OpenMPTEventType.Measure), 1, "measures");
        om_same(om_count(OpenMPTEventType.Note), 4, "notes");
        om_same(om_count(OpenMPTEventType.Pattern), 1, "patterns");
        for (var _i = 0; _i < array_length(_e); _i++)
        {
            if (_e[_i].type == OpenMPTEventType.Note) om_ok(_e[_i].note == [57, 64, 69, 76][_e[_i].channel] && _e[_i].instrument == _e[_i].channel + 1, "a note");
            if (_e[_i].type == OpenMPTEventType.Row)
            {
                om_near(_e[_i].seconds, _e[_i].row * 0.12, 0.0001, "time of a row");
                om_near(_e[_i].late, 0.5 - _e[_i].row * 0.12, 0.0001, "how late");
                om_same(_e[_i].song, _t.song, "the song's number");
            }
        }
        var _s = openmpt_get_state(_t.song);
        om_near(_s.seconds, 0.5, 0.0001, "what is heard");
        om_ok(_s.rendered == 24000 && _s.heard == 12000 && _s.row == 4, "rendered and heard");
        global.om_state.events = [];
        openmpt_on_event(_t.song, om_listen); // default: no rows, no notes
        var _g = 0;
        while (!openmpt_get_state(_t.song).finished && _g < 100)
        {
            _g++;
            openmpt_render(_t.song, _t.buffer, 0, 12000);
            openmpt_sync(_t.song, openmpt_get_state(_t.song).rendered);
        }
        openmpt_sync(_t.song, openmpt_get_state(_t.song).rendered);
    });
    om_then(function()
    {
        var _t = global.om_state.shared;
        om_ok(om_count(OpenMPTEventType.Row) == 0 && om_count(OpenMPTEventType.Note) == 0, "no rows any more");
        om_same(om_count(OpenMPTEventType.Beat), 30, "beats until the end");
        om_same(om_count(OpenMPTEventType.End), 1, "the end");
        openmpt_on_event(_t.song, undefined);
        global.om_state.events = [];
        openmpt_seek(_t.song, 0);
        openmpt_drop_pending(_t.song);
        openmpt_render(_t.song, _t.buffer, 0, 12000);
        openmpt_sync(_t.song, openmpt_get_state(_t.song).rendered);
    });
    om_then(function()
    {
        var _t = global.om_state.shared;
        om_same(array_length(global.om_state.events), 0, "nobody listens");
        buffer_delete(_t.buffer);
        openmpt_free(_t.song);
    });
}
function om_when()
{
    var _song = om_open("tone.it"), _s = om_play(_song, 0.6);
    om_drop(_s);
    om_code(openmpt_jump(_song, 1, 0, OpenMPTWhen.Beat), 0, "jump with the next beat"); // at 0.96
    _s = om_play(_song, 3);
    om_near(om_onset(_s, 0.45, 0.01), 0.84, 0.001, "the second click of the new place");
    om_ok(om_peak(_s, 0.75, 0.83) < 0.001, "and the silence behind it");
    var _t = openmpt_get_state(_song);
    om_near(_t.seconds, 7.68 + 3.6 - 0.96, 0.001, "the clock jumped too");
    om_drop(_s);
    // a mute that waits for the measure: row 16 is at 1.92
    openmpt_seek(_song, 0);
    _s = om_play(_song, 0.1);
    om_drop(_s);
    openmpt_channel_mute(_song, 0, true, 0, OpenMPTWhen.Measure);
    _s = om_play(_song, 2.4);
    om_ok(om_tone(_s, 220, 1.6) > 0.05 && om_tone(_s, 220, 1.9) < 0.001, "muted with the measure");
    om_drop(_s);
    om_code(openmpt_jump(_song, 99), OpenMPTError.InvalidArgument, "jump to nowhere");
    openmpt_free(_song);
}
function om_notes()
{
    var _song = om_open("songs.it"), _s;
    openmpt_channel_mute(_song, -1, true);
    _s = om_play(_song, 0.1);
    om_drop(_s);
    var _id = openmpt_note_play(_song, 1, 69);
    om_ok(_id > 0 && openmpt_note_playing(_song, _id), "a note");
    _s = om_play(_song, 0.5);
    om_near(om_cents(_s, 440, 0), 0, 4, "its pitch");
    om_drop(_s);
    om_ok(openmpt_note_set(_song, _id, 0.5, -1, 3), "another volume, side and pitch");
    _s = om_play(_song, 0.5);
    var _hz = 440 * power(2, 3 / 12);
    om_ok(om_tone(_s, _hz, 0.2, 0) > 0.05 && om_tone(_s, _hz, 0.2, 1) < 0.001 && om_tone(_s, 440, 0.2, 0) < 0.001, "it is heard");
    om_drop(_s);
    om_ok(openmpt_note_off(_song, _id), "let go");
    _s = om_play(_song, 3);
    om_ok(!openmpt_note_playing(_song, _id) && !openmpt_note_stop(_song, _id) && !openmpt_note_set(_song, _id, 1, 0, 0), "it is over");
    om_drop(_s);
    var _all = [];
    for (var _i = 0; _i < 5; _i++) array_push(_all, openmpt_note_play(_song, 1, 60 + _i * 4, 0.3));
    _s = om_play(_song, 0.3);
    for (var _i = 0; _i < 5; _i++) om_ok(openmpt_note_playing(_song, _all[_i]), "a chord");
    for (var _i = 0; _i < 5; _i++) om_ok(_i mod 2 == 0 ? openmpt_note_stop(_song, _all[_i]) : openmpt_note_fade(_song, _all[_i]), "stop or fade");
    om_drop(_s);
    om_ok(openmpt_note_play(_song, 9, 60) == OpenMPTError.InvalidArgument && openmpt_note_play(_song, 1, 500) == OpenMPTError.InvalidArgument, "wrong ones");
    // alone
    var _b = buffer_create(24000 * 4 * 3, buffer_fixed, 4);
    var _n = openmpt_note_render(_song, 1, 69, 1, 0.5, _b, 0);
    om_ok(_n > 12000 && _n < 72000, $"one note alone: {_n} frames");
    buffer_set_used_size(_b, buffer_get_size(_b));
    var _alone = { buffer: _b, frames: _n, rate: 24000 };
    om_near(om_cents(_alone, 440, 0), 0, 4, "its pitch");
    om_near(om_onset(_alone, 0, 0.01), 0, 0.003, "it starts at once");
    om_drop(_alone);
    openmpt_free(_song);
}
function om_broken()
{
    var _files = ["tone.it", "tone.xm", "tone.s3m", "tone.mod"], _opened = 0, _refused = 0;
    random_set_seed(5);
    for (var _f = 0; _f < 4; _f++)
    {
        var _b = buffer_load("openmpt_test/" + _files[_f]), _size = buffer_get_size(_b);
        for (var _i = 0; _i < 30; _i++)
        {
            var _x = buffer_create(_size, buffer_fixed, 1), _keep = _size;
            buffer_copy(_b, 0, _size, _x, 0);
            if (_i < 12) _keep = (_size * _i) div 12; // cut off
            else repeat (_i) buffer_poke(_x, irandom(_size - 1), buffer_u8, irandom(255)); // damaged
            var _song = openmpt_load_buffer(_x, 0, _keep);
            if (_song == 0)
            {
                _refused++;
                if (openmpt_last_error() == "") om_ok(false, "refused without a reason");
            } else
            {
                _opened++;
                var _s = om_play(_song, 0.2);
                openmpt_get_info(_song);
                openmpt_pattern_text(_song, 0);
                om_drop(_s);
                openmpt_free(_song);
            }
            buffer_delete(_x);
        }
        buffer_delete(_b);
    }
    om_ok(_refused >= 4 && _opened > 40, $"{_opened} damaged files played, {_refused} refused");
    var _noise = buffer_create(5000, buffer_fixed, 1);
    buffer_fill(_noise, 0, buffer_u8, 65, 5000);
    om_ok(openmpt_load_buffer(_noise) == 0 && openmpt_last_error() != "", "no song: " + openmpt_last_error());
    buffer_delete(_noise);
}
function om_wrong()
{
    var _bad = [0, -1, 77, 1.5];
    for (var _i = 0; _i < 4; _i++)
    {
        var _n = _bad[_i];
        om_code(openmpt_set_option(_n, OpenMPTOption.Volume, 1), OpenMPTError.NoSong, $"option of song {_n}");
        om_code(openmpt_channel_mute(_n, 0, true), OpenMPTError.NoSong, "mute");
        om_code(openmpt_jump(_n, 0), OpenMPTError.NoSong, "jump");
        om_code(openmpt_on_event(_n, om_listen), OpenMPTError.NoSong, "on event");
        om_ok(!openmpt_exists(_n) && !openmpt_free(_n), "free");
        om_same(openmpt_get_info(_n).title, "", "info");
        om_same(openmpt_get_state(_n).rows, 0, "state");
        om_same(openmpt_pattern_text(_n, 0), "", "text");
    }
    var _song = om_open("tone.it"), _b = buffer_create(400, buffer_fixed, 4);
    om_ok(openmpt_render(_song, _b, 0, 101) < 0 && openmpt_last_error() != "", "a buffer that is too small");
    om_ok(openmpt_render(_song, _b, 397, 1) < 0, "behind its end");
    om_ok(openmpt_render(_song, _b, -4, 1) < 0, "before its start");
    om_ok(openmpt_render(_song, _b, 0, -1) < 0, "minus one frame");
    om_ok(openmpt_render(77, _b, 0, 1) == OpenMPTError.NoSong, "no song to render");
    om_same(openmpt_render(_song, _b, 0, 0), 0, "no frames");
    om_same(openmpt_render(_song, _b, 0, 100), 100, "just enough room");
    om_code(openmpt_channel_volume(_song, 4, 1), OpenMPTError.InvalidArgument, "channel 4 of 4");
    om_code(openmpt_channel_volume(_song, 0, -1), OpenMPTError.InvalidArgument, "volume -1");
    om_code(openmpt_channel_volume(_song, 0, NaN), OpenMPTError.InvalidArgument, "volume NaN");
    om_code(openmpt_channel_volume(_song, 0, infinity), OpenMPTError.InvalidArgument, "endless volume");
    om_code(openmpt_channel_pan(_song, 0, 2), OpenMPTError.InvalidArgument, "pan 2");
    om_code(openmpt_channel_mute(_song, 0, true, -3), OpenMPTError.InvalidArgument, "minus 3 seconds");
    om_code(openmpt_channel_mute(_song, 0, true, 0, 9), OpenMPTError.InvalidArgument, "when 9");
    om_code(openmpt_instrument_mute(_song, 99, true), OpenMPTError.InvalidArgument, "instrument 99");
    om_code(openmpt_on_event(_song, om_listen, 999), OpenMPTError.InvalidArgument, "mask 999");
    om_same(openmpt_get_name(_song, 88, 0), "", "names of kind 88");
    om_same(openmpt_get_cell(_song, 50, 0, 0).note, OpenMPTNote.None, "pattern 50");
    om_same(openmpt_pattern_rows(_song, -3), 0, "pattern -3");
    om_same(openmpt_get_levels(_song, _b, 390), OpenMPTError.InvalidArgument, "no room for the levels");
    buffer_delete(_b);
    openmpt_free(_song);
    om_ok(!openmpt_free(_song), "freed twice");
}

// ------------------------------------------------------------------------------------------------ the tools in GML

function om_tools()
{
    om_same(openmpt_note_name(60), "C-5", "middle C");
    om_same(openmpt_note_name(58), "A#4", "a black key");
    om_ok(openmpt_note_name(OpenMPTNote.Off) == "==" && openmpt_note_name(OpenMPTNote.None) == "", "no notes");
    var _song = om_open("tone.it"), _hz = OM_HZ;
    openmpt_solo(_song, 1);
    om_ok(openmpt_get_channel(_song, 0).muted && !openmpt_get_channel(_song, 1).muted && openmpt_get_channel(_song, 3).muted, "only channel 1");
    openmpt_solo(_song, [0, 3]);
    om_ok(!openmpt_get_channel(_song, 0).muted && openmpt_get_channel(_song, 1).muted && !openmpt_get_channel(_song, 3).muted, "only 0 and 3");
    openmpt_solo(_song, undefined);
    om_ok(!openmpt_get_channel(_song, 1).muted, "all again");
    var _layers = [["Low"], [1, 2], ["High", "nobody"]];
    openmpt_layers(_song, _layers, 1.5, 0);
    var _s = om_play(_song, 1), _low = om_tone(_s, _hz[0], 0.5);
    om_near(om_tone(_s, _hz[2], 0.5) / _low, 1, 0.03, "the second layer");
    om_near(om_tone(_s, _hz[3], 0.5) / _low, 0.5, 0.03, "half of the third");
    om_drop(_s);
    openmpt_layers(_song, _layers, -1, 0);
    om_same(openmpt_get_channel(_song, 0).volume, 0, "no layer");
    openmpt_free(_song);
}
function om_sounds()
{
    var _song = om_open("tone.mod"), _note = openmpt_note_sound(_song, 1, 69, 0.3);
    om_ok(_note != undefined && audio_exists(_note.sound), "a note as a sound");
    om_ok(_note.seconds > 0.3 && _note.seconds < 3 && audio_sound_length(_note.sound) > 0.3, $"its length: {_note.seconds}");
    _note.destroy();
    _note.destroy();
    om_ok(openmpt_note_sound(_song, 40, 69) == undefined, "no instrument 40");
    // made after another one was freed: in browsers every second one was silent (see tools/web/bridge.js)
    for (var _i = 0; _i < 6; _i++)
    {
        _note = openmpt_note_sound(_song, 1, 69, 0.3);
        om_ok(audio_exists(_note.sound), $"sound {_i + 1} after a freed one: {_note.sound}");
        _note.destroy();
    }
    var _all = openmpt_song_sound(_song);
    om_ok(_all != undefined, "a song as a sound");
    om_near(_all.seconds, 15.4, 0.15, "its length");
    _all.destroy();
    var _loop = openmpt_song_sound(_song, true);
    om_ok(_loop != undefined, "a song that loops");
    om_near(_loop.seconds, 15.36, 0.001, "its round is exact");
    // without a seam: the last and the first sample are neighbours
    var _a = buffer_peek(_loop.buffer, (_loop.frames - 1) * 4, buffer_s16), _b = buffer_peek(_loop.buffer, 0, buffer_s16);
    om_ok(abs(_a - _b) < 2500, $"no jump at the seam: {_a} and {_b}");
    _loop.destroy();
    om_same(openmpt_get_option(_song, OpenMPTOption.Loops), 0, "the loops are as before");
    om_ok(openmpt_song_sound(_song, true, 5) == undefined, "longer than allowed");
    var _text = "gmopenmpt_autotest_song.wav";
    om_near(openmpt_song_wav(_song, _text, 2), 2, 0.0001, "a .wav file");
    var _w = buffer_load(_text);
    om_same(buffer_get_size(_w), 44 + 2 * 24000 * 4, "its size");
    om_same(buffer_peek(_w, 0, buffer_u32), 1179011410, "it starts with RIFF");
    om_ok(buffer_peek(_w, 24, buffer_u32) == 24000 && buffer_peek(_w, 40, buffer_u32) == 192000, "its head");
    buffer_delete(_w);
    file_delete(_text);
    openmpt_free(_song);
}
function om_player()
{
    var _t = global.om_state.shared;
    _t.web = os_browser != browser_not_a_browser;
    _t.song = openmpt_load("openmpt_test/tone.it");
    openmpt_on_event(_t.song, om_listen, OpenMPTEventMask.Row);
    _t.player = new OpenMPTPlayer(_t.song, { loops: -1, gain: 0.3 });
    om_ok(!_t.player.is_playing(), "not yet");
    _t.player.play();
    om_until(function() { return openmpt_get_state(global.om_state.shared.song).heard > 4800; });
    om_then(function()
    {
        var _t = global.om_state.shared;
        _t.at = openmpt_get_state(_t.song).seconds;
        _t.from = current_time;
        om_ok(_t.player.is_playing(), "it plays");
        om_until(function() { return current_time - global.om_state.shared.from > 3000; });
    });
    om_then(function()
    {
        var _t = global.om_state.shared, _real = (current_time - _t.from) / 1000, _s = openmpt_get_state(_t.song);
        om_clock(_s.seconds - _t.at, _real, 0.12, "the clock");
        om_same(_t.player.gaps, 0, "gaps");
        om_ok(_t.player.waiting > 0.02 && _t.player.waiting < 1.01, $"waiting {_t.player.waiting}");
        var _e = global.om_state.events, _late = 0;
        for (var _i = 1; _i < array_length(_e); _i++) if (_e[_i].row != (_e[_i - 1].row + 1) mod 64) om_ok(false, "a row is missing");
        for (var _i = 0; _i < array_length(_e); _i++) _late = max(_late, _e[_i].late);
        om_ok(array_length(_e) > 20, $"{array_length(_e)} rows");
        om_log($"  waiting in the queue {round(_t.player.waiting * 1000)} ms, a row is told at most {round(_late * 1000)} ms late");
        _t.player.pause();
        _t.at = openmpt_get_state(_t.song).heard;
        _t.from = current_time;
        om_ok(_t.player.is_paused() && !_t.player.is_playing(), "paused");
        om_until(function() { return current_time - global.om_state.shared.from > 400; });
    });
    om_then(function()
    {
        var _t = global.om_state.shared;
        om_same(openmpt_get_state(_t.song).heard, _t.at, "the clock stands still");
        _t.player.play();
        om_near(_t.player.seek(8.2), 8.16, 0.001, "seek");
        _t.from = current_time;
        om_until(function() { return current_time - global.om_state.shared.from > 600; });
    });
    om_then(function()
    {
        var _t = global.om_state.shared, _s = openmpt_get_state(_t.song);
        om_clock(_s.seconds, 8.16 + (current_time - _t.from) / 1000, 0.2, "it goes on from there");
        _t.player.fade_out(0.3);
        _t.from = current_time;
        om_until(function() { return !global.om_state.shared.player.is_playing(); });
    });
    om_then(function()
    {
        var _t = global.om_state.shared;
        om_near((current_time - _t.from) / 1000, 0.5, os_browser == browser_not_a_browser ? 0.25 : 1, "faded out");
        om_near(openmpt_get_state(_t.song).seconds, 0, 0.0001, "back at the start");
        // the end comes by itself
        openmpt_set_option(_t.song, OpenMPTOption.Loops, 0);
        openmpt_on_event(_t.song, om_listen, OpenMPTEventMask.End);
        global.om_state.events = [];
        _t.player.seek(14.7);
        _t.player.fade_in(0.1);
        om_until(function() { return !global.om_state.shared.player.is_playing(); });
    });
    om_then(function()
    {
        var _t = global.om_state.shared;
        om_same(om_count(OpenMPTEventType.End), 1, "the end is told");
        om_ok(openmpt_get_state(_t.song).ended && _t.player.gaps == 0, "over, without a gap");
        _t.player.play();
        om_ok(_t.player.is_playing() && openmpt_get_state(_t.song).order == 0, "and again");
        _t.player.stop();
        _t.player.stop();
        _t.player.destroy();
        _t.player.destroy();
        om_ok(!openmpt_exists(_t.song), "the player freed the song");
        _t.player = undefined;
    });
}
/// Makes the game stand still
function om_stall(_ms)
{
    var _to = get_timer() + _ms * 1000, _guard = 0;
    while (get_timer() < _to && _guard < 2000000000) _guard++;
}
function om_slow()
{
    var _t = global.om_state.shared;
    _t.song = openmpt_load("openmpt_test/tone.it");
    _t.player = new OpenMPTPlayer(_t.song, { loops: -1, gain: 0.3 });
    _t.player.play();
    _t.speed = game_get_speed(gamespeed_fps);
    _t.web = os_browser != browser_not_a_browser;
    game_set_speed(15, gamespeed_fps);
    _t.from = current_time;
    om_until(function() { return current_time - global.om_state.shared.from > 4000; });
    om_then(function()
    {
        var _t = global.om_state.shared;
        om_ok(_t.player.gaps <= (_t.web ? 1 : 0), $"15 frames a second: {_t.player.gaps} gaps");
        game_set_speed(_t.speed, gamespeed_fps);
        _t.gaps = _t.player.gaps;
        _t.from = current_time;
        om_until(function() { return current_time - global.om_state.shared.from > 1000; });
    });
    om_then(function()
    {
        // loading a room: the player is told before
        var _t = global.om_state.shared;
        if (_t.web) return; // there the sound stops with the game
        _t.player.fill(1);
        om_stall(700);
    });
    om_then(function()
    {
        var _t = global.om_state.shared;
        if (!_t.web) om_same(_t.player.gaps, _t.gaps, "a stall of 0.7 s after fill(1)");
        // and one it was not told of: it plays on after it
        om_stall(1500);
        _t.from = current_time;
        _t.at = openmpt_get_state(_t.song).seconds;
        om_until(function() { return current_time - global.om_state.shared.from > 1500; });
    });
    om_then(function()
    {
        var _t = global.om_state.shared;
        om_ok(_t.player.is_playing() && openmpt_get_state(_t.song).seconds != _t.at, $"it goes on after a stall of 1.5 s ({_t.player.gaps - _t.gaps} gap)");
        // the sound ends just as a lot was put into the queue: it must be played, not jumped over
        _t.gaps = _t.player.gaps;
        _t.player.fill(2);
        audio_stop_sound(_t.player.__sound);
        _t.at = openmpt_get_state(_t.song).heard;
        _t.from = current_time;
        om_until(function() { return current_time - global.om_state.shared.from > 500; });
    });
    om_then(function()
    {
        var _t = global.om_state.shared;
        var _gone = (openmpt_get_state(_t.song).heard - _t.at) / openmpt_preferred_rate(), _time = (current_time - _t.from) / 1000;
        om_same(_t.player.gaps, _t.gaps + 1, "a sound that ended too early is a gap");
        om_ok(_t.player.is_playing() && _gone < _time + 0.3, $"nothing is jumped over: {_gone} s in {_time} s");
        _t.player.destroy();
        _t.player = undefined;
    });
}
function om_several()
{
    var _t = global.om_state.shared;
    _t.all = [];
    var _files = ["openmpt_test/tone.it", "openmpt_demo/rising_action.it", "openmpt_demo/pocket_rocket.mod", "openmpt_test/adlib.s3m"];
    for (var _i = 0; _i < 4; _i++)
    {
        var _song = openmpt_load(_files[_i]);
        om_ok(_song != 0, _files[_i]);
        array_push(_t.all, new OpenMPTPlayer(_song, { loops: -1, gain: 0.15 }));
        _t.all[_i].play();
    }
    om_same(openmpt_count(), 4, "four songs");
    _t.from = current_time;
    om_until(function() { return current_time - global.om_state.shared.from > 2500; });
    om_then(function()
    {
        var _t = global.om_state.shared;
        for (var _i = 0; _i < 4; _i++)
        {
            if (_t.all[_i].gaps > 0) om_log($"  song {_i}: {_t.all[_i].gaps} gaps");
            om_clock(openmpt_get_state(_t.all[_i].song).heard / openmpt_preferred_rate(), (current_time - _t.from) / 1000, 0.3, $"clock of song {_i}");
        }
        // gone in another order than they came
        _t.all[1].destroy();
        _t.all[3].destroy();
        _t.all[0].destroy();
        var _song = openmpt_load("openmpt_test/tone.mod");
        _t.all[0] = new OpenMPTPlayer(_song);
        _t.all[0].gain = 0.3;
        _t.all[0].play();
        _t.from = current_time;
        om_until(function() { return current_time - global.om_state.shared.from > 1000; });
    });
    om_then(function()
    {
        var _t = global.om_state.shared;
        om_ok(_t.all[0].is_playing() && _t.all[2].is_playing(), "the others play on");
        _t.all[0].destroy();
        _t.all[2].destroy();
    });
}
/// A player on an emitter of a bus with effects: GameMaker's own audio does the rest
function om_bus()
{
    var _t = global.om_state.shared;
    _t.bus = audio_bus_create();
    _t.bus.effects[0] = audio_effect_create(AudioEffectType.LPF2);
    _t.bus.gain = 0.5;
    _t.emitter = audio_emitter_create();
    audio_emitter_bus(_t.emitter, _t.bus);
    _t.song = openmpt_load("openmpt_test/tone.it");
    _t.player = new OpenMPTPlayer(_t.song, { loops: -1, gain: 0.3, emitter: _t.emitter });
    _t.player.play();
    _t.slowest = 0;
    _t.from = current_time;
    om_until(function()
    {
        global.om_state.shared.slowest = max(global.om_state.shared.slowest, delta_time / 1000);
        return current_time - global.om_state.shared.from > 1500;
    });
    om_then(function()
    {
        var _t = global.om_state.shared;
        om_ok(_t.player.is_playing(), "it plays on an emitter");
        om_ok(_t.player.gaps == 0 || _t.slowest > 130, $"{_t.player.gaps} gaps");
        om_clock(openmpt_get_state(_t.song).heard / openmpt_preferred_rate(), (current_time - _t.from) / 1000, 0.35, "the clock on an emitter");
        _t.player.destroy();
        _t.player = undefined;
        audio_emitter_free(_t.emitter);
    });
}
function om_long()
{
    var _t = global.om_state.shared;
    _t.song = openmpt_load("openmpt_demo/rising_action.it");
    _t.player = new OpenMPTPlayer(_t.song, { loops: -1, gain: 0.3 });
    _t.player.play();
    // a clock that goes wrong by 3 in a thousand, much worse than any sound device: the player has to notice
    _t.player.__speed = 1.003;
    _t.from = current_time;
    _t.slowest = 0;
    _t.told = 0;
    _t.trace = [];
    _t.gaps_seen = 0;
    _t.after = 0;
    om_until(function()
    {
        var _t = global.om_state.shared, _p = _t.player, _now = current_time - _t.from;
        _t.slowest = max(_t.slowest, delta_time / 1000);
        // what each frame saw, kept for the last 40 frames: printed (logcat / console only) when a gap comes, to find its cause
        var _in = _p.__sound >= 0 && audio_is_playing(_p.__sound) ? audio_sound_get_track_position(_p.__sound) : -1;
        array_push(_t.trace, $"{_now} d{round(delta_time / 1000)} in{round(_in * 100000) / 100} at{_p.__at - _p.__base} heard{_p.__heard - _p.__base} made{_p.__rendered - _p.__base} lost{round(_p.__lost)} n{array_length(_p.__pieces)} q{_p.__sound}");
        if (array_length(_t.trace) > 40) array_delete(_t.trace, 0, 1);
        if (_p.gaps != _t.gaps_seen)
        {
            _t.gaps_seen = _p.gaps;
            _t.after = 12;
            show_debug_message($"GOM: trace gap {_p.gaps}, pieces start at:");
            var _starts = "";
            for (var _i = 0; _i < array_length(_p.__pieces); _i++) _starts += $" {_p.__pieces[_i].start - _p.__base}";
            show_debug_message("GOM: trace" + _starts);
            for (var _i = 0; _i < array_length(_t.trace); _i++) show_debug_message("GOM: trace " + _t.trace[_i]);
            _t.trace = [];
        }
        else if (_t.after > 0)
        {
            _t.after--;
            show_debug_message("GOM: trace " + array_last(_t.trace));
        }
        if (_now > _t.told && _p.__sound >= 0)
        {
            _t.told = _t.told < 200 ? _t.told + 50 : _t.told + 10000;
            om_log($"  at {_now} ms: GameMaker says {audio_sound_get_track_position(_p.__sound) * 1000} ms, the player {openmpt_get_state(_t.song).heard * 1000 / openmpt_preferred_rate()} ms, waiting {_p.waiting * 1000}");
        }
        return _now > 40000;
    });
    om_then(function()
    {
        var _t = global.om_state.shared, _s = openmpt_get_state(_t.song);
        om_log($"  the longest frame in 40 seconds: {_t.slowest} ms, gaps: {_t.player.gaps}");
        // a machine that stands still for longer than what waits in the queue has a gap: that is no fault of the player
        om_ok(_t.player.gaps == 0 || _t.slowest > 130, "no gaps in 40 seconds");
        // without the correction it would be 0.12 s ahead. Behind is right where the device starts late or stumbles
        var _off = _s.heard / openmpt_preferred_rate() - (current_time - _t.from) / 1000;
        om_log($"  the player's clock against the game's: {_off} s");
        if (_t.player.gaps == 0 && os_browser == browser_not_a_browser) om_ok(_off < 0.06 && _off > -1, $"the clock follows the sound: {_off}");
        om_ok(array_length(_t.player.__pieces) < 120, $"{array_length(_t.player.__pieces)} buffers are kept");
        _t.player.destroy();
        _t.player = undefined;
    });
}
function om_speed()
{
    var _files = ["openmpt_demo/pocket_rocket.mod", "openmpt_demo/rising_action.it"];
    for (var _i = 0; _i < 2; _i++)
    {
        var _a = get_timer(), _song = openmpt_load(_files[_i]), _b = get_timer();
        openmpt_set_option(_song, OpenMPTOption.SampleRate, 48000);
        var _s = om_play(_song, 20, 800), _c = get_timer();
        om_log($"  {_files[_i]}: opened in {string_format((_b - _a) / 1000, 1, 1)} ms, a second of sound takes {string_format((_c - _b) / 20000, 1, 2)} ms");
        om_ok((_c - _b) / 20000 < 1000, "faster than real time");
        om_ok(om_peak(_s, 0, 20) > 0.2, "it sounds");
        om_drop(_s);
        openmpt_free(_song);
    }
}
function om_shutdown()
{
    var _song = om_open("tone.it");
    om_open("tone.mod");
    openmpt_shutdown();
    om_ok(openmpt_count() == 0 && !openmpt_exists(_song), "shutdown frees the songs");
    _song = om_open("tone.it");
    om_ok(_song != 0, "and it works again after it");
    openmpt_free(_song);
}
