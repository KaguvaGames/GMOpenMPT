// GMOpenMPT: the player and other helpers in GML, on top of the openmpt_* functions. Copy this script with the extension.

/// Opens a song from a file: an included file, or one in the save folder. Returns its number, or 0: openmpt_last_error() says why
/// @param {String} _path
function openmpt_load(_path)
{
    var _b = file_exists(_path) ? buffer_load(_path) : -1;
    // Linux and iPhone: the runner writes included files in small letters
    if (_b < 0 && file_exists(string_lower(_path))) _b = buffer_load(string_lower(_path));
    if (_b < 0) return __openmpt_empty(); // an empty buffer fails with a clear message
    if (buffer_get_size(_b) == 0)
    {
        buffer_delete(_b);
        return __openmpt_empty();
    }
    var _song = openmpt_load_buffer(_b);
    buffer_delete(_b);
    return _song;
}

/// @ignore
function __openmpt_empty()
{
    var _b = buffer_create(1, buffer_fixed, 1);
    var _song = openmpt_load_buffer(_b, 0, 0);
    buffer_delete(_b);
    return _song;
}

/// "C-5", "F#4"... as trackers write it. "" for none, "==" off, "^^" cut, "~~" fade
/// @param {Real} _note 0 to 119, or an OpenMPTNote
function openmpt_note_name(_note)
{
    static _names = ["C-", "C#", "D-", "D#", "E-", "F-", "F#", "G-", "G#", "A-", "A#", "B-"];
    if (_note >= 0) return _names[_note mod 12] + string(_note div 12);
    if (_note == OpenMPTNote.Off) return "==";
    if (_note == OpenMPTNote.Cut) return "^^";
    if (_note == OpenMPTNote.Fade) return "~~";
    return "";
}

/// Music that grows with the action. layers: an array of layers, each an array of channels (numbers, or names from the file).
/// Level 0 = only the first layer, 1 = the first two...; 1.5 = half of the third. -1 = silence
/// @param {Real} _song
/// @param {Array} _layers
/// @param {Real} _level
/// @param {Real} _seconds how long the change takes
/// @param {Real} _when an OpenMPTWhen: start at once, or with the next beat, measure or pattern
function openmpt_layers(_song, _layers, _level, _seconds = 1, _when = OpenMPTWhen.Now)
{
    for (var _i = 0; _i < array_length(_layers); _i++)
    {
        var _volume = clamp(_level - _i + 1, 0, 1);
        for (var _k = 0; _k < array_length(_layers[_i]); _k++)
        {
            var _channel = _layers[_i][_k];
            if (is_string(_channel)) _channel = openmpt_find_name(_song, OpenMPTName.Channel, _channel);
            if (_channel >= 0) openmpt_channel_volume(_song, _channel, _volume, _seconds, _when);
        }
    }
}

/// Only these channels, or all again with undefined
/// @param {Real} _song
/// @param {Any} _channels a number, an array of numbers, or undefined
function openmpt_solo(_song, _channels)
{
    openmpt_channel_mute(_song, -1, _channels != undefined);
    if (_channels == undefined) return;
    if (!is_array(_channels)) _channels = [_channels];
    for (var _i = 0; _i < array_length(_channels); _i++) openmpt_channel_mute(_song, _channels[_i], false);
}

/// A GameMaker sound made by GMOpenMPT. Play .sound like any other; destroy() when it is no longer needed
/// @param {Id.Buffer} _buffer buffer_s16 stereo; it belongs to this from now on
/// @param {Real} _frames
/// @param {Real} _rate
function OpenMPTSound(_buffer, _frames, _rate) constructor
{
    buffer = _buffer;
    frames = _frames;
    rate = _rate;
    seconds = _frames / _rate;
    sound = audio_create_buffer_sound(_buffer, buffer_s16, _rate, 0, _frames * 4, audio_stereo);

    static destroy = function()
    {
        if (sound < 0) return;
        audio_stop_sound(sound);
        audio_free_buffer_sound(sound);
        array_push(__openmpt_bin(), { buffer: buffer, since: current_time, tries: 0 });
        sound = -1;
        buffer = -1;
        __openmpt_wake();
    };
}

/// One note of an instrument as a GameMaker sound, for a sound effect without any delay. Returns an OpenMPTSound, or undefined
/// @param {Real} _song
/// @param {Real} _instrument from 1
/// @param {Real} _note 60 = middle C
/// @param {Real} _hold seconds until the key is let go. Below 0 = never
/// @param {Real} _volume 0 to 1
/// @param {Real} _longest seconds it can have
function openmpt_note_sound(_song, _instrument, _note, _hold = 0.5, _volume = 1, _longest = 4)
{
    var _rate = openmpt_get_option(_song, OpenMPTOption.SampleRate);
    if (_rate <= 0 || _longest <= 0) return undefined;
    var _b = buffer_create(ceil(min(_longest, 120) * _rate) * 4, buffer_fixed, 4);
    var _n = openmpt_note_render(_song, _instrument, _note, _volume, _hold, _b, 0);
    return __openmpt_sound(_b, _n, _rate);
}

/// @ignore Keeps the first _n frames
function __openmpt_sound(_b, _n, _rate)
{
    if (_n <= 0)
    {
        buffer_delete(_b);
        return undefined;
    }
    buffer_set_used_size(_b, buffer_get_size(_b));
    var _fit = buffer_create(_n * 4, buffer_fixed, 4);
    buffer_copy(_b, 0, _n * 4, _fit, 0);
    buffer_set_used_size(_fit, _n * 4);
    buffer_delete(_b);
    return new OpenMPTSound(_fit, _n, _rate);
}

/// The song from where it is, as buffer_s16 stereo. Works it out at once: a minute takes 0.1 to 1 second.
/// Returns { buffer, frames, rate }: delete the buffer when you are done. frames is 0 when there was nothing
/// @param {Real} _song
/// @param {Real} _longest seconds
function openmpt_song_buffer(_song, _longest = 600)
{
    var _rate = openmpt_get_option(_song, OpenMPTOption.SampleRate);
    var _want = openmpt_get_option(_song, OpenMPTOption.Loops) < 0 ? _longest : min(_longest, 600);
    var _most = floor(max(0, _want) * _rate);
    var _room = min(_most, _rate * 60);
    var _b = buffer_create(max(4, _room * 4), buffer_fixed, 4);
    var _n = 0;
    while (_n < _most)
    {
        if (_n == _room)
        {
            _room = min(_most, _room * 2);
            buffer_resize(_b, _room * 4);
        }
        var _got = openmpt_render(_song, _b, _n * 4, min(_room - _n, _rate * 10));
        if (_got <= 0) break;
        _n += _got;
    }
    buffer_set_used_size(_b, buffer_get_size(_b));
    return { buffer: _b, frames: _n, rate: _rate };
}

/// The whole song as a GameMaker sound. It starts the song from its beginning, and leaves it there. Returns an OpenMPTSound, or
/// undefined. With _loop it goes round without a seam (play it with loop = true): it begins with the sounds that ring over from the end
/// @param {Real} _song
/// @param {Bool} _loop
/// @param {Real} _longest seconds
function openmpt_song_sound(_song, _loop = false, _longest = 600)
{
    var _rate = openmpt_get_option(_song, OpenMPTOption.SampleRate);
    if (_rate <= 0) return undefined;
    var _loops = openmpt_get_option(_song, OpenMPTOption.Loops);
    openmpt_seek(_song, 0);
    openmpt_set_option(_song, OpenMPTOption.Loops, _loop ? 2 : 0);
    var _from = openmpt_get_state(_song).rendered;
    var _all = openmpt_song_buffer(_song, _loop ? 2 * _longest + 1 : _longest);
    var _first = 0;
    var _n = _all.frames;
    if (_loop)
    {
        // It was heard three times (or as long as was allowed): the last whole round is the one that loops
        var _s = openmpt_get_state(_song);
        _n = 0;
        if (_s.loops == 2)
        {
            // where each round began: the second one is as long as the third
            openmpt_seek(_song, 0);
            openmpt_set_option(_song, OpenMPTOption.Loops, 1);
            var _start = openmpt_get_state(_song).rendered;
            var _b = buffer_create(_rate * 4, buffer_fixed, 4);
            var _guard = ceil(_longest * 4) + 8;
            while (openmpt_get_state(_song).loops < 1 && _guard-- > 0)
            {
                if (openmpt_render(_song, _b, 0, _rate) <= 0) break;
            }
            buffer_delete(_b);
            _first = openmpt_get_state(_song).loop_frame - _start;
            _n = _s.loop_frame - _from - _first;
        }
    }
    openmpt_set_option(_song, OpenMPTOption.Loops, _loops);
    openmpt_seek(_song, 0);
    openmpt_drop_pending(_song);
    if (_n <= 0 || _n > _longest * _rate)
    {
        buffer_delete(_all.buffer);
        return undefined;
    }
    var _fit = buffer_create(_n * 4, buffer_fixed, 4);
    buffer_copy(_all.buffer, _first * 4, _n * 4, _fit, 0);
    buffer_set_used_size(_fit, _n * 4);
    buffer_delete(_all.buffer);
    return new OpenMPTSound(_fit, _n, _rate);
}

/// Writes the song from where it is into a .wav file. Returns the seconds written
/// @param {Real} _song
/// @param {String} _path in the save folder
/// @param {Real} _longest seconds
function openmpt_song_wav(_song, _path, _longest = 600)
{
    var _all = openmpt_song_buffer(_song, _longest);
    var _bytes = _all.frames * 4;
    if (_bytes > 0)
    {
        var _w = buffer_create(44 + _bytes, buffer_fixed, 1);
        buffer_write(_w, buffer_text, "RIFF");
        buffer_write(_w, buffer_u32, 36 + _bytes);
        buffer_write(_w, buffer_text, "WAVEfmt ");
        buffer_write(_w, buffer_u32, 16);
        buffer_write(_w, buffer_u16, 1);
        buffer_write(_w, buffer_u16, 2);
        buffer_write(_w, buffer_u32, _all.rate);
        buffer_write(_w, buffer_u32, _all.rate * 4);
        buffer_write(_w, buffer_u16, 4);
        buffer_write(_w, buffer_u16, 16);
        buffer_write(_w, buffer_text, "data");
        buffer_write(_w, buffer_u32, _bytes);
        buffer_copy(_all.buffer, 0, _bytes, _w, 44);
        buffer_set_used_size(_w, 44 + _bytes);
        buffer_save(_w, _path);
        buffer_delete(_w);
    }
    buffer_delete(_all.buffer);
    return _all.frames / _all.rate;
}

// ---------------------------------------------------------------------------------------------------------------------
// The player
// ---------------------------------------------------------------------------------------------------------------------

/// Plays a song through GameMaker's audio. It looks after itself every frame until destroy().
///
///     song = openmpt_load("music.it");
///     player = new OpenMPTPlayer(song, { loops: -1 });
///     player.play();
///     ...
///     player.destroy();      // Clean Up: frees the song too, unless own_song is false
///
/// @param {Real} _song from openmpt_load
/// @param {Struct} _options any of the fields below that are no counters, and loops (-1 = for ever)
function OpenMPTPlayer(_song, _options = undefined) constructor
{
    song = _song;
    gain = 1;                // of the sound: changes at once, also while it plays
    ahead = 0.15;            // seconds of sound that wait in the queue, at least. Less = changes are heard sooner, more = safer on slow frames
    ahead_most = 1;          // it grows by itself up to this when frames are slow
    priority = 100;
    emitter = undefined;     // an audio emitter, for a place in the world or for a bus with effects
    own_song = true;         // destroy() frees the song

    // Read these
    gaps = 0;                // how often the queue ran empty
    waiting = 0;             // seconds of sound in the queue now: how long a change takes until it is heard

    __sound = -1;
    __queue = -1;
    __playing = false;
    __paused = false;
    __pieces = [];           // { buffer, start, finish }: GameMaker reads them while they play
    __speed = 1;             // of the clock. For tests
    __piece = 0.05;          // seconds that go into the queue at once, at least: with many small ones GameMaker's sound has dropouts
    __at = 0;                // frames: where GameMaker said it is
    __in = -1;               // frames: what it said last
    __lost = 0;              // frames: how far around it to look
    __again = -1;            // frames: where pieces were queued a second time
    __rendered = 0;          // frames, as the engine counts them
    __base = 0;              // the first frame of this queue
    __heard = 0;             // frames
    __filled = 0;
    __need = 0;
    __fade_to = 1;
    __fade_now = 1;
    __fade_speed = 0;
    __fade_end = false;
    __rate = openmpt_preferred_rate();
    openmpt_set_option(song, OpenMPTOption.SampleRate, __rate);

    if (is_struct(_options))
    {
        var _names = variable_struct_get_names(_options);
        for (var _i = 0; _i < array_length(_names); _i++)
        {
            switch (_names[_i])
            {
                case "loops": openmpt_set_option(song, OpenMPTOption.Loops, _options.loops); break;
                case "gain": gain = _options.gain; break;
                case "ahead": ahead = _options.ahead; break;
                case "ahead_most": ahead_most = _options.ahead_most; break;
                case "priority": priority = _options.priority; break;
                case "emitter": emitter = _options.emitter; break;
                case "own_song": own_song = _options.own_song; break;
                default: show_error("GMOpenMPT: OpenMPTPlayer has no option called " + _names[_i], true);
            }
        }
    }
    __need = ahead;
    array_push(__openmpt_players(), self);
    __openmpt_wake();

    /// From where it is. After the end: from the start
    static play = function()
    {
        if (__paused)
        {
            pause(false);
            return;
        }
        if (__playing) return;
        if (openmpt_get_state(song).finished) openmpt_seek(song, 0);
        openmpt_drop_pending(song);
        __playing = true;
        __paused = false;
        update(0);
    };

    /// Silence at once, and back to the start
    static stop = function()
    {
        __playing = false;
        __paused = false;
        __close();
        openmpt_seek(song, 0);
        openmpt_drop_pending(song);
        __fade_now = 1;
        __fade_to = 1;
    };

    /// @param {Bool} _pause
    static pause = function(_pause = true)
    {
        if (_pause == __paused || !__playing) return;
        __paused = _pause;
        if (__sound < 0) return;
        if (_pause) audio_pause_sound(__sound);
        else audio_resume_sound(__sound);
    };

    static is_playing = function() { return __playing && !__paused; };
    static is_paused = function() { return __paused; };

    /// Goes to that second at once: what was waiting in the queue is not heard
    /// @param {Real} _seconds
    static seek = function(_seconds)
    {
        __close();
        var _at = openmpt_seek(song, _seconds);
        openmpt_drop_pending(song);
        return _at;
    };

    /// @param {Real} _order
    /// @param {Real} _row
    static seek_order = function(_order, _row = 0)
    {
        __close();
        var _at = openmpt_seek_order(song, _order, _row);
        openmpt_drop_pending(song);
        return _at;
    };

    /// @param {Real} _subsong
    static select_subsong = function(_subsong)
    {
        __close();
        var _ok = openmpt_select_subsong(song, _subsong);
        openmpt_drop_pending(song);
        return _ok;
    };

    /// From silence to full in so many seconds
    /// @param {Real} _seconds
    static fade_in = function(_seconds)
    {
        __fade_now = 0;
        fade(1, _seconds);
        play();
    };

    /// To silence; then it stops
    /// @param {Real} _seconds
    static fade_out = function(_seconds)
    {
        fade(0, _seconds);
        __fade_end = true;
        if (_seconds <= 0) stop();
    };

    /// To another volume (times gain)
    /// @param {Real} _volume
    /// @param {Real} _seconds
    static fade = function(_volume, _seconds)
    {
        __fade_end = false;
        __fade_to = _volume;
        __fade_speed = _seconds > 0 ? abs(_volume - __fade_now) / _seconds : 0;
        if (_seconds <= 0) __fade_now = _volume;
    };

    /// Puts so many seconds of sound into the queue now. Before something that stops the game for a while, such as loading a room:
    /// the music goes on through it (not in browsers, where the sound stops with the game)
    /// @param {Real} _seconds
    static fill = function(_seconds)
    {
        if (!__playing || __paused) return;
        update(0);
        __fill(min(_seconds, 60));
    };

    /// Runs by itself every frame
    /// @param {Real} _passed seconds
    static update = function(_passed = delta_time / 1000000)
    {
        if (!__playing || __paused) return;
        var _web = os_browser != browser_not_a_browser;
        if (_web && !audio_system_is_available()) return; // browsers: no sound before the first press
        if (__sound >= 0)
        {
            __clock(_passed);
            if (!audio_is_playing(__sound) && __queue_again())
            {
                gaps++;
                __need = min(max(ahead_most - __piece, ahead), __need * 1.5);
            }
            else if (!audio_is_playing(__sound))
            {
                // It ran empty: over, or the game was too slow
                __heard = __rendered;
                var _over = openmpt_get_state(song).finished;
                __close_sound();
                if (_over)
                {
                    openmpt_sync(song, __rendered);
                    __playing = false;
                    return;
                }
                gaps++;
                __need = min(max(ahead_most - __piece, ahead), __need * 1.5);
            }
        }
        // __fill puts a piece more than this into it. Slow frames need more in the queue. That goes away again slowly
        __need = clamp(_passed * 2.5 + 0.05, max(ahead, __need - _passed * 0.02), max(ahead_most - __piece, ahead));
        __fill(__need);
        if (__sound < 0 && __queue >= 0) __start(_web);

        if (__fade_now != __fade_to)
        {
            var _step = __fade_speed * _passed;
            __fade_now = abs(__fade_to - __fade_now) <= _step ? __fade_to : __fade_now + sign(__fade_to - __fade_now) * _step;
            if (__fade_now == __fade_to && __fade_end)
            {
                stop();
                return;
            }
        }
        if (__sound >= 0) audio_sound_gain(__sound, gain * __fade_now, 0);
        openmpt_sync(song, __heard);
        waiting = (__rendered - __heard) / __rate;
        while (array_length(__pieces) > 0 && __pieces[0].finish < __heard - __rate)
        {
            __throw_away(__pieces[0]);
            array_delete(__pieces, 0, 1);
        }
    };

    static destroy = function()
    {
        var _all = __openmpt_players();
        for (var _i = array_length(_all) - 1; _i >= 0; _i--) if (_all[_i] == self) array_delete(_all, _i, 1);
        __playing = false;
        __paused = false;
        __close();
        if (own_song && song > 0) openmpt_free(song);
        song = 0;
    };

    /// How many frames were heard
    /// @ignore
    static __clock = function(_passed)
    {
        var _moved = _passed * __rate * __speed;
        __heard = min(__rendered, __heard + _moved);
        // The sound device has a clock of its own, and it can stumble: the game's time alone would go wrong little by little, and
        // the queue with it. GameMaker tells where it is inside the piece that plays, but not which one that is. It can only have
        // gone on, about as far as the time that passed. Tried against devices that stumble: tools/measure/clock_model.py
        if (!audio_is_playing(__sound)) return;
        var _in = audio_sound_get_track_position(__sound) * __rate;
        if (is_nan(_in) || _in <= 0) return; // browsers always say 0
        var _found = -1;
        if (_in == __in) _found = __at; // it stands still
        else
        {
            var _aim = __at + _moved, _least = __at - 64 - __lost, _most = _aim + 0.045 * __rate + __lost;
            for (var _i = array_length(__pieces) - 1; _i >= 0; _i--)
            {
                var _piece = __pieces[_i], _now = _piece.start + _in;
                if (_now < _least || _now > _most || _now > _piece.finish + 64) continue;
                if (_found < 0 || abs(_now - _aim) < abs(_found - _aim)) _found = _now;
            }
            if (_found >= 0) __lost = 0;
        }
        __in = _in;
        if (_found < 0)
        {
            // looks further around with every frame until it finds it again
            __at += _moved;
            __lost = min(__lost + _moved * 0.25, 0.5 * __rate);
            return;
        }
        __at = _found;
        // it goes on in steps of some ms: a little towards it each time
        __heard = clamp(__heard + (_found - __heard) * 0.1, 0, __rendered);
    };

    /// @ignore
    static __fill = function(_seconds)
    {
        // Below so many seconds it is filled up, by a whole piece more: no crumbs, and never less than asked for
        if (__queue >= 0 && __rendered - __heard >= _seconds * __rate) return;
        _seconds += min(__piece, _seconds / 2);
        var _want = floor(_seconds * __rate - (__rendered - __heard));
        if (openmpt_get_state(song).finished) return;
        if (__queue < 0)
        {
            __queue = __openmpt_queue_create(__rate);
            __filled = current_time;
            __rendered = openmpt_get_state(song).rendered;
            __base = __rendered;
            __heard = __rendered;
            __at = __rendered;
            __in = -1;
            __lost = 0;
            __again = -1;
            _want = floor(_seconds * __rate);
        }
        var _b = buffer_create(_want * 4, buffer_fixed, 4);
        var _n = openmpt_render(song, _b, 0, _want);
        if (_n <= 0)
        {
            buffer_delete(_b);
            return;
        }
        buffer_set_used_size(_b, _want * 4);
        audio_queue_sound(__queue, _b, 0, _n * 4);
        __rendered += _n;
        array_push(__pieces, { buffer: _b, start: __rendered - _n, finish: __rendered });
    };

    /// @ignore
    static __start = function(_web)
    {
        // Browsers decode what was queued a moment later, and refuse to play a queue that is still empty
        if (_web && current_time - __filled < 60) return;
        if (array_length(__pieces) == 0) return;
        __sound = emitter == undefined ? audio_play_sound(__queue, priority, false) : audio_play_sound_on(emitter, __queue, false, priority);
        if (_web) __sound = __queue; // the id that audio_play_sound returns for a queue means nothing there
        if (_web && !audio_is_playing(__sound))
        {
            __sound = -1;
            __filled = current_time;
        }
    };

    /// The sound ended although there should be more: it ran empty just before the last pieces came, and they were never played.
    /// They go into a new queue
    /// @ignore
    static __queue_again = function()
    {
        if (__rendered - __heard < 0.03 * __rate) return false;
        var _first = -1;
        for (var _i = array_length(__pieces) - 1; _i >= 0 && _first < 0; _i--) if (__pieces[_i].start <= __heard) _first = _i;
        // once for each place: without a sound device it would go on for ever
        if (_first < 0 || __pieces[_first].start <= __again) return false;
        __again = __pieces[_first].start;
        audio_stop_sound(__sound);
        __openmpt_queue_free(__queue);
        __sound = -1;
        __queue = __openmpt_queue_create(__rate);
        __filled = current_time;
        for (var _i = _first; _i < array_length(__pieces); _i++)
        {
            var _piece = __pieces[_i];
            audio_queue_sound(__queue, _piece.buffer, 0, (_piece.finish - _piece.start) * 4);
        }
        __heard = __again;
        __at = __again;
        __in = -1;
        __lost = 0;
        return true;
    };

    /// @ignore
    static __throw_away = function(_piece)
    {
        array_push(__openmpt_bin(), { buffer: _piece.buffer, since: current_time, tries: 0 });
    };

    /// @ignore
    static __close_sound = function()
    {
        if (__sound >= 0) audio_stop_sound(__sound);
        if (__queue >= 0) __openmpt_queue_free(__queue);
        for (var _i = 0; _i < array_length(__pieces); _i++) __throw_away(__pieces[_i]);
        __sound = -1;
        __queue = -1;
        __pieces = [];
    };

    /// @ignore
    static __close = function()
    {
        __close_sound();
        waiting = 0;
    };
}

// ---------------------------------------------------------------------------------------------------------------------
// Inside
// ---------------------------------------------------------------------------------------------------------------------

/// @ignore
function __openmpt_players()
{
    static _all = [];
    return _all;
}

/// Buffers that a sound has played. GameMaker can still hold one for a moment after the sound was stopped, and deleting it then is
/// an error: they wait here for a second
/// @ignore
function __openmpt_bin()
{
    static _bin = [];
    return _bin;
}

/// Starts the time source that keeps players going and empties the bin. It ends when there is nothing left to do
/// @ignore
function __openmpt_wake()
{
    static _inside = { source: -1 };
    if (_inside.source != -1) return _inside;
    _inside.source = time_source_create(time_source_global, 1, time_source_units_frames, __openmpt_every_frame, [], -1);
    time_source_start(_inside.source);
    return _inside;
}

/// @ignore
function __openmpt_every_frame()
{
    var _all = __openmpt_players();
    var _passed = delta_time / 1000000;
    for (var _i = array_length(_all) - 1; _i >= 0; _i--) if (_i < array_length(_all)) _all[_i].update(_passed);

    var _bin = __openmpt_bin();
    while (array_length(_bin) > 0 && current_time - _bin[0].since > 1000)
    {
        var _old = _bin[0];
        array_delete(_bin, 0, 1);
        try
        {
            buffer_delete(_old.buffer);
        }
        catch (_e)
        {
            // still in use: again in a second, for a minute
            _old.since = current_time;
            _old.tries++;
            if (_old.tries < 60) array_push(_bin, _old);
            break;
        }
    }
    if (array_length(_all) == 0 && array_length(_bin) == 0)
    {
        var _inside = __openmpt_wake();
        time_source_destroy(_inside.source);
        _inside.source = -1;
    }
}

/// Makes or frees a play queue. In browsers GameMaker counts its queues wrong when one is freed before a later one, and then two
/// sounds can get the same queue: there the last one is always freed first, and the others wait for it
/// @ignore
function __openmpt_queue_create(_rate)
{
    var _queue = audio_create_play_queue(buffer_s16, _rate, audio_stereo);
    if (os_browser != browser_not_a_browser && _queue >= 0) array_push(__openmpt_web_queues(), { queue: _queue, used: true });
    return _queue;
}

/// @ignore
function __openmpt_queue_free(_queue)
{
    if (os_browser == browser_not_a_browser)
    {
        audio_free_play_queue(_queue);
        return;
    }
    var _all = __openmpt_web_queues();
    for (var _i = 0; _i < array_length(_all); _i++) if (_all[_i].queue == _queue) _all[_i].used = false;
    while (array_length(_all) > 0 && !array_last(_all).used)
    {
        var _last = array_pop(_all);
        audio_free_play_queue(_last.queue);
    }
}

/// @ignore
function __openmpt_web_queues()
{
    static _all = [];
    return _all;
}
