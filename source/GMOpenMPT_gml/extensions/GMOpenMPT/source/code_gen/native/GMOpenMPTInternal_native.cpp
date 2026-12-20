// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMOpenMPTInternal_native.h"
#include "GMOpenMPTInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMOpenMPT_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMOpenMPT_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__openmpt_get_version()
{
    static std::string __result;
    __result = openmpt_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__openmpt_library_version()
{
    static std::string __result;
    __result = openmpt_library_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__openmpt_is_ready()
{
    auto&& __result = openmpt_is_ready();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_preferred_rate()
{
    auto&& __result = openmpt_preferred_rate();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__openmpt_last_error()
{
    static std::string __result;
    __result = openmpt_last_error();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__openmpt_extensions()
{
    static std::string __result;
    __result = openmpt_extensions();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__openmpt_shutdown()
{
    openmpt_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__openmpt_probe(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: optional<Float64>
    std::optional<double> offset = gm::wire::codec::readOptional<double>(__br);

    // field: size, type: optional<Float64>
    std::optional<double> size = gm::wire::codec::readOptional<double>(__br);

    auto&& __result = openmpt_probe(buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_load_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: optional<Float64>
    std::optional<double> offset = gm::wire::codec::readOptional<double>(__br);

    // field: size, type: optional<Float64>
    std::optional<double> size = gm::wire::codec::readOptional<double>(__br);

    auto&& __result = openmpt_load_buffer(buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_free(double song)
{
    auto&& __result = openmpt_free(static_cast<double>(song));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_exists(double song)
{
    auto&& __result = openmpt_exists(static_cast<double>(song));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_count()
{
    auto&& __result = openmpt_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_get_info(double song, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = openmpt_get_info(static_cast<double>(song));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OpenMPTInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT char* __EXT_NATIVE__openmpt_get_message(double song)
{
    static std::string __result;
    __result = openmpt_get_message(static_cast<double>(song));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__openmpt_get_warnings(double song)
{
    static std::string __result;
    __result = openmpt_get_warnings(static_cast<double>(song));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__openmpt_get_name(double song, double kind, double index)
{
    static std::string __result;
    __result = openmpt_get_name(static_cast<double>(song), static_cast<std::int32_t>(kind), static_cast<std::int32_t>(index));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__openmpt_find_name(double song, double kind, char* name)
{
    auto&& __result = openmpt_find_name(static_cast<double>(song), static_cast<std::int32_t>(kind), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_select_subsong(double song, double subsong)
{
    auto&& __result = openmpt_select_subsong(static_cast<double>(song), static_cast<std::int32_t>(subsong));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_order_pattern(double song, double order)
{
    auto&& __result = openmpt_order_pattern(static_cast<double>(song), static_cast<std::int32_t>(order));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_pattern_rows(double song, double pattern)
{
    auto&& __result = openmpt_pattern_rows(static_cast<double>(song), static_cast<std::int32_t>(pattern));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_get_cell(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: song, type: Float64
    double song = gm::wire::codec::readValue<double>(__br);

    // field: pattern, type: Int32
    std::int32_t pattern = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: row, type: Int32
    std::int32_t row = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: channel, type: Int32
    std::int32_t channel = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = openmpt_get_cell(song, pattern, row, channel);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OpenMPTCell
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT char* __EXT_NATIVE__openmpt_pattern_text(double song, double pattern)
{
    static std::string __result;
    __result = openmpt_pattern_text(static_cast<double>(song), static_cast<std::int32_t>(pattern));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__openmpt_time_at(double song, double order, double row)
{
    auto&& __result = openmpt_time_at(static_cast<double>(song), static_cast<std::int32_t>(order), static_cast<std::int32_t>(row));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_set_option(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: song, type: Float64
    double song = gm::wire::codec::readValue<double>(__br);

    // field: option, type: Int32
    std::int32_t option = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: value, type: Float64
    double value = gm::wire::codec::readValue<double>(__br);

    // field: seconds, type: optional<Float64>
    std::optional<double> seconds = gm::wire::codec::readOptional<double>(__br);

    auto&& __result = openmpt_set_option(song, option, value, seconds);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_get_option(double song, double option)
{
    auto&& __result = openmpt_get_option(static_cast<double>(song), static_cast<std::int32_t>(option));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_render(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: song, type: Float64
    double song = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: frames, type: Int32
    std::int32_t frames = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: format, type: optional<Int32>
    std::optional<std::int32_t> format = gm::wire::codec::readOptional<std::int32_t>(__br);

    auto&& __result = openmpt_render(song, buffer, offset, frames, format);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_sync(double song, double frames)
{
    auto&& __result = openmpt_sync(static_cast<double>(song), static_cast<double>(frames));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_drop_pending(double song)
{
    auto&& __result = openmpt_drop_pending(static_cast<double>(song));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_on_event(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: song, type: Float64
    double song = gm::wire::codec::readValue<double>(__br);

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    // field: mask, type: optional<Int32>
    std::optional<std::int32_t> mask = gm::wire::codec::readOptional<std::int32_t>(__br);

    auto&& __result = openmpt_on_event(song, callback, mask);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_get_state(double song, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = openmpt_get_state(static_cast<double>(song));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OpenMPTState
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__openmpt_seek(double song, double seconds)
{
    auto&& __result = openmpt_seek(static_cast<double>(song), static_cast<double>(seconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_seek_order(double song, double order, double row)
{
    auto&& __result = openmpt_seek_order(static_cast<double>(song), static_cast<std::int32_t>(order), static_cast<std::int32_t>(row));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_jump(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: song, type: Float64
    double song = gm::wire::codec::readValue<double>(__br);

    // field: order, type: Int32
    std::int32_t order = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: row, type: optional<Int32>
    std::optional<std::int32_t> row = gm::wire::codec::readOptional<std::int32_t>(__br);

    // field: when, type: optional<enum OpenMPTWhen>
    std::optional<gm_enums::OpenMPTWhen> when = gm::wire::codec::readOptional<gm_enums::OpenMPTWhen>(__br);

    auto&& __result = openmpt_jump(song, order, row, when);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_channel_volume(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: song, type: Float64
    double song = gm::wire::codec::readValue<double>(__br);

    // field: channel, type: Int32
    std::int32_t channel = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: volume, type: Float64
    double volume = gm::wire::codec::readValue<double>(__br);

    // field: seconds, type: optional<Float64>
    std::optional<double> seconds = gm::wire::codec::readOptional<double>(__br);

    // field: when, type: optional<enum OpenMPTWhen>
    std::optional<gm_enums::OpenMPTWhen> when = gm::wire::codec::readOptional<gm_enums::OpenMPTWhen>(__br);

    auto&& __result = openmpt_channel_volume(song, channel, volume, seconds, when);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_channel_mute(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: song, type: Float64
    double song = gm::wire::codec::readValue<double>(__br);

    // field: channel, type: Int32
    std::int32_t channel = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: muted, type: Bool
    bool muted = gm::wire::codec::readValue<bool>(__br);

    // field: seconds, type: optional<Float64>
    std::optional<double> seconds = gm::wire::codec::readOptional<double>(__br);

    // field: when, type: optional<enum OpenMPTWhen>
    std::optional<gm_enums::OpenMPTWhen> when = gm::wire::codec::readOptional<gm_enums::OpenMPTWhen>(__br);

    auto&& __result = openmpt_channel_mute(song, channel, muted, seconds, when);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_channel_pan(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: song, type: Float64
    double song = gm::wire::codec::readValue<double>(__br);

    // field: channel, type: Int32
    std::int32_t channel = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: pan, type: Float64
    double pan = gm::wire::codec::readValue<double>(__br);

    // field: seconds, type: optional<Float64>
    std::optional<double> seconds = gm::wire::codec::readOptional<double>(__br);

    // field: when, type: optional<enum OpenMPTWhen>
    std::optional<gm_enums::OpenMPTWhen> when = gm::wire::codec::readOptional<gm_enums::OpenMPTWhen>(__br);

    auto&& __result = openmpt_channel_pan(song, channel, pan, seconds, when);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_get_channel(double song, double channel, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = openmpt_get_channel(static_cast<double>(song), static_cast<std::int32_t>(channel));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OpenMPTStrip
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__openmpt_channel_level(double song, double channel)
{
    auto&& __result = openmpt_channel_level(static_cast<double>(song), static_cast<std::int32_t>(channel));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_get_levels(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: song, type: Float64
    double song = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: optional<Float64>
    std::optional<double> offset = gm::wire::codec::readOptional<double>(__br);

    auto&& __result = openmpt_get_levels(song, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_instrument_volume(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: song, type: Float64
    double song = gm::wire::codec::readValue<double>(__br);

    // field: instrument, type: Int32
    std::int32_t instrument = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: volume, type: Float64
    double volume = gm::wire::codec::readValue<double>(__br);

    // field: seconds, type: optional<Float64>
    std::optional<double> seconds = gm::wire::codec::readOptional<double>(__br);

    // field: when, type: optional<enum OpenMPTWhen>
    std::optional<gm_enums::OpenMPTWhen> when = gm::wire::codec::readOptional<gm_enums::OpenMPTWhen>(__br);

    auto&& __result = openmpt_instrument_volume(song, instrument, volume, seconds, when);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_instrument_mute(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: song, type: Float64
    double song = gm::wire::codec::readValue<double>(__br);

    // field: instrument, type: Int32
    std::int32_t instrument = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: muted, type: Bool
    bool muted = gm::wire::codec::readValue<bool>(__br);

    // field: seconds, type: optional<Float64>
    std::optional<double> seconds = gm::wire::codec::readOptional<double>(__br);

    // field: when, type: optional<enum OpenMPTWhen>
    std::optional<gm_enums::OpenMPTWhen> when = gm::wire::codec::readOptional<gm_enums::OpenMPTWhen>(__br);

    auto&& __result = openmpt_instrument_mute(song, instrument, muted, seconds, when);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_instrument_pan(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: song, type: Float64
    double song = gm::wire::codec::readValue<double>(__br);

    // field: instrument, type: Int32
    std::int32_t instrument = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: pan, type: Float64
    double pan = gm::wire::codec::readValue<double>(__br);

    // field: seconds, type: optional<Float64>
    std::optional<double> seconds = gm::wire::codec::readOptional<double>(__br);

    // field: when, type: optional<enum OpenMPTWhen>
    std::optional<gm_enums::OpenMPTWhen> when = gm::wire::codec::readOptional<gm_enums::OpenMPTWhen>(__br);

    auto&& __result = openmpt_instrument_pan(song, instrument, pan, seconds, when);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_get_instrument(double song, double instrument, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = openmpt_get_instrument(static_cast<double>(song), static_cast<std::int32_t>(instrument));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct OpenMPTStrip
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__openmpt_note_play(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: song, type: Float64
    double song = gm::wire::codec::readValue<double>(__br);

    // field: instrument, type: Int32
    std::int32_t instrument = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: note, type: Int32
    std::int32_t note = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: volume, type: optional<Float64>
    std::optional<double> volume = gm::wire::codec::readOptional<double>(__br);

    // field: pan, type: optional<Float64>
    std::optional<double> pan = gm::wire::codec::readOptional<double>(__br);

    auto&& __result = openmpt_note_play(song, instrument, note, volume, pan);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_note_set(double song, double id, double volume, double pan, double semitones)
{
    auto&& __result = openmpt_note_set(static_cast<double>(song), static_cast<double>(id), static_cast<double>(volume), static_cast<double>(pan), static_cast<double>(semitones));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_note_off(double song, double id)
{
    auto&& __result = openmpt_note_off(static_cast<double>(song), static_cast<double>(id));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_note_fade(double song, double id)
{
    auto&& __result = openmpt_note_fade(static_cast<double>(song), static_cast<double>(id));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_note_stop(double song, double id)
{
    auto&& __result = openmpt_note_stop(static_cast<double>(song), static_cast<double>(id));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_note_playing(double song, double id)
{
    auto&& __result = openmpt_note_playing(static_cast<double>(song), static_cast<double>(id));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__openmpt_note_render(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: song, type: Float64
    double song = gm::wire::codec::readValue<double>(__br);

    // field: instrument, type: Int32
    std::int32_t instrument = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: note, type: Int32
    std::int32_t note = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: volume, type: Float64
    double volume = gm::wire::codec::readValue<double>(__br);

    // field: hold, type: Float64
    double hold = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = openmpt_note_render(song, instrument, note, volume, hold, buffer, offset);
    return static_cast<double>(__result);
}

