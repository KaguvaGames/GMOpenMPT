// GMOpenMPT extension: the GML functions (declarations generated from spec.gmidl in code_gen/native). They check what they are given
// and change nothing when it is wrong. The engine is in src/core.
#include "GMOpenMPT_native.h"

#include "om_song.h"
#include "web.h"

#include <algorithm>
#include <cmath>
#include <exception>
#include <map>
#include <memory>
#include <optional>

using gm::wire::GMBuffer;
using gm::wire::GMFunction;
using gmom::Song;

#define GMOPENMPT_VERSION "1.0.0"

namespace
{

enum Error { kOk = 0, kNoSong = -1, kInvalidArgument = -2, kFailed = -3 };

struct Entry
{
    std::unique_ptr<Song> song;
    std::optional<GMFunction> callback;
    unsigned mask = 0;
};

std::map<int, Entry>& songs()
{
    static std::map<int, Entry> all;
    return all;
}
int g_next = 0;
std::string g_error;

int ok()
{
    g_error.clear();
    return kOk;
}
int fail(int code, const std::string& why)
{
    g_error = why;
    return code;
}
int bad(const char* why) { return fail(kInvalidArgument, why); }

Entry* entry(double id)
{
    if (id >= 1 && id <= 2147483647.0 && id == std::floor(id))
    {
        const auto it = songs().find(static_cast<int>(id));
        if (it != songs().end())
        {
            g_error.clear();
            return &it->second;
        }
    }
    g_error = "no such song: openmpt_load gives one, openmpt_free ends it";
    return nullptr;
}
Song* find(double id)
{
    Entry* e = entry(id);
    return e ? e->song.get() : nullptr;
}

bool good(double x) { return std::isfinite(x); }
// libopenmpt throws: never through GameMaker
template <class T, class F>
T guard(T otherwise, F f)
{
    try
    {
        return f();
    } catch (const std::bad_alloc&)
    {
        g_error = "not enough memory";
    } catch (const std::exception& e)
    {
        g_error = e.what();
    } catch (...)
    {
        g_error = "libopenmpt failed";
    }
    return otherwise;
}

unsigned char* bytesOf(const GMBuffer& b) { return static_cast<unsigned char*>(static_cast<void*>(b.data())); }
// A part of a buffer, from optional offset and size. nullptr = not there
unsigned char* part(const GMBuffer& b, std::optional<double> offset, std::optional<double> size, std::size_t& n)
{
    const double length = static_cast<double>(b.length()), from = offset.value_or(0), count = size.value_or(length - from);
    if (!good(from) || !good(count) || from < 0 || count < 0 || from + count > length)
    {
        bad("offset and size go beyond the buffer");
        return nullptr;
    }
    n = static_cast<std::size_t>(count);
    return bytesOf(b) + static_cast<std::size_t>(from);
}

constexpr int kWhens = 5;
struct Change
{
    double seconds = 0;
    int when = 0;
    bool fine = false;
};
Change change(std::optional<double> seconds, const std::optional<gm_enums::OpenMPTWhen>& when)
{
    Change c;
    c.seconds = seconds.value_or(0);
    c.when = when ? static_cast<int>(*when) : 0;
    if (!good(c.seconds) || c.seconds < 0 || c.seconds > 3600)
        bad("seconds go from 0 to 3600");
    else if (c.when < 0 || c.when >= kWhens)
        bad("when: an OpenMPTWhen");
    else
        c.fine = true;
    return c;
}

// Volume, mute and pan of channels and instruments are the same work
template <class F>
int strip(double id, bool instrument, int index, std::optional<double> seconds, const std::optional<gm_enums::OpenMPTWhen>& when, F f)
{
    Song* s = find(id);
    if (!s)
        return kNoSong;
    if (instrument ? index < 0 || index > s->instruments() : index < -1 || index >= s->channels())
        return bad(instrument ? "no such instrument: they go from 1, 0 = all" : "no such channel: they go from 0, -1 = all");
    const Change c = change(seconds, when);
    if (!c.fine)
        return kInvalidArgument;
    f(*s, c);
    return ok();
}
int volume(double id, bool instrument, int index, double value, std::optional<double> seconds, const std::optional<gm_enums::OpenMPTWhen>& when)
{
    if (!good(value) || value < 0 || value > 4)
        return bad("volume goes from 0 to 4");
    return strip(id, instrument, index, seconds, when, [&](Song& s, const Change& c) { s.setVolume(instrument, index, value, c.seconds, c.when); });
}
int mute(double id, bool instrument, int index, bool muted, std::optional<double> seconds, const std::optional<gm_enums::OpenMPTWhen>& when)
{
    return strip(id, instrument, index, seconds, when, [&](Song& s, const Change& c) { s.setMuted(instrument, index, muted, c.seconds, c.when); });
}
int pan(double id, bool instrument, int index, double value, std::optional<double> seconds, const std::optional<gm_enums::OpenMPTWhen>& when)
{
    if (!good(value) || value < -1 || value > 1)
        return bad("pan goes from -1 to 1");
    return strip(id, instrument, index, seconds, when, [&](Song& s, const Change& c) { s.setPan(instrument, index, value, c.seconds, c.when); });
}
gm_structs::OpenMPTStrip stripOf(double id, bool instrument, int index)
{
    gm_structs::OpenMPTStrip r{};
    r.volume = 1;
    Song* s = find(id);
    if (!s)
        return r;
    const int from = instrument ? 1 : 0, to = instrument ? s->instruments() : s->channels() - 1;
    if (index < from || index > to)
    {
        bad(instrument ? "no such instrument: they go from 1" : "no such channel: they go from 0");
        return r;
    }
    return guard(r, [&] {
        const gmom::Gain g = s->gain(instrument, index);
        r.name = s->name(!instrument ? gmom::kChannelName : s->count(gmom::kInstrumentName) > 0 ? gmom::kInstrumentName : gmom::kSampleName, index);
        r.volume = g.volume;
        r.pan = g.pan;
        r.muted = g.muted;
        return r;
    });
}

bool note(double id, double number, int action)
{
    Song* s = find(id);
    if (!s)
        return false;
    return guard(false, [&] { return s->noteEnd(number, action); });
}

std::string lower(std::string s)
{
    for (char& c : s)
        if (c >= 'A' && c <= 'Z')
            c = static_cast<char>(c + 32);
    return s;
}

} // namespace

std::string openmpt_get_version() { return GMOPENMPT_VERSION; }
std::string openmpt_library_version() { return gmom::libraryVersion(); }
bool openmpt_is_ready() { return true; }
std::int32_t openmpt_preferred_rate() { return webRate(); }
std::string openmpt_last_error() { return g_error; }
std::string openmpt_extensions() { return gmom::extensions(); }
void openmpt_shutdown() { songs().clear(); }

bool openmpt_probe(GMBuffer buffer, std::optional<double> offset, std::optional<double> size)
{
    std::size_t n = 0;
    const unsigned char* p = part(buffer, offset, size, n);
    if (!p || n == 0)
        return false;
    webReading(p, n);
    ok();
    return guard(false, [&] { return gmom::probe(p, n); });
}

double openmpt_load_buffer(GMBuffer buffer, std::optional<double> offset, std::optional<double> size)
{
    std::size_t n = 0;
    const unsigned char* p = part(buffer, offset, size, n);
    if (!p)
        return 0;
    if (n == 0)
    {
        bad("the buffer is empty");
        return 0;
    }
    webReading(p, n);
    return guard(0.0, [&] {
        std::unique_ptr<Song> s;
        try
        {
            s = Song::load(p, n);
        } catch (const std::bad_alloc&)
        {
            throw;
        } catch (const std::exception&)
        {
            fail(kFailed, gmom::probe(p, n) ? "the file starts like a song, but it is cut off or broken" : "this is no song that libopenmpt knows");
            return 0.0;
        }
        ok();
        Entry e;
        e.song = std::move(s);
        songs()[++g_next] = std::move(e);
        return static_cast<double>(g_next);
    });
}

bool openmpt_free(double song)
{
    if (!entry(song))
        return false;
    songs().erase(static_cast<int>(song));
    return true;
}
bool openmpt_exists(double song)
{
    const std::string before = g_error;
    const bool yes = entry(song) != nullptr;
    g_error = before;
    return yes;
}
std::int32_t openmpt_count() { return static_cast<std::int32_t>(songs().size()); }

gm_structs::OpenMPTInfo openmpt_get_info(double song)
{
    gm_structs::OpenMPTInfo r{};
    Song* s = find(song);
    if (!s)
        return r;
    return guard(r, [&] {
        const gmom::Info& i = s->info();
        const auto cut = [](const std::string& t) { return t.size() <= 200 ? t : t.substr(0, 200); };
        r.title = cut(i.title);
        r.artist = cut(i.artist);
        r.type = i.type;
        r.type_long = cut(i.typeLong);
        r.container = cut(i.container);
        r.tracker = cut(i.tracker);
        r.date = cut(i.date);
        r.duration = i.duration;
        r.bpm = i.bpm;
        r.channels = i.channels;
        r.instruments = i.instruments;
        r.samples = i.samples;
        r.patterns = i.patterns;
        r.orders = i.orders;
        r.subsongs = i.subsongs;
        r.subsong = i.subsong;
        return r;
    });
}
std::string openmpt_get_message(double song)
{
    Song* s = find(song);
    return s ? guard(std::string(), [&] { return s->info().message; }) : std::string();
}
std::string openmpt_get_warnings(double song)
{
    Song* s = find(song);
    return s ? guard(std::string(), [&] { return s->info().warnings; }) : std::string();
}
std::string openmpt_get_name(double song, std::int32_t kind, std::int32_t index)
{
    Song* s = find(song);
    if (!s)
        return {};
    if (kind < 0 || kind >= gmom::kNameKinds)
    {
        bad("kind: an OpenMPTName");
        return {};
    }
    return guard(std::string(), [&] { return s->name(kind, index); });
}
std::int32_t openmpt_find_name(double song, std::int32_t kind, std::string_view name)
{
    Song* s = find(song);
    if (!s)
        return -1;
    if (kind < 0 || kind >= gmom::kNameKinds)
    {
        bad("kind: an OpenMPTName");
        return -1;
    }
    return guard(-1, [&] {
        const std::string wanted = lower(std::string(name));
        for (int i = 0; i <= s->count(kind); ++i)
            if (!wanted.empty() && lower(s->name(kind, i)) == wanted)
                return i;
        return -1;
    });
}
std::int32_t openmpt_select_subsong(double song, std::int32_t subsong)
{
    Song* s = find(song);
    if (!s)
        return kNoSong;
    if (subsong < 0 || subsong >= s->count(gmom::kSubsongName))
        return bad("no such subsong");
    return guard(static_cast<int>(kFailed), [&] {
        s->selectSubsong(subsong);
        return ok();
    });
}

std::int32_t openmpt_order_pattern(double song, std::int32_t order)
{
    Song* s = find(song);
    return s ? s->orderPattern(order) : -1;
}
std::int32_t openmpt_pattern_rows(double song, std::int32_t pattern)
{
    Song* s = find(song);
    return s ? s->patternRows(pattern) : 0;
}
gm_structs::OpenMPTCell openmpt_get_cell(double song, std::int32_t pattern, std::int32_t row, std::int32_t channel)
{
    gm_structs::OpenMPTCell r{};
    r.note = gmom::kNoteNone;
    Song* s = find(song);
    if (!s)
        return r;
    const gmom::Cell c = s->cell(pattern, row, channel);
    r.note = c.note;
    r.instrument = c.instrument;
    r.volume_command = c.volumeCommand;
    r.volume = c.volume;
    r.effect = c.effect;
    r.parameter = c.parameter;
    return r;
}
std::string openmpt_pattern_text(double song, std::int32_t pattern)
{
    Song* s = find(song);
    return s ? guard(std::string(), [&] { return s->patternText(pattern); }) : std::string();
}
double openmpt_time_at(double song, std::int32_t order, std::int32_t row)
{
    Song* s = find(song);
    return s ? guard(-1.0, [&] { return s->timeAt(order, row); }) : -1;
}

std::int32_t openmpt_set_option(double song, std::int32_t option, double value, std::optional<double> seconds)
{
    Song* s = find(song);
    if (!s)
        return kNoSong;
    if (option < 0 || option >= gmom::kOptions)
        return bad("option: an OpenMPTOption");
    static const struct { double least, most; bool whole; } limits[gmom::kOptions] = {
        {0, 4, false}, {0, 2, false}, {0.1, 4, false}, {0.1, 4, false}, {-1, 1000000, true}, {0, 8, true}, {-1, 10, true}, {0, 4, true}, {8000, 192000, true}, {0, 1, true}};
    const auto& l = limits[option];
    if (!good(value) || value < l.least || value > l.most || (l.whole && value != std::floor(value)))
        return bad("this option does not take that value");
    if (option == gmom::kInterpolation && value != 0 && value != 1 && value != 2 && value != 4 && value != 8)
        return bad("Interpolation: an OpenMPTInterpolation");
    const double time = seconds.value_or(0);
    if (!good(time) || time < 0 || time > 3600)
        return bad("seconds go from 0 to 3600");
    return guard(static_cast<int>(kFailed), [&] {
        s->setOption(option, value, time);
        return ok();
    });
}
double openmpt_get_option(double song, std::int32_t option)
{
    Song* s = find(song);
    if (!s)
        return 0;
    if (option < 0 || option >= gmom::kOptions)
    {
        bad("option: an OpenMPTOption");
        return 0;
    }
    return guard(0.0, [&] { return s->getOption(option); });
}

std::int32_t openmpt_render(double song, GMBuffer buffer, double offset, std::int32_t frames, std::optional<std::int32_t> format)
{
    Song* s = find(song);
    if (!s)
        return kNoSong;
    const int f = format.value_or(0);
    if (f != 0 && f != 1)
        return bad("format: an OpenMPTFormat");
    if (frames < 0)
        return bad("frames go from 0");
    const std::size_t width = f ? 8 : 4;
    std::size_t n = 0;
    unsigned char* p = part(buffer, offset, static_cast<double>(frames) * static_cast<double>(width), n);
    if (!p)
        return kInvalidArgument;
    if (static_cast<std::size_t>(offset) % (width / 2) != 0)
        return bad("offset: a multiple of 2, or of 4 for Float32");
    return guard(static_cast<int>(kFailed), [&] {
        void* v = p;
        const int got = f ? s->render(nullptr, static_cast<float*>(v), frames) : s->render(static_cast<std::int16_t*>(v), nullptr, frames);
        webWritten(p, static_cast<std::size_t>(got) * width);
        return got;
    });
}

std::int32_t openmpt_sync(double song, double frames)
{
    Entry* e = entry(song);
    if (!e)
        return kNoSong;
    if (!good(frames) || frames < 0)
        return bad("frames go from 0");
    return guard(static_cast<int>(kFailed), [&] {
        if (!e->callback)
            return e->song->sync(frames, nullptr, 0);
        const GMFunction call = *e->callback;
        return e->song->sync(frames, [&](const gmom::Event& x) {
            gm_structs::OpenMPTEvent q{};
            q.type = static_cast<gm_enums::OpenMPTEventType>(x.type);
            q.song = song;
            q.order = x.order;
            q.pattern = x.pattern;
            q.row = x.row;
            q.seconds = x.seconds;
            q.late = x.late;
            q.loops = x.loops;
            q.channel = x.channel;
            q.note = x.note;
            q.instrument = x.instrument;
            call.call(q);
        }, e->mask);
    });
}
std::int32_t openmpt_drop_pending(double song)
{
    Song* s = find(song);
    if (!s)
        return kNoSong;
    s->dropPending();
    return ok();
}
std::int32_t openmpt_on_event(double song, const std::optional<GMFunction>& callback, std::optional<std::int32_t> mask)
{
    Entry* e = entry(song);
    if (!e)
        return kNoSong;
    const int m = mask.value_or(127 & ~((1 << gmom::kEvRow) | (1 << gmom::kEvNote)));
    if (m < 0 || m > 127)
        return bad("mask: OpenMPTEventMask, added up");
    e->callback = callback;
    e->mask = static_cast<unsigned>(m);
    return ok();
}
gm_structs::OpenMPTState openmpt_get_state(double song)
{
    gm_structs::OpenMPTState r{};
    Song* s = find(song);
    if (!s)
        return r;
    return guard(r, [&] {
        const gmom::State x = s->state();
        r.order = x.order;
        r.pattern = x.pattern;
        r.row = x.row;
        r.rows = x.rows;
        r.seconds = x.seconds;
        r.tempo = x.tempo;
        r.speed = x.speed;
        r.bpm = x.bpm;
        r.rows_per_beat = x.rowsPerBeat;
        r.rows_per_measure = x.rowsPerMeasure;
        r.loops = x.loops;
        r.playing = x.playing;
        r.ended = x.ended;
        r.finished = x.finished;
        r.rendered = x.rendered;
        r.heard = x.heard;
        r.loop_frame = x.loopFrame;
        return r;
    });
}

double openmpt_seek(double song, double seconds)
{
    Song* s = find(song);
    if (!s)
        return kNoSong;
    if (!good(seconds) || seconds < 0)
        return bad("seconds go from 0");
    return guard(static_cast<double>(kFailed), [&] { return s->seek(seconds); });
}
double openmpt_seek_order(double song, std::int32_t order, std::int32_t row)
{
    Song* s = find(song);
    if (!s)
        return kNoSong;
    if (s->orderPattern(order) < 0 || row < 0 || row >= s->patternRows(s->orderPattern(order)))
        return bad("no such place in this song");
    return guard(static_cast<double>(kFailed), [&] { return s->seekOrder(order, row); });
}
std::int32_t openmpt_jump(double song, std::int32_t order, std::optional<std::int32_t> row, std::optional<gm_enums::OpenMPTWhen> when)
{
    Song* s = find(song);
    if (!s)
        return kNoSong;
    const int r = row.value_or(0), w = when ? static_cast<int>(*when) : static_cast<int>(gmom::kPattern);
    if (w < 0 || w >= kWhens)
        return bad("when: an OpenMPTWhen");
    if (s->orderPattern(order) < 0 || r < 0 || r >= s->patternRows(s->orderPattern(order)))
        return bad("no such place in this song");
    s->jump(order, r, w);
    return ok();
}

std::int32_t openmpt_channel_volume(double song, std::int32_t channel, double value, std::optional<double> seconds, std::optional<gm_enums::OpenMPTWhen> when) { return volume(song, false, channel, value, seconds, when); }
std::int32_t openmpt_channel_mute(double song, std::int32_t channel, bool muted, std::optional<double> seconds, std::optional<gm_enums::OpenMPTWhen> when) { return mute(song, false, channel, muted, seconds, when); }
std::int32_t openmpt_channel_pan(double song, std::int32_t channel, double value, std::optional<double> seconds, std::optional<gm_enums::OpenMPTWhen> when) { return pan(song, false, channel, value, seconds, when); }
gm_structs::OpenMPTStrip openmpt_get_channel(double song, std::int32_t channel) { return stripOf(song, false, channel); }
double openmpt_channel_level(double song, std::int32_t channel)
{
    double left = 0, right = 0;
    if (Song* s = find(song))
        s->level(channel, left, right);
    return std::max(left, right);
}
std::int32_t openmpt_get_levels(double song, GMBuffer buffer, std::optional<double> offset)
{
    Song* s = find(song);
    if (!s)
        return kNoSong;
    std::size_t n = 0;
    unsigned char* p = part(buffer, offset, s->channels() * 8.0, n);
    if (!p)
        return kInvalidArgument;
    for (int c = 0; c < s->channels(); ++c)
    {
        double l = 0, r = 0;
        s->level(c, l, r);
        const float f[2] = {static_cast<float>(l), static_cast<float>(r)};
        std::copy_n(reinterpret_cast<const unsigned char*>(f), 8, p + c * 8);
    }
    webWritten(p, n);
    return s->channels();
}

std::int32_t openmpt_instrument_volume(double song, std::int32_t instrument, double value, std::optional<double> seconds, std::optional<gm_enums::OpenMPTWhen> when) { return volume(song, true, instrument, value, seconds, when); }
std::int32_t openmpt_instrument_mute(double song, std::int32_t instrument, bool muted, std::optional<double> seconds, std::optional<gm_enums::OpenMPTWhen> when) { return mute(song, true, instrument, muted, seconds, when); }
std::int32_t openmpt_instrument_pan(double song, std::int32_t instrument, double value, std::optional<double> seconds, std::optional<gm_enums::OpenMPTWhen> when) { return pan(song, true, instrument, value, seconds, when); }
gm_structs::OpenMPTStrip openmpt_get_instrument(double song, std::int32_t instrument) { return stripOf(song, true, instrument); }

double openmpt_note_play(double song, std::int32_t instrument, std::int32_t number, std::optional<double> volume, std::optional<double> pan)
{
    Song* s = find(song);
    if (!s)
        return kNoSong;
    const double v = volume.value_or(1), p = pan.value_or(0);
    if (instrument < 1 || instrument > s->instruments())
        return bad("no such instrument: they go from 1");
    if (number < 0 || number > 119)
        return bad("note goes from 0 to 119, 60 = middle C");
    if (!good(v) || v < 0 || v > 1 || !good(p) || p < -1 || p > 1)
        return bad("volume goes from 0 to 1, pan from -1 to 1");
    return guard(static_cast<double>(kFailed), [&] { return s->notePlay(instrument, number, v, p); });
}
bool openmpt_note_set(double song, double id, double volume, double pan, double semitones)
{
    Song* s = find(song);
    if (!s)
        return false;
    if (!good(volume) || volume < 0 || volume > 1 || !good(pan) || pan < -1 || pan > 1 || !good(semitones) || semitones < -24 || semitones > 24)
    {
        bad("volume goes from 0 to 1, pan from -1 to 1, semitones from -24 to 24");
        return false;
    }
    return guard(false, [&] { return s->noteSet(id, volume, pan, semitones); });
}
bool openmpt_note_off(double song, double id) { return note(song, id, Song::kOff); }
bool openmpt_note_fade(double song, double id) { return note(song, id, Song::kFade); }
bool openmpt_note_stop(double song, double id) { return note(song, id, Song::kStop); }
bool openmpt_note_playing(double song, double id)
{
    Song* s = find(song);
    return s && s->notePlaying(id);
}
std::int32_t openmpt_note_render(double song, std::int32_t instrument, std::int32_t number, double volume, double hold, GMBuffer buffer, double offset)
{
    Song* s = find(song);
    if (!s)
        return kNoSong;
    if (instrument < 1 || instrument > s->instruments())
        return bad("no such instrument: they go from 1");
    if (number < 0 || number > 119)
        return bad("note goes from 0 to 119, 60 = middle C");
    if (!good(volume) || volume < 0 || volume > 1 || !good(hold))
        return bad("volume goes from 0 to 1");
    std::size_t n = 0;
    unsigned char* p = part(buffer, offset, std::nullopt, n);
    if (!p)
        return kInvalidArgument;
    if (static_cast<std::size_t>(offset) % 2 != 0)
        return bad("offset: a multiple of 2");
    return guard(static_cast<int>(kFailed), [&] {
        void* v = p;
        const int frames = static_cast<int>(std::min<std::size_t>(n / 4, 192000 * 120));
        const int got = s->noteRender(instrument, number, volume, hold, static_cast<std::int16_t*>(v), frames);
        webWritten(p, static_cast<std::size_t>(got) * 4);
        return got;
    });
}
