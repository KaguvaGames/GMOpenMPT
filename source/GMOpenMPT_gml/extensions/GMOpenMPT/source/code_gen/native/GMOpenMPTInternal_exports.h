// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMOpenMPT_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMOpenMPT_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__openmpt_get_version();
GMEXPORT char* __EXT_NATIVE__openmpt_library_version();
GMEXPORT double __EXT_NATIVE__openmpt_is_ready();
GMEXPORT double __EXT_NATIVE__openmpt_preferred_rate();
GMEXPORT char* __EXT_NATIVE__openmpt_last_error();
GMEXPORT char* __EXT_NATIVE__openmpt_extensions();
GMEXPORT double __EXT_NATIVE__openmpt_shutdown();
GMEXPORT double __EXT_NATIVE__openmpt_probe(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__openmpt_load_buffer(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__openmpt_free(double song);
GMEXPORT double __EXT_NATIVE__openmpt_exists(double song);
GMEXPORT double __EXT_NATIVE__openmpt_count();
GMEXPORT double __EXT_NATIVE__openmpt_get_info(double song, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT char* __EXT_NATIVE__openmpt_get_message(double song);
GMEXPORT char* __EXT_NATIVE__openmpt_get_warnings(double song);
GMEXPORT char* __EXT_NATIVE__openmpt_get_name(double song, double kind, double index);
GMEXPORT double __EXT_NATIVE__openmpt_find_name(double song, double kind, char* name);
GMEXPORT double __EXT_NATIVE__openmpt_select_subsong(double song, double subsong);
GMEXPORT double __EXT_NATIVE__openmpt_order_pattern(double song, double order);
GMEXPORT double __EXT_NATIVE__openmpt_pattern_rows(double song, double pattern);
GMEXPORT double __EXT_NATIVE__openmpt_get_cell(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT char* __EXT_NATIVE__openmpt_pattern_text(double song, double pattern);
GMEXPORT double __EXT_NATIVE__openmpt_time_at(double song, double order, double row);
GMEXPORT double __EXT_NATIVE__openmpt_set_option(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__openmpt_get_option(double song, double option);
GMEXPORT double __EXT_NATIVE__openmpt_render(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__openmpt_sync(double song, double frames);
GMEXPORT double __EXT_NATIVE__openmpt_drop_pending(double song);
GMEXPORT double __EXT_NATIVE__openmpt_on_event(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__openmpt_get_state(double song, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__openmpt_seek(double song, double seconds);
GMEXPORT double __EXT_NATIVE__openmpt_seek_order(double song, double order, double row);
GMEXPORT double __EXT_NATIVE__openmpt_jump(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__openmpt_channel_volume(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__openmpt_channel_mute(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__openmpt_channel_pan(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__openmpt_get_channel(double song, double channel, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__openmpt_channel_level(double song, double channel);
GMEXPORT double __EXT_NATIVE__openmpt_get_levels(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__openmpt_instrument_volume(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__openmpt_instrument_mute(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__openmpt_instrument_pan(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__openmpt_get_instrument(double song, double instrument, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__openmpt_note_play(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__openmpt_note_set(double song, double id, double volume, double pan, double semitones);
GMEXPORT double __EXT_NATIVE__openmpt_note_off(double song, double id);
GMEXPORT double __EXT_NATIVE__openmpt_note_fade(double song, double id);
GMEXPORT double __EXT_NATIVE__openmpt_note_stop(double song, double id);
GMEXPORT double __EXT_NATIVE__openmpt_note_playing(double song, double id);
GMEXPORT double __EXT_NATIVE__openmpt_note_render(char* __arg_buffer, double __arg_buffer_length);

