// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum OpenMPTError
{
    Ok = 0,
    NoSong = -1,
    InvalidArgument = -2,
    Failed = -3
}

enum OpenMPTOption
{
    Volume = 0,
    StereoWidth = 1,
    Tempo = 2,
    Pitch = 3,
    Loops = 4,
    Interpolation = 5,
    Ramping = 6,
    Amiga = 7,
    SampleRate = 8,
    SeekSamples = 9
}

enum OpenMPTInterpolation
{
    Default = 0,
    None = 1,
    Linear = 2,
    Cubic = 4,
    Sinc = 8
}

enum OpenMPTAmiga
{
    Off = 0,
    Auto = 1,
    A500 = 2,
    A1200 = 3,
    Unfiltered = 4
}

enum OpenMPTWhen
{
    Now = 0,
    Row = 1,
    Beat = 2,
    Measure = 3,
    Pattern = 4
}

enum OpenMPTEventType
{
    Row = 0,
    Beat = 1,
    Measure = 2,
    Pattern = 3,
    Note = 4,
    Loop = 5,
    End = 6
}

enum OpenMPTEventMask
{
    Row = 1,
    Beat = 2,
    Measure = 4,
    Pattern = 8,
    Note = 16,
    Loop = 32,
    End = 64,
    All = 127
}

enum OpenMPTName
{
    Channel = 0,
    Instrument = 1,
    Sample = 2,
    Pattern = 3,
    Order = 4,
    Subsong = 5
}

enum OpenMPTNote
{
    None = -1,
    Off = -2,
    Cut = -3,
    Fade = -4,
    Other = -5
}

enum OpenMPTFormat
{
    Int16 = 0,
    Float32 = 1
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.OpenMPTInfo}
 */
function OpenMPTInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1963355548;

    self.title = undefined;
    self.artist = undefined;
    self.type = undefined;
    self.type_long = undefined;
    self.container = undefined;
    self.tracker = undefined;
    self.date = undefined;
    self.duration = undefined;
    self.bpm = undefined;
    self.channels = undefined;
    self.instruments = undefined;
    self.samples = undefined;
    self.patterns = undefined;
    self.orders = undefined;
    self.subsongs = undefined;
    self.subsong = undefined;

}

/**
 * @returns {Struct.OpenMPTState}
 */
function OpenMPTState() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2026910997;

    self.order = undefined;
    self.pattern = undefined;
    self.row = undefined;
    self.rows = undefined;
    self.seconds = undefined;
    self.tempo = undefined;
    self.speed = undefined;
    self.bpm = undefined;
    self.rows_per_beat = undefined;
    self.rows_per_measure = undefined;
    self.loops = undefined;
    self.playing = undefined;
    self.ended = undefined;
    self.finished = undefined;
    self.rendered = undefined;
    self.heard = undefined;
    self.loop_frame = undefined;

}

/**
 * @returns {Struct.OpenMPTEvent}
 */
function OpenMPTEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 865046792;

    self.type = undefined;
    self.song = undefined;
    self.order = undefined;
    self.pattern = undefined;
    self.row = undefined;
    self.seconds = undefined;
    self.late = undefined;
    self.loops = undefined;
    self.channel = undefined;
    self.note = undefined;
    self.instrument = undefined;

}

/**
 * @returns {Struct.OpenMPTCell}
 */
function OpenMPTCell() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3354660780;

    self.note = undefined;
    self.instrument = undefined;
    self.volume_command = undefined;
    self.volume = undefined;
    self.effect = undefined;
    self.parameter = undefined;

}

/**
 * @returns {Struct.OpenMPTStrip}
 */
function OpenMPTStrip() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3300722086;

    self.name = undefined;
    self.volume = undefined;
    self.pan = undefined;
    self.muted = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __OpenMPTInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OpenMPTInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OpenMPTInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: title, type: String
        if (!is_string(self.title)) show_error($"{_where} :: self.title expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.title));
        buffer_write(_buffer, buffer_string, self.title);

        // field: artist, type: String
        if (!is_string(self.artist)) show_error($"{_where} :: self.artist expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.artist));
        buffer_write(_buffer, buffer_string, self.artist);

        // field: type, type: String
        if (!is_string(self.type)) show_error($"{_where} :: self.type expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.type));
        buffer_write(_buffer, buffer_string, self.type);

        // field: type_long, type: String
        if (!is_string(self.type_long)) show_error($"{_where} :: self.type_long expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.type_long));
        buffer_write(_buffer, buffer_string, self.type_long);

        // field: container, type: String
        if (!is_string(self.container)) show_error($"{_where} :: self.container expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.container));
        buffer_write(_buffer, buffer_string, self.container);

        // field: tracker, type: String
        if (!is_string(self.tracker)) show_error($"{_where} :: self.tracker expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.tracker));
        buffer_write(_buffer, buffer_string, self.tracker);

        // field: date, type: String
        if (!is_string(self.date)) show_error($"{_where} :: self.date expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.date));
        buffer_write(_buffer, buffer_string, self.date);

        // field: duration, type: Float64
        if (!is_numeric(self.duration)) show_error($"{_where} :: self.duration expected number", true);
        buffer_write(_buffer, buffer_f64, self.duration);

        // field: bpm, type: Float64
        if (!is_numeric(self.bpm)) show_error($"{_where} :: self.bpm expected number", true);
        buffer_write(_buffer, buffer_f64, self.bpm);

        // field: channels, type: Int32
        if (!is_numeric(self.channels)) show_error($"{_where} :: self.channels expected number", true);
        buffer_write(_buffer, buffer_s32, self.channels);

        // field: instruments, type: Int32
        if (!is_numeric(self.instruments)) show_error($"{_where} :: self.instruments expected number", true);
        buffer_write(_buffer, buffer_s32, self.instruments);

        // field: samples, type: Int32
        if (!is_numeric(self.samples)) show_error($"{_where} :: self.samples expected number", true);
        buffer_write(_buffer, buffer_s32, self.samples);

        // field: patterns, type: Int32
        if (!is_numeric(self.patterns)) show_error($"{_where} :: self.patterns expected number", true);
        buffer_write(_buffer, buffer_s32, self.patterns);

        // field: orders, type: Int32
        if (!is_numeric(self.orders)) show_error($"{_where} :: self.orders expected number", true);
        buffer_write(_buffer, buffer_s32, self.orders);

        // field: subsongs, type: Int32
        if (!is_numeric(self.subsongs)) show_error($"{_where} :: self.subsongs expected number", true);
        buffer_write(_buffer, buffer_s32, self.subsongs);

        // field: subsong, type: Int32
        if (!is_numeric(self.subsong)) show_error($"{_where} :: self.subsong expected number", true);
        buffer_write(_buffer, buffer_s32, self.subsong);

    }
}

/**
 * @func __OpenMPTInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OpenMPTInfo}
 * @ignore
 */
function __OpenMPTInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OpenMPTInfo();
    with (_inst)
    {
        // field: title, type: String
        buffer_read(_buffer, buffer_u32);
        self.title = buffer_read(_buffer, buffer_string);

        // field: artist, type: String
        buffer_read(_buffer, buffer_u32);
        self.artist = buffer_read(_buffer, buffer_string);

        // field: type, type: String
        buffer_read(_buffer, buffer_u32);
        self.type = buffer_read(_buffer, buffer_string);

        // field: type_long, type: String
        buffer_read(_buffer, buffer_u32);
        self.type_long = buffer_read(_buffer, buffer_string);

        // field: container, type: String
        buffer_read(_buffer, buffer_u32);
        self.container = buffer_read(_buffer, buffer_string);

        // field: tracker, type: String
        buffer_read(_buffer, buffer_u32);
        self.tracker = buffer_read(_buffer, buffer_string);

        // field: date, type: String
        buffer_read(_buffer, buffer_u32);
        self.date = buffer_read(_buffer, buffer_string);

        // field: duration, type: Float64
        self.duration = buffer_read(_buffer, buffer_f64);

        // field: bpm, type: Float64
        self.bpm = buffer_read(_buffer, buffer_f64);

        // field: channels, type: Int32
        self.channels = buffer_read(_buffer, buffer_s32);

        // field: instruments, type: Int32
        self.instruments = buffer_read(_buffer, buffer_s32);

        // field: samples, type: Int32
        self.samples = buffer_read(_buffer, buffer_s32);

        // field: patterns, type: Int32
        self.patterns = buffer_read(_buffer, buffer_s32);

        // field: orders, type: Int32
        self.orders = buffer_read(_buffer, buffer_s32);

        // field: subsongs, type: Int32
        self.subsongs = buffer_read(_buffer, buffer_s32);

        // field: subsong, type: Int32
        self.subsong = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __OpenMPTState_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OpenMPTState} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OpenMPTState_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: order, type: Int32
        if (!is_numeric(self.order)) show_error($"{_where} :: self.order expected number", true);
        buffer_write(_buffer, buffer_s32, self.order);

        // field: pattern, type: Int32
        if (!is_numeric(self.pattern)) show_error($"{_where} :: self.pattern expected number", true);
        buffer_write(_buffer, buffer_s32, self.pattern);

        // field: row, type: Int32
        if (!is_numeric(self.row)) show_error($"{_where} :: self.row expected number", true);
        buffer_write(_buffer, buffer_s32, self.row);

        // field: rows, type: Int32
        if (!is_numeric(self.rows)) show_error($"{_where} :: self.rows expected number", true);
        buffer_write(_buffer, buffer_s32, self.rows);

        // field: seconds, type: Float64
        if (!is_numeric(self.seconds)) show_error($"{_where} :: self.seconds expected number", true);
        buffer_write(_buffer, buffer_f64, self.seconds);

        // field: tempo, type: Float64
        if (!is_numeric(self.tempo)) show_error($"{_where} :: self.tempo expected number", true);
        buffer_write(_buffer, buffer_f64, self.tempo);

        // field: speed, type: Int32
        if (!is_numeric(self.speed)) show_error($"{_where} :: self.speed expected number", true);
        buffer_write(_buffer, buffer_s32, self.speed);

        // field: bpm, type: Float64
        if (!is_numeric(self.bpm)) show_error($"{_where} :: self.bpm expected number", true);
        buffer_write(_buffer, buffer_f64, self.bpm);

        // field: rows_per_beat, type: Int32
        if (!is_numeric(self.rows_per_beat)) show_error($"{_where} :: self.rows_per_beat expected number", true);
        buffer_write(_buffer, buffer_s32, self.rows_per_beat);

        // field: rows_per_measure, type: Int32
        if (!is_numeric(self.rows_per_measure)) show_error($"{_where} :: self.rows_per_measure expected number", true);
        buffer_write(_buffer, buffer_s32, self.rows_per_measure);

        // field: loops, type: Int32
        if (!is_numeric(self.loops)) show_error($"{_where} :: self.loops expected number", true);
        buffer_write(_buffer, buffer_s32, self.loops);

        // field: playing, type: Int32
        if (!is_numeric(self.playing)) show_error($"{_where} :: self.playing expected number", true);
        buffer_write(_buffer, buffer_s32, self.playing);

        // field: ended, type: Bool
        if (!is_bool(self.ended)) show_error($"{_where} :: self.ended expected bool", true);
        buffer_write(_buffer, buffer_bool, self.ended);

        // field: finished, type: Bool
        if (!is_bool(self.finished)) show_error($"{_where} :: self.finished expected bool", true);
        buffer_write(_buffer, buffer_bool, self.finished);

        // field: rendered, type: Float64
        if (!is_numeric(self.rendered)) show_error($"{_where} :: self.rendered expected number", true);
        buffer_write(_buffer, buffer_f64, self.rendered);

        // field: heard, type: Float64
        if (!is_numeric(self.heard)) show_error($"{_where} :: self.heard expected number", true);
        buffer_write(_buffer, buffer_f64, self.heard);

        // field: loop_frame, type: Float64
        if (!is_numeric(self.loop_frame)) show_error($"{_where} :: self.loop_frame expected number", true);
        buffer_write(_buffer, buffer_f64, self.loop_frame);

    }
}

/**
 * @func __OpenMPTState_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OpenMPTState}
 * @ignore
 */
function __OpenMPTState_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OpenMPTState();
    with (_inst)
    {
        // field: order, type: Int32
        self.order = buffer_read(_buffer, buffer_s32);

        // field: pattern, type: Int32
        self.pattern = buffer_read(_buffer, buffer_s32);

        // field: row, type: Int32
        self.row = buffer_read(_buffer, buffer_s32);

        // field: rows, type: Int32
        self.rows = buffer_read(_buffer, buffer_s32);

        // field: seconds, type: Float64
        self.seconds = buffer_read(_buffer, buffer_f64);

        // field: tempo, type: Float64
        self.tempo = buffer_read(_buffer, buffer_f64);

        // field: speed, type: Int32
        self.speed = buffer_read(_buffer, buffer_s32);

        // field: bpm, type: Float64
        self.bpm = buffer_read(_buffer, buffer_f64);

        // field: rows_per_beat, type: Int32
        self.rows_per_beat = buffer_read(_buffer, buffer_s32);

        // field: rows_per_measure, type: Int32
        self.rows_per_measure = buffer_read(_buffer, buffer_s32);

        // field: loops, type: Int32
        self.loops = buffer_read(_buffer, buffer_s32);

        // field: playing, type: Int32
        self.playing = buffer_read(_buffer, buffer_s32);

        // field: ended, type: Bool
        self.ended = bool(buffer_read(_buffer, buffer_bool));

        // field: finished, type: Bool
        self.finished = bool(buffer_read(_buffer, buffer_bool));

        // field: rendered, type: Float64
        self.rendered = buffer_read(_buffer, buffer_f64);

        // field: heard, type: Float64
        self.heard = buffer_read(_buffer, buffer_f64);

        // field: loop_frame, type: Float64
        self.loop_frame = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __OpenMPTEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OpenMPTEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OpenMPTEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: type, type: enum OpenMPTEventType

        if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
        buffer_write(_buffer, buffer_s32, self.type);

        // field: song, type: Float64
        if (!is_numeric(self.song)) show_error($"{_where} :: self.song expected number", true);
        buffer_write(_buffer, buffer_f64, self.song);

        // field: order, type: Int32
        if (!is_numeric(self.order)) show_error($"{_where} :: self.order expected number", true);
        buffer_write(_buffer, buffer_s32, self.order);

        // field: pattern, type: Int32
        if (!is_numeric(self.pattern)) show_error($"{_where} :: self.pattern expected number", true);
        buffer_write(_buffer, buffer_s32, self.pattern);

        // field: row, type: Int32
        if (!is_numeric(self.row)) show_error($"{_where} :: self.row expected number", true);
        buffer_write(_buffer, buffer_s32, self.row);

        // field: seconds, type: Float64
        if (!is_numeric(self.seconds)) show_error($"{_where} :: self.seconds expected number", true);
        buffer_write(_buffer, buffer_f64, self.seconds);

        // field: late, type: Float64
        if (!is_numeric(self.late)) show_error($"{_where} :: self.late expected number", true);
        buffer_write(_buffer, buffer_f64, self.late);

        // field: loops, type: Int32
        if (!is_numeric(self.loops)) show_error($"{_where} :: self.loops expected number", true);
        buffer_write(_buffer, buffer_s32, self.loops);

        // field: channel, type: Int32
        if (!is_numeric(self.channel)) show_error($"{_where} :: self.channel expected number", true);
        buffer_write(_buffer, buffer_s32, self.channel);

        // field: note, type: Int32
        if (!is_numeric(self.note)) show_error($"{_where} :: self.note expected number", true);
        buffer_write(_buffer, buffer_s32, self.note);

        // field: instrument, type: Int32
        if (!is_numeric(self.instrument)) show_error($"{_where} :: self.instrument expected number", true);
        buffer_write(_buffer, buffer_s32, self.instrument);

    }
}

/**
 * @func __OpenMPTEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OpenMPTEvent}
 * @ignore
 */
function __OpenMPTEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OpenMPTEvent();
    with (_inst)
    {
        // field: type, type: enum OpenMPTEventType
        self.type = buffer_read(_buffer, buffer_s32);

        // field: song, type: Float64
        self.song = buffer_read(_buffer, buffer_f64);

        // field: order, type: Int32
        self.order = buffer_read(_buffer, buffer_s32);

        // field: pattern, type: Int32
        self.pattern = buffer_read(_buffer, buffer_s32);

        // field: row, type: Int32
        self.row = buffer_read(_buffer, buffer_s32);

        // field: seconds, type: Float64
        self.seconds = buffer_read(_buffer, buffer_f64);

        // field: late, type: Float64
        self.late = buffer_read(_buffer, buffer_f64);

        // field: loops, type: Int32
        self.loops = buffer_read(_buffer, buffer_s32);

        // field: channel, type: Int32
        self.channel = buffer_read(_buffer, buffer_s32);

        // field: note, type: Int32
        self.note = buffer_read(_buffer, buffer_s32);

        // field: instrument, type: Int32
        self.instrument = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __OpenMPTCell_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OpenMPTCell} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OpenMPTCell_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: note, type: Int32
        if (!is_numeric(self.note)) show_error($"{_where} :: self.note expected number", true);
        buffer_write(_buffer, buffer_s32, self.note);

        // field: instrument, type: Int32
        if (!is_numeric(self.instrument)) show_error($"{_where} :: self.instrument expected number", true);
        buffer_write(_buffer, buffer_s32, self.instrument);

        // field: volume_command, type: Int32
        if (!is_numeric(self.volume_command)) show_error($"{_where} :: self.volume_command expected number", true);
        buffer_write(_buffer, buffer_s32, self.volume_command);

        // field: volume, type: Int32
        if (!is_numeric(self.volume)) show_error($"{_where} :: self.volume expected number", true);
        buffer_write(_buffer, buffer_s32, self.volume);

        // field: effect, type: Int32
        if (!is_numeric(self.effect)) show_error($"{_where} :: self.effect expected number", true);
        buffer_write(_buffer, buffer_s32, self.effect);

        // field: parameter, type: Int32
        if (!is_numeric(self.parameter)) show_error($"{_where} :: self.parameter expected number", true);
        buffer_write(_buffer, buffer_s32, self.parameter);

    }
}

/**
 * @func __OpenMPTCell_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OpenMPTCell}
 * @ignore
 */
function __OpenMPTCell_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OpenMPTCell();
    with (_inst)
    {
        // field: note, type: Int32
        self.note = buffer_read(_buffer, buffer_s32);

        // field: instrument, type: Int32
        self.instrument = buffer_read(_buffer, buffer_s32);

        // field: volume_command, type: Int32
        self.volume_command = buffer_read(_buffer, buffer_s32);

        // field: volume, type: Int32
        self.volume = buffer_read(_buffer, buffer_s32);

        // field: effect, type: Int32
        self.effect = buffer_read(_buffer, buffer_s32);

        // field: parameter, type: Int32
        self.parameter = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __OpenMPTStrip_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.OpenMPTStrip} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __OpenMPTStrip_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: volume, type: Float64
        if (!is_numeric(self.volume)) show_error($"{_where} :: self.volume expected number", true);
        buffer_write(_buffer, buffer_f64, self.volume);

        // field: pan, type: Float64
        if (!is_numeric(self.pan)) show_error($"{_where} :: self.pan expected number", true);
        buffer_write(_buffer, buffer_f64, self.pan);

        // field: muted, type: Bool
        if (!is_bool(self.muted)) show_error($"{_where} :: self.muted expected bool", true);
        buffer_write(_buffer, buffer_bool, self.muted);

    }
}

/**
 * @func __OpenMPTStrip_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.OpenMPTStrip}
 * @ignore
 */
function __OpenMPTStrip_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new OpenMPTStrip();
    with (_inst)
    {
        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: volume, type: Float64
        self.volume = buffer_read(_buffer, buffer_f64);

        // field: pan, type: Float64
        self.pan = buffer_read(_buffer, buffer_f64);

        // field: muted, type: Bool
        self.muted = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function openmpt_get_version (no wrapper is required)


// Skipping function openmpt_library_version (no wrapper is required)


// Skipping function openmpt_is_ready (no wrapper is required)


// Skipping function openmpt_preferred_rate (no wrapper is required)


// Skipping function openmpt_last_error (no wrapper is required)


// Skipping function openmpt_extensions (no wrapper is required)


// Skipping function openmpt_shutdown (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Bool}
 */
function openmpt_probe(_buffer, _offset, _size)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: optional<Float64>
    if (is_undefined(_offset))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _offset);
    }

    // param: _size, type: optional<Float64>
    if (is_undefined(_size))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _size);
    }

    __GMOpenMPT_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __openmpt_probe(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function openmpt_load_buffer(_buffer, _offset, _size)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: optional<Float64>
    if (is_undefined(_offset))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _offset);
    }

    // param: _size, type: optional<Float64>
    if (is_undefined(_size))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _size);
    }

    __GMOpenMPT_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __openmpt_load_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function openmpt_free (no wrapper is required)


// Skipping function openmpt_exists (no wrapper is required)


// Skipping function openmpt_count (no wrapper is required)


/**
 * @param {Real} _song
 * @returns {Struct.OpenMPTInfo}
 */
function openmpt_get_info(_song)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __openmpt_get_info(_song, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OpenMPTInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function openmpt_get_message (no wrapper is required)


// Skipping function openmpt_get_warnings (no wrapper is required)


// Skipping function openmpt_get_name (no wrapper is required)


// Skipping function openmpt_find_name (no wrapper is required)


// Skipping function openmpt_select_subsong (no wrapper is required)


// Skipping function openmpt_order_pattern (no wrapper is required)


// Skipping function openmpt_pattern_rows (no wrapper is required)


/**
 * @param {Real} _song
 * @param {Real} _pattern
 * @param {Real} _row
 * @param {Real} _channel
 * @returns {Struct.OpenMPTCell}
 */
function openmpt_get_cell(_song, _pattern, _row, _channel)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _song, type: Float64
    if (!is_numeric(_song)) show_error($"{_GMFUNCTION_} :: _song expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _song);

    // param: _pattern, type: Int32
    if (!is_numeric(_pattern)) show_error($"{_GMFUNCTION_} :: _pattern expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _pattern);

    // param: _row, type: Int32
    if (!is_numeric(_row)) show_error($"{_GMFUNCTION_} :: _row expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _row);

    // param: _channel, type: Int32
    if (!is_numeric(_channel)) show_error($"{_GMFUNCTION_} :: _channel expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _channel);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __openmpt_get_cell(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OpenMPTCell_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function openmpt_pattern_text (no wrapper is required)


// Skipping function openmpt_time_at (no wrapper is required)


/**
 * @param {Real} _song
 * @param {Real} _option
 * @param {Real} _value
 * @param {Real} _seconds
 * @returns {Real}
 */
function openmpt_set_option(_song, _option, _value, _seconds)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _song, type: Float64
    if (!is_numeric(_song)) show_error($"{_GMFUNCTION_} :: _song expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _song);

    // param: _option, type: Int32
    if (!is_numeric(_option)) show_error($"{_GMFUNCTION_} :: _option expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _option);

    // param: _value, type: Float64
    if (!is_numeric(_value)) show_error($"{_GMFUNCTION_} :: _value expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _value);

    // param: _seconds, type: optional<Float64>
    if (is_undefined(_seconds))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_seconds)) show_error($"{_GMFUNCTION_} :: _seconds expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _seconds);
    }

    var __return_value__ = __openmpt_set_option(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function openmpt_get_option (no wrapper is required)


/**
 * @param {Real} _song
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _frames
 * @param {Real} _format
 * @returns {Real}
 */
function openmpt_render(_song, _buffer, _offset, _frames, _format)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _song, type: Float64
    if (!is_numeric(_song)) show_error($"{_GMFUNCTION_} :: _song expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _song);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _frames, type: Int32
    if (!is_numeric(_frames)) show_error($"{_GMFUNCTION_} :: _frames expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _frames);

    // param: _format, type: optional<Int32>
    if (is_undefined(_format))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
        buffer_write(__args_buffer__, buffer_s32, _format);
    }

    __GMOpenMPT_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __openmpt_render(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function openmpt_sync (no wrapper is required)


// Skipping function openmpt_drop_pending (no wrapper is required)


/**
 * @param {Real} _song
 * @param {Function} _callback
 * @param {Real} _mask
 * @returns {Real}
 */
function openmpt_on_event(_song, _callback, _mask)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMOpenMPT_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _song, type: Float64
    if (!is_numeric(_song)) show_error($"{_GMFUNCTION_} :: _song expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _song);

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    // param: _mask, type: optional<Int32>
    if (is_undefined(_mask))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_mask)) show_error($"{_GMFUNCTION_} :: _mask expected number", true);
        buffer_write(__args_buffer__, buffer_s32, _mask);
    }

    var __return_value__ = __openmpt_on_event(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _song
 * @returns {Struct.OpenMPTState}
 */
function openmpt_get_state(_song)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __openmpt_get_state(_song, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OpenMPTState_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function openmpt_seek (no wrapper is required)


// Skipping function openmpt_seek_order (no wrapper is required)


/**
 * @param {Real} _song
 * @param {Real} _order
 * @param {Real} _row
 * @param {Enum.OpenMPTWhen} _when
 * @returns {Real}
 */
function openmpt_jump(_song, _order, _row, _when)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _song, type: Float64
    if (!is_numeric(_song)) show_error($"{_GMFUNCTION_} :: _song expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _song);

    // param: _order, type: Int32
    if (!is_numeric(_order)) show_error($"{_GMFUNCTION_} :: _order expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _order);

    // param: _row, type: optional<Int32>
    if (is_undefined(_row))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_row)) show_error($"{_GMFUNCTION_} :: _row expected number", true);
        buffer_write(__args_buffer__, buffer_s32, _row);
    }

    // param: _when, type: optional<enum OpenMPTWhen>
    if (is_undefined(_when))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);

        if (!is_numeric(_when)) show_error($"{_GMFUNCTION_} :: _when expected number", true);
        buffer_write(__args_buffer__, buffer_s32, _when);
    }

    var __return_value__ = __openmpt_jump(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _song
 * @param {Real} _channel
 * @param {Real} _volume
 * @param {Real} _seconds
 * @param {Enum.OpenMPTWhen} _when
 * @returns {Real}
 */
function openmpt_channel_volume(_song, _channel, _volume, _seconds, _when)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _song, type: Float64
    if (!is_numeric(_song)) show_error($"{_GMFUNCTION_} :: _song expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _song);

    // param: _channel, type: Int32
    if (!is_numeric(_channel)) show_error($"{_GMFUNCTION_} :: _channel expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _channel);

    // param: _volume, type: Float64
    if (!is_numeric(_volume)) show_error($"{_GMFUNCTION_} :: _volume expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _volume);

    // param: _seconds, type: optional<Float64>
    if (is_undefined(_seconds))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_seconds)) show_error($"{_GMFUNCTION_} :: _seconds expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _seconds);
    }

    // param: _when, type: optional<enum OpenMPTWhen>
    if (is_undefined(_when))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);

        if (!is_numeric(_when)) show_error($"{_GMFUNCTION_} :: _when expected number", true);
        buffer_write(__args_buffer__, buffer_s32, _when);
    }

    var __return_value__ = __openmpt_channel_volume(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _song
 * @param {Real} _channel
 * @param {Bool} _muted
 * @param {Real} _seconds
 * @param {Enum.OpenMPTWhen} _when
 * @returns {Real}
 */
function openmpt_channel_mute(_song, _channel, _muted, _seconds, _when)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _song, type: Float64
    if (!is_numeric(_song)) show_error($"{_GMFUNCTION_} :: _song expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _song);

    // param: _channel, type: Int32
    if (!is_numeric(_channel)) show_error($"{_GMFUNCTION_} :: _channel expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _channel);

    // param: _muted, type: Bool
    if (!is_bool(_muted)) show_error($"{_GMFUNCTION_} :: _muted expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _muted);

    // param: _seconds, type: optional<Float64>
    if (is_undefined(_seconds))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_seconds)) show_error($"{_GMFUNCTION_} :: _seconds expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _seconds);
    }

    // param: _when, type: optional<enum OpenMPTWhen>
    if (is_undefined(_when))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);

        if (!is_numeric(_when)) show_error($"{_GMFUNCTION_} :: _when expected number", true);
        buffer_write(__args_buffer__, buffer_s32, _when);
    }

    var __return_value__ = __openmpt_channel_mute(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _song
 * @param {Real} _channel
 * @param {Real} _pan
 * @param {Real} _seconds
 * @param {Enum.OpenMPTWhen} _when
 * @returns {Real}
 */
function openmpt_channel_pan(_song, _channel, _pan, _seconds, _when)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _song, type: Float64
    if (!is_numeric(_song)) show_error($"{_GMFUNCTION_} :: _song expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _song);

    // param: _channel, type: Int32
    if (!is_numeric(_channel)) show_error($"{_GMFUNCTION_} :: _channel expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _channel);

    // param: _pan, type: Float64
    if (!is_numeric(_pan)) show_error($"{_GMFUNCTION_} :: _pan expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _pan);

    // param: _seconds, type: optional<Float64>
    if (is_undefined(_seconds))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_seconds)) show_error($"{_GMFUNCTION_} :: _seconds expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _seconds);
    }

    // param: _when, type: optional<enum OpenMPTWhen>
    if (is_undefined(_when))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);

        if (!is_numeric(_when)) show_error($"{_GMFUNCTION_} :: _when expected number", true);
        buffer_write(__args_buffer__, buffer_s32, _when);
    }

    var __return_value__ = __openmpt_channel_pan(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _song
 * @param {Real} _channel
 * @returns {Struct.OpenMPTStrip}
 */
function openmpt_get_channel(_song, _channel)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __openmpt_get_channel(_song, _channel, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OpenMPTStrip_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function openmpt_channel_level (no wrapper is required)


/**
 * @param {Real} _song
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function openmpt_get_levels(_song, _buffer, _offset)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _song, type: Float64
    if (!is_numeric(_song)) show_error($"{_GMFUNCTION_} :: _song expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _song);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: optional<Float64>
    if (is_undefined(_offset))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _offset);
    }

    __GMOpenMPT_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __openmpt_get_levels(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _song
 * @param {Real} _instrument
 * @param {Real} _volume
 * @param {Real} _seconds
 * @param {Enum.OpenMPTWhen} _when
 * @returns {Real}
 */
function openmpt_instrument_volume(_song, _instrument, _volume, _seconds, _when)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _song, type: Float64
    if (!is_numeric(_song)) show_error($"{_GMFUNCTION_} :: _song expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _song);

    // param: _instrument, type: Int32
    if (!is_numeric(_instrument)) show_error($"{_GMFUNCTION_} :: _instrument expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _instrument);

    // param: _volume, type: Float64
    if (!is_numeric(_volume)) show_error($"{_GMFUNCTION_} :: _volume expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _volume);

    // param: _seconds, type: optional<Float64>
    if (is_undefined(_seconds))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_seconds)) show_error($"{_GMFUNCTION_} :: _seconds expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _seconds);
    }

    // param: _when, type: optional<enum OpenMPTWhen>
    if (is_undefined(_when))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);

        if (!is_numeric(_when)) show_error($"{_GMFUNCTION_} :: _when expected number", true);
        buffer_write(__args_buffer__, buffer_s32, _when);
    }

    var __return_value__ = __openmpt_instrument_volume(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _song
 * @param {Real} _instrument
 * @param {Bool} _muted
 * @param {Real} _seconds
 * @param {Enum.OpenMPTWhen} _when
 * @returns {Real}
 */
function openmpt_instrument_mute(_song, _instrument, _muted, _seconds, _when)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _song, type: Float64
    if (!is_numeric(_song)) show_error($"{_GMFUNCTION_} :: _song expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _song);

    // param: _instrument, type: Int32
    if (!is_numeric(_instrument)) show_error($"{_GMFUNCTION_} :: _instrument expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _instrument);

    // param: _muted, type: Bool
    if (!is_bool(_muted)) show_error($"{_GMFUNCTION_} :: _muted expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _muted);

    // param: _seconds, type: optional<Float64>
    if (is_undefined(_seconds))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_seconds)) show_error($"{_GMFUNCTION_} :: _seconds expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _seconds);
    }

    // param: _when, type: optional<enum OpenMPTWhen>
    if (is_undefined(_when))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);

        if (!is_numeric(_when)) show_error($"{_GMFUNCTION_} :: _when expected number", true);
        buffer_write(__args_buffer__, buffer_s32, _when);
    }

    var __return_value__ = __openmpt_instrument_mute(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _song
 * @param {Real} _instrument
 * @param {Real} _pan
 * @param {Real} _seconds
 * @param {Enum.OpenMPTWhen} _when
 * @returns {Real}
 */
function openmpt_instrument_pan(_song, _instrument, _pan, _seconds, _when)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _song, type: Float64
    if (!is_numeric(_song)) show_error($"{_GMFUNCTION_} :: _song expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _song);

    // param: _instrument, type: Int32
    if (!is_numeric(_instrument)) show_error($"{_GMFUNCTION_} :: _instrument expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _instrument);

    // param: _pan, type: Float64
    if (!is_numeric(_pan)) show_error($"{_GMFUNCTION_} :: _pan expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _pan);

    // param: _seconds, type: optional<Float64>
    if (is_undefined(_seconds))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_seconds)) show_error($"{_GMFUNCTION_} :: _seconds expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _seconds);
    }

    // param: _when, type: optional<enum OpenMPTWhen>
    if (is_undefined(_when))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);

        if (!is_numeric(_when)) show_error($"{_GMFUNCTION_} :: _when expected number", true);
        buffer_write(__args_buffer__, buffer_s32, _when);
    }

    var __return_value__ = __openmpt_instrument_pan(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _song
 * @param {Real} _instrument
 * @returns {Struct.OpenMPTStrip}
 */
function openmpt_get_instrument(_song, _instrument)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __openmpt_get_instrument(_song, _instrument, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __OpenMPTStrip_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _song
 * @param {Real} _instrument
 * @param {Real} _note
 * @param {Real} _volume
 * @param {Real} _pan
 * @returns {Real}
 */
function openmpt_note_play(_song, _instrument, _note, _volume, _pan)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _song, type: Float64
    if (!is_numeric(_song)) show_error($"{_GMFUNCTION_} :: _song expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _song);

    // param: _instrument, type: Int32
    if (!is_numeric(_instrument)) show_error($"{_GMFUNCTION_} :: _instrument expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _instrument);

    // param: _note, type: Int32
    if (!is_numeric(_note)) show_error($"{_GMFUNCTION_} :: _note expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _note);

    // param: _volume, type: optional<Float64>
    if (is_undefined(_volume))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_volume)) show_error($"{_GMFUNCTION_} :: _volume expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _volume);
    }

    // param: _pan, type: optional<Float64>
    if (is_undefined(_pan))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_numeric(_pan)) show_error($"{_GMFUNCTION_} :: _pan expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _pan);
    }

    var __return_value__ = __openmpt_note_play(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function openmpt_note_set (no wrapper is required)


// Skipping function openmpt_note_off (no wrapper is required)


// Skipping function openmpt_note_fade (no wrapper is required)


// Skipping function openmpt_note_stop (no wrapper is required)


// Skipping function openmpt_note_playing (no wrapper is required)


/**
 * @param {Real} _song
 * @param {Real} _instrument
 * @param {Real} _note
 * @param {Real} _volume
 * @param {Real} _hold
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function openmpt_note_render(_song, _instrument, _note, _volume, _hold, _buffer, _offset)
{
    var __available__ = __GMOpenMPT_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _song, type: Float64
    if (!is_numeric(_song)) show_error($"{_GMFUNCTION_} :: _song expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _song);

    // param: _instrument, type: Int32
    if (!is_numeric(_instrument)) show_error($"{_GMFUNCTION_} :: _instrument expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _instrument);

    // param: _note, type: Int32
    if (!is_numeric(_note)) show_error($"{_GMFUNCTION_} :: _note expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _note);

    // param: _volume, type: Float64
    if (!is_numeric(_volume)) show_error($"{_GMFUNCTION_} :: _volume expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _volume);

    // param: _hold, type: Float64
    if (!is_numeric(_hold)) show_error($"{_GMFUNCTION_} :: _hold expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _hold);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    __GMOpenMPT_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = __openmpt_note_render(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/// @ignore
function __GMOpenMPT_get_decoders()
{
    static __decoders__ = [
        __OpenMPTInfo_decode,
        __OpenMPTState_decode,
        __OpenMPTEvent_decode,
        __OpenMPTCell_decode,
        __OpenMPTStrip_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMOpenMPT_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMOpenMPT_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMOpenMPT_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMOpenMPT_is_available()
{
    static __available__ = extension_exists("GMOpenMPT");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export OpenMPTError, OpenMPTOption, OpenMPTInterpolation, OpenMPTAmiga, OpenMPTWhen, OpenMPTEventType, OpenMPTEventMask, OpenMPTName, OpenMPTNote, OpenMPTFormat, OpenMPTInfo, OpenMPTState, OpenMPTEvent, OpenMPTCell, OpenMPTStrip, openmpt_probe, openmpt_load_buffer, openmpt_get_info, openmpt_get_cell, openmpt_set_option, openmpt_render, openmpt_on_event, openmpt_get_state, openmpt_jump, openmpt_channel_volume, openmpt_channel_mute, openmpt_channel_pan, openmpt_get_channel, openmpt_get_levels, openmpt_instrument_volume, openmpt_instrument_mute, openmpt_instrument_pan, openmpt_get_instrument, openmpt_note_play, openmpt_note_render
