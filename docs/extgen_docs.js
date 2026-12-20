/**
 * @function_partial openmpt_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial openmpt_library_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial openmpt_is_ready
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial openmpt_preferred_rate
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial openmpt_extensions
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial openmpt_shutdown
 * @function_end
 */

/**
 * @function_partial openmpt_probe
 * @param {Buffer} buffer
 * @param {Real} [offset]
 * @param {Real} [size]
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial openmpt_load_buffer
 * @param {Buffer} buffer
 * @param {Real} [offset]
 * @param {Real} [size]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_free
 * @param {Real} song
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial openmpt_exists
 * @param {Real} song
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial openmpt_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_get_info
 * @param {Real} song
 * @returns {Struct.OpenMPTInfo}
 * @function_end
 */

/**
 * @function_partial openmpt_get_message
 * @param {Real} song
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial openmpt_get_warnings
 * @param {Real} song
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial openmpt_get_name
 * @param {Real} song
 * @param {Real} kind
 * @param {Real} index
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial openmpt_find_name
 * @param {Real} song
 * @param {Real} kind
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_select_subsong
 * @param {Real} song
 * @param {Real} subsong
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_order_pattern
 * @param {Real} song
 * @param {Real} order
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_pattern_rows
 * @param {Real} song
 * @param {Real} pattern
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_get_cell
 * @param {Real} song
 * @param {Real} pattern
 * @param {Real} row
 * @param {Real} channel
 * @returns {Struct.OpenMPTCell}
 * @function_end
 */

/**
 * @function_partial openmpt_pattern_text
 * @param {Real} song
 * @param {Real} pattern
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial openmpt_time_at
 * @param {Real} song
 * @param {Real} order
 * @param {Real} row
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_set_option
 * @param {Real} song
 * @param {Real} option
 * @param {Real} value
 * @param {Real} [seconds]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_get_option
 * @param {Real} song
 * @param {Real} option
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_render
 * @param {Real} song
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} frames
 * @param {Real} [format]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_sync
 * @param {Real} song
 * @param {Real} frames
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_drop_pending
 * @param {Real} song
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_on_event
 * @param {Real} song
 * @param {Function} [callback]
 * @param {Real} [mask]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_get_state
 * @param {Real} song
 * @returns {Struct.OpenMPTState}
 * @function_end
 */

/**
 * @function_partial openmpt_seek
 * @param {Real} song
 * @param {Real} seconds
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_seek_order
 * @param {Real} song
 * @param {Real} order
 * @param {Real} row
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_jump
 * @param {Real} song
 * @param {Real} order
 * @param {Real} [row]
 * @param {Enum.OpenMPTWhen} [when]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_channel_volume
 * @param {Real} song
 * @param {Real} channel
 * @param {Real} volume
 * @param {Real} [seconds]
 * @param {Enum.OpenMPTWhen} [when]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_channel_mute
 * @param {Real} song
 * @param {Real} channel
 * @param {Bool} muted
 * @param {Real} [seconds]
 * @param {Enum.OpenMPTWhen} [when]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_channel_pan
 * @param {Real} song
 * @param {Real} channel
 * @param {Real} pan
 * @param {Real} [seconds]
 * @param {Enum.OpenMPTWhen} [when]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_get_channel
 * @param {Real} song
 * @param {Real} channel
 * @returns {Struct.OpenMPTStrip}
 * @function_end
 */

/**
 * @function_partial openmpt_channel_level
 * @param {Real} song
 * @param {Real} channel
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_get_levels
 * @param {Real} song
 * @param {Buffer} buffer
 * @param {Real} [offset]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_instrument_volume
 * @param {Real} song
 * @param {Real} instrument
 * @param {Real} volume
 * @param {Real} [seconds]
 * @param {Enum.OpenMPTWhen} [when]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_instrument_mute
 * @param {Real} song
 * @param {Real} instrument
 * @param {Bool} muted
 * @param {Real} [seconds]
 * @param {Enum.OpenMPTWhen} [when]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_instrument_pan
 * @param {Real} song
 * @param {Real} instrument
 * @param {Real} pan
 * @param {Real} [seconds]
 * @param {Enum.OpenMPTWhen} [when]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_get_instrument
 * @param {Real} song
 * @param {Real} instrument
 * @returns {Struct.OpenMPTStrip}
 * @function_end
 */

/**
 * @function_partial openmpt_note_play
 * @param {Real} song
 * @param {Real} instrument
 * @param {Real} note
 * @param {Real} [volume]
 * @param {Real} [pan]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial openmpt_note_set
 * @param {Real} song
 * @param {Real} id
 * @param {Real} volume
 * @param {Real} pan
 * @param {Real} semitones
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial openmpt_note_off
 * @param {Real} song
 * @param {Real} id
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial openmpt_note_fade
 * @param {Real} song
 * @param {Real} id
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial openmpt_note_stop
 * @param {Real} song
 * @param {Real} id
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial openmpt_note_playing
 * @param {Real} song
 * @param {Real} id
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial openmpt_note_render
 * @param {Real} song
 * @param {Real} instrument
 * @param {Real} note
 * @param {Real} volume
 * @param {Real} hold
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial OpenMPTInfo
 * @member {String} title
 * @member {String} artist
 * @member {String} type
 * @member {String} type_long
 * @member {String} container
 * @member {String} tracker
 * @member {String} date
 * @member {Real} duration
 * @member {Real} bpm
 * @member {Real} channels
 * @member {Real} instruments
 * @member {Real} samples
 * @member {Real} patterns
 * @member {Real} orders
 * @member {Real} subsongs
 * @member {Real} subsong
 * @struct_end
 */

/**
 * @struct_partial OpenMPTState
 * @member {Real} order
 * @member {Real} pattern
 * @member {Real} row
 * @member {Real} rows
 * @member {Real} seconds
 * @member {Real} tempo
 * @member {Real} speed
 * @member {Real} bpm
 * @member {Real} rows_per_beat
 * @member {Real} rows_per_measure
 * @member {Real} loops
 * @member {Real} playing
 * @member {Bool} ended
 * @member {Bool} finished
 * @member {Real} rendered
 * @member {Real} heard
 * @member {Real} loop_frame
 * @struct_end
 */

/**
 * @struct_partial OpenMPTEvent
 * @member {Enum.OpenMPTEventType} type
 * @member {Real} song
 * @member {Real} order
 * @member {Real} pattern
 * @member {Real} row
 * @member {Real} seconds
 * @member {Real} late
 * @member {Real} loops
 * @member {Real} channel
 * @member {Real} note
 * @member {Real} instrument
 * @struct_end
 */

/**
 * @struct_partial OpenMPTCell
 * @member {Real} note
 * @member {Real} instrument
 * @member {Real} volume_command
 * @member {Real} volume
 * @member {Real} effect
 * @member {Real} parameter
 * @struct_end
 */

/**
 * @struct_partial OpenMPTStrip
 * @member {String} name
 * @member {Real} volume
 * @member {Real} pan
 * @member {Bool} muted
 * @struct_end
 */

/**
 * @enum_partial OpenMPTError
 * @member Ok
 * @member NoSong
 * @member InvalidArgument
 * @member Failed
 * @enum_end
 */

/**
 * @enum_partial OpenMPTOption
 * @member Volume
 * @member StereoWidth
 * @member Tempo
 * @member Pitch
 * @member Loops
 * @member Interpolation
 * @member Ramping
 * @member Amiga
 * @member SampleRate
 * @member SeekSamples
 * @enum_end
 */

/**
 * @enum_partial OpenMPTInterpolation
 * @member Default
 * @member None
 * @member Linear
 * @member Cubic
 * @member Sinc
 * @enum_end
 */

/**
 * @enum_partial OpenMPTAmiga
 * @member Off
 * @member Auto
 * @member A500
 * @member A1200
 * @member Unfiltered
 * @enum_end
 */

/**
 * @enum_partial OpenMPTWhen
 * @member Now
 * @member Row
 * @member Beat
 * @member Measure
 * @member Pattern
 * @enum_end
 */

/**
 * @enum_partial OpenMPTEventType
 * @member Row
 * @member Beat
 * @member Measure
 * @member Pattern
 * @member Note
 * @member Loop
 * @member End
 * @enum_end
 */

/**
 * @enum_partial OpenMPTEventMask
 * @member Row
 * @member Beat
 * @member Measure
 * @member Pattern
 * @member Note
 * @member Loop
 * @member End
 * @member All
 * @enum_end
 */

/**
 * @enum_partial OpenMPTName
 * @member Channel
 * @member Instrument
 * @member Sample
 * @member Pattern
 * @member Order
 * @member Subsong
 * @enum_end
 */

/**
 * @enum_partial OpenMPTNote
 * @member None
 * @member Off
 * @member Cut
 * @member Fade
 * @member Other
 * @enum_end
 */

/**
 * @enum_partial OpenMPTFormat
 * @member Int16
 * @member Float32
 * @enum_end
 */

