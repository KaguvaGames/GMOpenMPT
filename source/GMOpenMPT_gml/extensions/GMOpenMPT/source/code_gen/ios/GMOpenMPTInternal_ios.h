// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMOpenMPTInternal : NSObject
- (char*)__EXT_NATIVE__openmpt_get_version;
- (char*)__EXT_NATIVE__openmpt_library_version;
- (double)__EXT_NATIVE__openmpt_is_ready;
- (double)__EXT_NATIVE__openmpt_preferred_rate;
- (char*)__EXT_NATIVE__openmpt_last_error;
- (char*)__EXT_NATIVE__openmpt_extensions;
- (double)__EXT_NATIVE__openmpt_shutdown;
- (double)__EXT_NATIVE__openmpt_probe:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__openmpt_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__openmpt_free:(double)song;
- (double)__EXT_NATIVE__openmpt_exists:(double)song;
- (double)__EXT_NATIVE__openmpt_count;
- (double)__EXT_NATIVE__openmpt_get_info:(double)song arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (char*)__EXT_NATIVE__openmpt_get_message:(double)song;
- (char*)__EXT_NATIVE__openmpt_get_warnings:(double)song;
- (char*)__EXT_NATIVE__openmpt_get_name:(double)song arg1:(double)kind arg2:(double)index;
- (double)__EXT_NATIVE__openmpt_find_name:(double)song arg1:(double)kind arg2:(char*)name;
- (double)__EXT_NATIVE__openmpt_select_subsong:(double)song arg1:(double)subsong;
- (double)__EXT_NATIVE__openmpt_order_pattern:(double)song arg1:(double)order;
- (double)__EXT_NATIVE__openmpt_pattern_rows:(double)song arg1:(double)pattern;
- (double)__EXT_NATIVE__openmpt_get_cell:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (char*)__EXT_NATIVE__openmpt_pattern_text:(double)song arg1:(double)pattern;
- (double)__EXT_NATIVE__openmpt_time_at:(double)song arg1:(double)order arg2:(double)row;
- (double)__EXT_NATIVE__openmpt_set_option:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__openmpt_get_option:(double)song arg1:(double)option;
- (double)__EXT_NATIVE__openmpt_render:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__openmpt_sync:(double)song arg1:(double)frames;
- (double)__EXT_NATIVE__openmpt_drop_pending:(double)song;
- (double)__EXT_NATIVE__openmpt_on_event:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__openmpt_get_state:(double)song arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__openmpt_seek:(double)song arg1:(double)seconds;
- (double)__EXT_NATIVE__openmpt_seek_order:(double)song arg1:(double)order arg2:(double)row;
- (double)__EXT_NATIVE__openmpt_jump:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__openmpt_channel_volume:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__openmpt_channel_mute:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__openmpt_channel_pan:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__openmpt_get_channel:(double)song arg1:(double)channel arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__openmpt_channel_level:(double)song arg1:(double)channel;
- (double)__EXT_NATIVE__openmpt_get_levels:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__openmpt_instrument_volume:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__openmpt_instrument_mute:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__openmpt_instrument_pan:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__openmpt_get_instrument:(double)song arg1:(double)instrument arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__openmpt_note_play:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__openmpt_note_set:(double)song arg1:(double)id arg2:(double)volume arg3:(double)pan arg4:(double)semitones;
- (double)__EXT_NATIVE__openmpt_note_off:(double)song arg1:(double)id;
- (double)__EXT_NATIVE__openmpt_note_fade:(double)song arg1:(double)id;
- (double)__EXT_NATIVE__openmpt_note_stop:(double)song arg1:(double)id;
- (double)__EXT_NATIVE__openmpt_note_playing:(double)song arg1:(double)id;
- (double)__EXT_NATIVE__openmpt_note_render:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__GMOpenMPT_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMOpenMPT_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

