package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMOpenMPTBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMOpenMPT");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMOpenMPT_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMOpenMPT_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__openmpt_get_version();
    public static native String __EXT_JNI__openmpt_library_version();
    public static native double __EXT_JNI__openmpt_is_ready();
    public static native double __EXT_JNI__openmpt_preferred_rate();
    public static native String __EXT_JNI__openmpt_last_error();
    public static native String __EXT_JNI__openmpt_extensions();
    public static native double __EXT_JNI__openmpt_shutdown();
    public static native double __EXT_JNI__openmpt_probe(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__openmpt_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__openmpt_free(double song);
    public static native double __EXT_JNI__openmpt_exists(double song);
    public static native double __EXT_JNI__openmpt_count();
    public static native double __EXT_JNI__openmpt_get_info(double song, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI__openmpt_get_message(double song);
    public static native String __EXT_JNI__openmpt_get_warnings(double song);
    public static native String __EXT_JNI__openmpt_get_name(double song, double kind, double index);
    public static native double __EXT_JNI__openmpt_find_name(double song, double kind, String name);
    public static native double __EXT_JNI__openmpt_select_subsong(double song, double subsong);
    public static native double __EXT_JNI__openmpt_order_pattern(double song, double order);
    public static native double __EXT_JNI__openmpt_pattern_rows(double song, double pattern);
    public static native double __EXT_JNI__openmpt_get_cell(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI__openmpt_pattern_text(double song, double pattern);
    public static native double __EXT_JNI__openmpt_time_at(double song, double order, double row);
    public static native double __EXT_JNI__openmpt_set_option(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__openmpt_get_option(double song, double option);
    public static native double __EXT_JNI__openmpt_render(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__openmpt_sync(double song, double frames);
    public static native double __EXT_JNI__openmpt_drop_pending(double song);
    public static native double __EXT_JNI__openmpt_on_event(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__openmpt_get_state(double song, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__openmpt_seek(double song, double seconds);
    public static native double __EXT_JNI__openmpt_seek_order(double song, double order, double row);
    public static native double __EXT_JNI__openmpt_jump(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__openmpt_channel_volume(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__openmpt_channel_mute(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__openmpt_channel_pan(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__openmpt_get_channel(double song, double channel, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__openmpt_channel_level(double song, double channel);
    public static native double __EXT_JNI__openmpt_get_levels(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__openmpt_instrument_volume(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__openmpt_instrument_mute(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__openmpt_instrument_pan(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__openmpt_get_instrument(double song, double instrument, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__openmpt_note_play(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__openmpt_note_set(double song, double id, double volume, double pan, double semitones);
    public static native double __EXT_JNI__openmpt_note_off(double song, double id);
    public static native double __EXT_JNI__openmpt_note_fade(double song, double id);
    public static native double __EXT_JNI__openmpt_note_stop(double song, double id);
    public static native double __EXT_JNI__openmpt_note_playing(double song, double id);
    public static native double __EXT_JNI__openmpt_note_render(ByteBuffer __arg_buffer, double __arg_buffer_length);
}