package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMOpenMPTBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMOpenMPTInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMOpenMPT_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMOpenMPT_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMOpenMPT_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMOpenMPT_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__openmpt_get_version()
    {
        return __EXT_JNI__openmpt_get_version();
    }
    public String __EXT_NATIVE__openmpt_library_version()
    {
        return __EXT_JNI__openmpt_library_version();
    }
    public double __EXT_NATIVE__openmpt_is_ready()
    {
        return __EXT_JNI__openmpt_is_ready();
    }
    public double __EXT_NATIVE__openmpt_preferred_rate()
    {
        return __EXT_JNI__openmpt_preferred_rate();
    }
    public String __EXT_NATIVE__openmpt_last_error()
    {
        return __EXT_JNI__openmpt_last_error();
    }
    public String __EXT_NATIVE__openmpt_extensions()
    {
        return __EXT_JNI__openmpt_extensions();
    }
    public double __EXT_NATIVE__openmpt_shutdown()
    {
        return __EXT_JNI__openmpt_shutdown();
    }
    public double __EXT_NATIVE__openmpt_probe(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__openmpt_probe(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__openmpt_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__openmpt_load_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__openmpt_free(double song)
    {
        return __EXT_JNI__openmpt_free(song);
    }
    public double __EXT_NATIVE__openmpt_exists(double song)
    {
        return __EXT_JNI__openmpt_exists(song);
    }
    public double __EXT_NATIVE__openmpt_count()
    {
        return __EXT_JNI__openmpt_count();
    }
    public double __EXT_NATIVE__openmpt_get_info(double song, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__openmpt_get_info(song, __ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__openmpt_get_message(double song)
    {
        return __EXT_JNI__openmpt_get_message(song);
    }
    public String __EXT_NATIVE__openmpt_get_warnings(double song)
    {
        return __EXT_JNI__openmpt_get_warnings(song);
    }
    public String __EXT_NATIVE__openmpt_get_name(double song, double kind, double index)
    {
        return __EXT_JNI__openmpt_get_name(song, kind, index);
    }
    public double __EXT_NATIVE__openmpt_find_name(double song, double kind, String name)
    {
        return __EXT_JNI__openmpt_find_name(song, kind, name);
    }
    public double __EXT_NATIVE__openmpt_select_subsong(double song, double subsong)
    {
        return __EXT_JNI__openmpt_select_subsong(song, subsong);
    }
    public double __EXT_NATIVE__openmpt_order_pattern(double song, double order)
    {
        return __EXT_JNI__openmpt_order_pattern(song, order);
    }
    public double __EXT_NATIVE__openmpt_pattern_rows(double song, double pattern)
    {
        return __EXT_JNI__openmpt_pattern_rows(song, pattern);
    }
    public double __EXT_NATIVE__openmpt_get_cell(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__openmpt_get_cell(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__openmpt_pattern_text(double song, double pattern)
    {
        return __EXT_JNI__openmpt_pattern_text(song, pattern);
    }
    public double __EXT_NATIVE__openmpt_time_at(double song, double order, double row)
    {
        return __EXT_JNI__openmpt_time_at(song, order, row);
    }
    public double __EXT_NATIVE__openmpt_set_option(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__openmpt_set_option(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__openmpt_get_option(double song, double option)
    {
        return __EXT_JNI__openmpt_get_option(song, option);
    }
    public double __EXT_NATIVE__openmpt_render(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__openmpt_render(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__openmpt_sync(double song, double frames)
    {
        return __EXT_JNI__openmpt_sync(song, frames);
    }
    public double __EXT_NATIVE__openmpt_drop_pending(double song)
    {
        return __EXT_JNI__openmpt_drop_pending(song);
    }
    public double __EXT_NATIVE__openmpt_on_event(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__openmpt_on_event(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__openmpt_get_state(double song, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__openmpt_get_state(song, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__openmpt_seek(double song, double seconds)
    {
        return __EXT_JNI__openmpt_seek(song, seconds);
    }
    public double __EXT_NATIVE__openmpt_seek_order(double song, double order, double row)
    {
        return __EXT_JNI__openmpt_seek_order(song, order, row);
    }
    public double __EXT_NATIVE__openmpt_jump(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__openmpt_jump(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__openmpt_channel_volume(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__openmpt_channel_volume(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__openmpt_channel_mute(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__openmpt_channel_mute(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__openmpt_channel_pan(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__openmpt_channel_pan(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__openmpt_get_channel(double song, double channel, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__openmpt_get_channel(song, channel, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__openmpt_channel_level(double song, double channel)
    {
        return __EXT_JNI__openmpt_channel_level(song, channel);
    }
    public double __EXT_NATIVE__openmpt_get_levels(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__openmpt_get_levels(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__openmpt_instrument_volume(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__openmpt_instrument_volume(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__openmpt_instrument_mute(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__openmpt_instrument_mute(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__openmpt_instrument_pan(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__openmpt_instrument_pan(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__openmpt_get_instrument(double song, double instrument, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__openmpt_get_instrument(song, instrument, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__openmpt_note_play(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__openmpt_note_play(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__openmpt_note_set(double song, double id, double volume, double pan, double semitones)
    {
        return __EXT_JNI__openmpt_note_set(song, id, volume, pan, semitones);
    }
    public double __EXT_NATIVE__openmpt_note_off(double song, double id)
    {
        return __EXT_JNI__openmpt_note_off(song, id);
    }
    public double __EXT_NATIVE__openmpt_note_fade(double song, double id)
    {
        return __EXT_JNI__openmpt_note_fade(song, id);
    }
    public double __EXT_NATIVE__openmpt_note_stop(double song, double id)
    {
        return __EXT_JNI__openmpt_note_stop(song, id);
    }
    public double __EXT_NATIVE__openmpt_note_playing(double song, double id)
    {
        return __EXT_JNI__openmpt_note_playing(song, id);
    }
    public double __EXT_NATIVE__openmpt_note_render(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__openmpt_note_render(__arg_buffer, __arg_buffer_length);
    }
}