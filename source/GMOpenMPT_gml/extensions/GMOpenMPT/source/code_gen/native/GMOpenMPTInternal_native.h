// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class OpenMPTError : std::int32_t
    {
        Ok = 0,
        NoSong = -1,
        InvalidArgument = -2,
        Failed = -3
    };

    enum class OpenMPTOption : std::int32_t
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
    };

    enum class OpenMPTInterpolation : std::int32_t
    {
        Default = 0,
        None = 1,
        Linear = 2,
        Cubic = 4,
        Sinc = 8
    };

    enum class OpenMPTAmiga : std::int32_t
    {
        Off = 0,
        Auto = 1,
        A500 = 2,
        A1200 = 3,
        Unfiltered = 4
    };

    enum class OpenMPTWhen : std::int32_t
    {
        Now = 0,
        Row = 1,
        Beat = 2,
        Measure = 3,
        Pattern = 4
    };

    enum class OpenMPTEventType : std::int32_t
    {
        Row = 0,
        Beat = 1,
        Measure = 2,
        Pattern = 3,
        Note = 4,
        Loop = 5,
        End = 6
    };

    enum class OpenMPTEventMask : std::int32_t
    {
        Row = 1,
        Beat = 2,
        Measure = 4,
        Pattern = 8,
        Note = 16,
        Loop = 32,
        End = 64,
        All = 127
    };

    enum class OpenMPTName : std::int32_t
    {
        Channel = 0,
        Instrument = 1,
        Sample = 2,
        Pattern = 3,
        Order = 4,
        Subsong = 5
    };

    enum class OpenMPTNote : std::int32_t
    {
        None = -1,
        Off = -2,
        Cut = -3,
        Fade = -4,
        Other = -5
    };

    enum class OpenMPTFormat : std::int32_t
    {
        Int16 = 0,
        Float32 = 1
    };

}


namespace gm_structs
{
    struct OpenMPTInfo;
    struct OpenMPTState;
    struct OpenMPTEvent;
    struct OpenMPTCell;
    struct OpenMPTStrip;

    struct OpenMPTInfo
    {
        std::string title;
        std::string artist;
        std::string type;
        std::string type_long;
        std::string container;
        std::string tracker;
        std::string date;
        double duration;
        double bpm;
        std::int32_t channels;
        std::int32_t instruments;
        std::int32_t samples;
        std::int32_t patterns;
        std::int32_t orders;
        std::int32_t subsongs;
        std::int32_t subsong;
    };

    struct OpenMPTState
    {
        std::int32_t order;
        std::int32_t pattern;
        std::int32_t row;
        std::int32_t rows;
        double seconds;
        double tempo;
        std::int32_t speed;
        double bpm;
        std::int32_t rows_per_beat;
        std::int32_t rows_per_measure;
        std::int32_t loops;
        std::int32_t playing;
        bool ended;
        bool finished;
        double rendered;
        double heard;
        double loop_frame;
    };

    struct OpenMPTEvent
    {
        gm_enums::OpenMPTEventType type;
        double song;
        std::int32_t order;
        std::int32_t pattern;
        std::int32_t row;
        double seconds;
        double late;
        std::int32_t loops;
        std::int32_t channel;
        std::int32_t note;
        std::int32_t instrument;
    };

    struct OpenMPTCell
    {
        std::int32_t note;
        std::int32_t instrument;
        std::int32_t volume_command;
        std::int32_t volume;
        std::int32_t effect;
        std::int32_t parameter;
    };

    struct OpenMPTStrip
    {
        std::string name;
        double volume;
        double pan;
        bool muted;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::OpenMPTInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::OpenMPTInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.title);
        gm::wire::codec::writeValue(_buf, obj.artist);
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.type_long);
        gm::wire::codec::writeValue(_buf, obj.container);
        gm::wire::codec::writeValue(_buf, obj.tracker);
        gm::wire::codec::writeValue(_buf, obj.date);
        gm::wire::codec::writeValue(_buf, obj.duration);
        gm::wire::codec::writeValue(_buf, obj.bpm);
        gm::wire::codec::writeValue(_buf, obj.channels);
        gm::wire::codec::writeValue(_buf, obj.instruments);
        gm::wire::codec::writeValue(_buf, obj.samples);
        gm::wire::codec::writeValue(_buf, obj.patterns);
        gm::wire::codec::writeValue(_buf, obj.orders);
        gm::wire::codec::writeValue(_buf, obj.subsongs);
        gm::wire::codec::writeValue(_buf, obj.subsong);
    }

    template<>
    inline gm_structs::OpenMPTInfo readValue<gm_structs::OpenMPTInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OpenMPTInfo obj;
        obj.title = gm::wire::codec::readValue<std::string>(_buf);
        obj.artist = gm::wire::codec::readValue<std::string>(_buf);
        obj.type = gm::wire::codec::readValue<std::string>(_buf);
        obj.type_long = gm::wire::codec::readValue<std::string>(_buf);
        obj.container = gm::wire::codec::readValue<std::string>(_buf);
        obj.tracker = gm::wire::codec::readValue<std::string>(_buf);
        obj.date = gm::wire::codec::readValue<std::string>(_buf);
        obj.duration = gm::wire::codec::readValue<double>(_buf);
        obj.bpm = gm::wire::codec::readValue<double>(_buf);
        obj.channels = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.instruments = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.samples = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.patterns = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.orders = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.subsongs = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.subsong = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OpenMPTState>(gm::byteio::IByteWriter& _buf, const gm_structs::OpenMPTState& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.order);
        gm::wire::codec::writeValue(_buf, obj.pattern);
        gm::wire::codec::writeValue(_buf, obj.row);
        gm::wire::codec::writeValue(_buf, obj.rows);
        gm::wire::codec::writeValue(_buf, obj.seconds);
        gm::wire::codec::writeValue(_buf, obj.tempo);
        gm::wire::codec::writeValue(_buf, obj.speed);
        gm::wire::codec::writeValue(_buf, obj.bpm);
        gm::wire::codec::writeValue(_buf, obj.rows_per_beat);
        gm::wire::codec::writeValue(_buf, obj.rows_per_measure);
        gm::wire::codec::writeValue(_buf, obj.loops);
        gm::wire::codec::writeValue(_buf, obj.playing);
        gm::wire::codec::writeValue(_buf, obj.ended);
        gm::wire::codec::writeValue(_buf, obj.finished);
        gm::wire::codec::writeValue(_buf, obj.rendered);
        gm::wire::codec::writeValue(_buf, obj.heard);
        gm::wire::codec::writeValue(_buf, obj.loop_frame);
    }

    template<>
    inline gm_structs::OpenMPTState readValue<gm_structs::OpenMPTState>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OpenMPTState obj;
        obj.order = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.pattern = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.row = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.rows = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.seconds = gm::wire::codec::readValue<double>(_buf);
        obj.tempo = gm::wire::codec::readValue<double>(_buf);
        obj.speed = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.bpm = gm::wire::codec::readValue<double>(_buf);
        obj.rows_per_beat = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.rows_per_measure = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.loops = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.playing = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.ended = gm::wire::codec::readValue<bool>(_buf);
        obj.finished = gm::wire::codec::readValue<bool>(_buf);
        obj.rendered = gm::wire::codec::readValue<double>(_buf);
        obj.heard = gm::wire::codec::readValue<double>(_buf);
        obj.loop_frame = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OpenMPTEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::OpenMPTEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.song);
        gm::wire::codec::writeValue(_buf, obj.order);
        gm::wire::codec::writeValue(_buf, obj.pattern);
        gm::wire::codec::writeValue(_buf, obj.row);
        gm::wire::codec::writeValue(_buf, obj.seconds);
        gm::wire::codec::writeValue(_buf, obj.late);
        gm::wire::codec::writeValue(_buf, obj.loops);
        gm::wire::codec::writeValue(_buf, obj.channel);
        gm::wire::codec::writeValue(_buf, obj.note);
        gm::wire::codec::writeValue(_buf, obj.instrument);
    }

    template<>
    inline gm_structs::OpenMPTEvent readValue<gm_structs::OpenMPTEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OpenMPTEvent obj;
        obj.type = gm::wire::codec::readValue<gm_enums::OpenMPTEventType>(_buf);
        obj.song = gm::wire::codec::readValue<double>(_buf);
        obj.order = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.pattern = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.row = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.seconds = gm::wire::codec::readValue<double>(_buf);
        obj.late = gm::wire::codec::readValue<double>(_buf);
        obj.loops = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.channel = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.note = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.instrument = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OpenMPTCell>(gm::byteio::IByteWriter& _buf, const gm_structs::OpenMPTCell& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.note);
        gm::wire::codec::writeValue(_buf, obj.instrument);
        gm::wire::codec::writeValue(_buf, obj.volume_command);
        gm::wire::codec::writeValue(_buf, obj.volume);
        gm::wire::codec::writeValue(_buf, obj.effect);
        gm::wire::codec::writeValue(_buf, obj.parameter);
    }

    template<>
    inline gm_structs::OpenMPTCell readValue<gm_structs::OpenMPTCell>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OpenMPTCell obj;
        obj.note = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.instrument = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.volume_command = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.volume = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.effect = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.parameter = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::OpenMPTStrip>(gm::byteio::IByteWriter& _buf, const gm_structs::OpenMPTStrip& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.name);
        gm::wire::codec::writeValue(_buf, obj.volume);
        gm::wire::codec::writeValue(_buf, obj.pan);
        gm::wire::codec::writeValue(_buf, obj.muted);
    }

    template<>
    inline gm_structs::OpenMPTStrip readValue<gm_structs::OpenMPTStrip>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::OpenMPTStrip obj;
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        obj.volume = gm::wire::codec::readValue<double>(_buf);
        obj.pan = gm::wire::codec::readValue<double>(_buf);
        obj.muted = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::OpenMPTInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::OpenMPTState>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::OpenMPTEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::OpenMPTCell>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::OpenMPTStrip>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

}

std::string openmpt_get_version();
std::string openmpt_library_version();
bool openmpt_is_ready();
std::int32_t openmpt_preferred_rate();
std::string openmpt_last_error();
std::string openmpt_extensions();
void openmpt_shutdown();
bool openmpt_probe(gm::wire::GMBuffer buffer, std::optional<double> offset, std::optional<double> size);
double openmpt_load_buffer(gm::wire::GMBuffer buffer, std::optional<double> offset, std::optional<double> size);
bool openmpt_free(double song);
bool openmpt_exists(double song);
std::int32_t openmpt_count();
gm_structs::OpenMPTInfo openmpt_get_info(double song);
std::string openmpt_get_message(double song);
std::string openmpt_get_warnings(double song);
std::string openmpt_get_name(double song, std::int32_t kind, std::int32_t index);
std::int32_t openmpt_find_name(double song, std::int32_t kind, std::string_view name);
std::int32_t openmpt_select_subsong(double song, std::int32_t subsong);
std::int32_t openmpt_order_pattern(double song, std::int32_t order);
std::int32_t openmpt_pattern_rows(double song, std::int32_t pattern);
gm_structs::OpenMPTCell openmpt_get_cell(double song, std::int32_t pattern, std::int32_t row, std::int32_t channel);
std::string openmpt_pattern_text(double song, std::int32_t pattern);
double openmpt_time_at(double song, std::int32_t order, std::int32_t row);
std::int32_t openmpt_set_option(double song, std::int32_t option, double value, std::optional<double> seconds);
double openmpt_get_option(double song, std::int32_t option);
std::int32_t openmpt_render(double song, gm::wire::GMBuffer buffer, double offset, std::int32_t frames, std::optional<std::int32_t> format);
std::int32_t openmpt_sync(double song, double frames);
std::int32_t openmpt_drop_pending(double song);
std::int32_t openmpt_on_event(double song, const std::optional<gm::wire::GMFunction>& callback, std::optional<std::int32_t> mask);
gm_structs::OpenMPTState openmpt_get_state(double song);
double openmpt_seek(double song, double seconds);
double openmpt_seek_order(double song, std::int32_t order, std::int32_t row);
std::int32_t openmpt_jump(double song, std::int32_t order, std::optional<std::int32_t> row, std::optional<gm_enums::OpenMPTWhen> when);
std::int32_t openmpt_channel_volume(double song, std::int32_t channel, double volume, std::optional<double> seconds, std::optional<gm_enums::OpenMPTWhen> when);
std::int32_t openmpt_channel_mute(double song, std::int32_t channel, bool muted, std::optional<double> seconds, std::optional<gm_enums::OpenMPTWhen> when);
std::int32_t openmpt_channel_pan(double song, std::int32_t channel, double pan, std::optional<double> seconds, std::optional<gm_enums::OpenMPTWhen> when);
gm_structs::OpenMPTStrip openmpt_get_channel(double song, std::int32_t channel);
double openmpt_channel_level(double song, std::int32_t channel);
std::int32_t openmpt_get_levels(double song, gm::wire::GMBuffer buffer, std::optional<double> offset);
std::int32_t openmpt_instrument_volume(double song, std::int32_t instrument, double volume, std::optional<double> seconds, std::optional<gm_enums::OpenMPTWhen> when);
std::int32_t openmpt_instrument_mute(double song, std::int32_t instrument, bool muted, std::optional<double> seconds, std::optional<gm_enums::OpenMPTWhen> when);
std::int32_t openmpt_instrument_pan(double song, std::int32_t instrument, double pan, std::optional<double> seconds, std::optional<gm_enums::OpenMPTWhen> when);
gm_structs::OpenMPTStrip openmpt_get_instrument(double song, std::int32_t instrument);
double openmpt_note_play(double song, std::int32_t instrument, std::int32_t note, std::optional<double> volume, std::optional<double> pan);
bool openmpt_note_set(double song, double id, double volume, double pan, double semitones);
bool openmpt_note_off(double song, double id);
bool openmpt_note_fade(double song, double id);
bool openmpt_note_stop(double song, double id);
bool openmpt_note_playing(double song, double id);
std::int32_t openmpt_note_render(double song, std::int32_t instrument, std::int32_t note, double volume, double hold, gm::wire::GMBuffer buffer, double offset);
