#include "om_song.h"

#include "common/stdafx.h"
#include "soundlib/Sndfile.h"
#include "soundlib/ModChannel.h"
#include "soundlib/modcommand.h"
#include "libopenmpt/libopenmpt_internal.h"
#include "libopenmpt/libopenmpt.hpp"
#include "libopenmpt/libopenmpt_ext.hpp"
#include "libopenmpt/libopenmpt_impl.hpp"
#include "libopenmpt/libopenmpt_ext_impl.hpp"

#include <algorithm>
#include <cmath>
#include <deque>
#include <map>
#include <utility>
#include <vector>

namespace gmom
{
// not outside: MSVC then finds two things called mpt inside libopenmpt
using namespace OpenMPT;
namespace
{

constexpr std::size_t kMaxTicks = 8192; // about 160 s that were rendered and not heard
constexpr std::size_t kMaxRows = 4096;
constexpr int kChunk = 512;

struct Silent : openmpt::log_interface
{
    void log(const std::string&) const override {}
};

// A number that moves to its target, at once or over some seconds
struct Fade
{
    double now = 1, target = 1, speed = 0;
    void set(double value, double seconds)
    {
        target = value;
        speed = seconds > 0 ? std::abs(value - now) / seconds : 0;
        if (speed <= 0)
            now = value;
    }
    void step(double seconds)
    {
        if (now == target)
            return;
        const double d = speed * seconds;
        if (std::abs(target - now) <= d * 1.000001)
            now = target;
        else
            now += target > now ? d : -d;
    }
};

struct Wish // a change that waits for a beat
{
    int when = kNow;
    double value = 0, seconds = 0;
};

struct Strip
{
    Fade volume, open, pan{0, 0, 0};
    Wish volumeWish, openWish, panWish;
    void step(double seconds)
    {
        volume.step(seconds);
        open.step(seconds);
        pan.step(seconds);
    }
    double gain() const { return volume.now * open.now; }
};

struct RowMark
{
    double frame = 0, seconds = 0, tempoFactor = 0, tempo = 0;
    int order = 0, pattern = 0, row = 0, speed = 0, rowsPerBeat = 4, rowsPerMeasure = 16, loops = 0, playing = 0;
    bool newPattern = false, loop = false, end = false;
};

struct Levels
{
    double frame = 0;
    std::vector<std::uint8_t> v;
};

class SongImpl final : public Song, public openmpt::module_ext_impl, public CSoundFile::GMMixHook
{
public:
    SongImpl(const void* data, std::size_t size, bool hold)
        : openmpt::module_ext_impl(static_cast<const char*>(data), size, std::make_unique<Silent>(), {}), hold_(hold)
    {
        strips_.resize(static_cast<std::size_t>(get_num_channels()));
        instruments_.resize(static_cast<std::size_t>(instruments()) + 1);
        m_sndFile->GMSeed(20261219u); // songs that use chance sound the same each time
        m_sndFile->m_gmMixHook = this;
        file_.assign(static_cast<const char*>(data), static_cast<const char*>(data) + size);
        restart(0);
    }

    // ----------------------------------------------------------------------------------------------------- facts
    const Info& info() override
    {
        if (!haveInfo_)
        {
            info_.title = get_metadata("title");
            info_.artist = get_metadata("artist");
            info_.type = get_metadata("type");
            info_.typeLong = get_metadata("type_long");
            info_.container = get_metadata("container");
            info_.tracker = get_metadata("tracker");
            info_.date = get_metadata("date");
            info_.message = get_metadata("message_raw");
            info_.warnings = get_metadata("warnings");
            info_.channels = get_num_channels();
            info_.instruments = get_num_instruments();
            info_.samples = get_num_samples();
            info_.patterns = get_num_patterns();
            info_.orders = get_num_orders();
            info_.subsongs = get_num_subsongs();
            info_.bpm = get_current_estimated_bpm();
            haveInfo_ = true;
        }
        info_.subsong = get_selected_subsong();
        info_.duration = get_duration_seconds();
        return info_;
    }
    int channels() const override { return static_cast<int>(strips_.size()); }
    int instruments() const override { return get_num_instruments() > 0 ? get_num_instruments() : get_num_samples(); }
    int count(int kind) const override
    {
        switch (kind)
        {
        case kChannelName: return get_num_channels();
        case kInstrumentName: return get_num_instruments();
        case kSampleName: return get_num_samples();
        case kPatternName: return get_num_patterns();
        case kOrderName: return get_num_orders();
        case kSubsongName: return get_num_subsongs();
        default: return 0;
        }
    }
    std::string name(int kind, int index) override
    {
        const int from = kind == kInstrumentName || kind == kSampleName ? 1 : 0;
        if (index < from || index >= count(kind) + from)
            return {};
        std::vector<std::string> all;
        switch (kind)
        {
        case kChannelName: all = get_channel_names(); break;
        case kInstrumentName: all = get_instrument_names(); break;
        case kSampleName: all = get_sample_names(); break;
        case kPatternName: all = get_pattern_names(); break;
        case kOrderName: all = get_order_names(); break;
        default: all = get_subsong_names(); break;
        }
        const std::size_t i = static_cast<std::size_t>(index - from);
        return i < all.size() ? all[i] : std::string();
    }
    int orderPattern(int order) const override
    {
        if (order < 0 || order >= get_num_orders() || is_order_stop_entry(order))
            return -1;
        if (is_order_skip_entry(order) || patternRows(get_order_pattern(order)) == 0)
            return -2;
        return get_order_pattern(order);
    }
    int patternRows(int pattern) const override { return pattern < 0 || pattern >= get_num_patterns() ? 0 : get_pattern_num_rows(pattern); }
    Cell cell(int pattern, int row, int channel) const override
    {
        Cell c;
        if (channel < 0 || channel >= channels() || row < 0 || row >= patternRows(pattern))
            return c;
        const ModCommand& m = *m_sndFile->Patterns[static_cast<PATTERNINDEX>(pattern)].GetpModCommand(static_cast<ROWINDEX>(row), static_cast<CHANNELINDEX>(channel));
        if (m.note >= NOTE_MIN && m.note <= NOTE_MAX)
            c.note = m.note - NOTE_MIN;
        else if (m.note != NOTE_NONE)
            c.note = m.note == NOTE_KEYOFF ? kNoteOff : m.note == NOTE_NOTECUT ? kNoteCut : m.note == NOTE_FADE ? kNoteFade : kNoteOther;
        c.instrument = m.instr;
        c.volumeCommand = static_cast<int>(m.volcmd);
        c.volume = m.vol;
        c.effect = static_cast<int>(m.command);
        c.parameter = m.param;
        return c;
    }
    std::string patternText(int pattern) const override
    {
        std::string all;
        for (int r = 0; r < patternRows(pattern); ++r)
        {
            if (r)
                all += '\n';
            for (int c = 0; c < channels(); ++c)
            {
                if (c)
                    all += '\t';
                all += format_pattern_row_channel(pattern, r, c, 0, true);
            }
        }
        return all;
    }
    double timeAt(int order, int row) override
    {
        if (order < 0 || row < 0 || orderPattern(order) < 0 || row >= patternRows(orderPattern(order)))
            return -1;
        const std::int64_t key = (static_cast<std::int64_t>(get_selected_subsong()) << 40) | (static_cast<std::int64_t>(order) << 20) | row;
        const auto it = times_.find(key);
        if (it != times_.end())
            return it->second;
        if (times_.size() > 4096)
            times_.clear();
        const double t = get_time_at_position(order, row);
        times_[key] = t;
        return t;
    }

    // ----------------------------------------------------------------------------------------------------- sound
    int render(std::int16_t* s16, float* f32, int frames) override
    {
        int done = 0;
        while (done < frames && !finished_)
        {
            const int n = std::min(frames - done, kChunk);
            countBase_ = rendered_ - static_cast<double>(m_sndFile->m_PlayState.m_lTotalSampleCount);
            const int got = static_cast<int>(read_interleaved_stereo(rate_, static_cast<std::size_t>(n), mix_));
            for (int i = 0; i < got; ++i)
            {
                volume_.step(1.0 / rate_);
                const float v = static_cast<float>(volume_.now);
                for (int c = 0; c < 2; ++c)
                {
                    const float x = mix_[i * 2 + c] * v;
                    if (f32)
                        f32[(done + i) * 2 + c] = x;
                    else
                        s16[(done + i) * 2 + c] = static_cast<std::int16_t>(std::min(32767.0f, std::max(-32768.0f, std::floor(x * 32768.0f + 0.5f))));
                }
            }
            done += got;
            rendered_ += got;
            if (got < n)
            {
                finished_ = true;
                RowMark m = head_;
                m.frame = rendered_;
                m.seconds = songTime(rendered_);
                m.newPattern = m.loop = false;
                m.end = true;
                pushRow(m);
            }
        }
        return done;
    }

    int sync(double frames, const std::function<void(const Event&)>& event, unsigned mask) override
    {
        synced_ = true;
        heard_ = std::max(heard_, std::min(frames, rendered_));
        int n = 0;
        const auto send = [&](int type, const Event& e) {
            if (!(mask & (1u << type)))
                return;
            Event x = e;
            x.type = type;
            event(x);
            ++n;
        };
        while (!rows_.empty() && rows_.front().frame <= heard_)
        {
            const RowMark m = rows_.front();
            rows_.pop_front();
            now_ = m;
            if (!event)
                continue;
            Event e;
            e.order = m.order;
            e.pattern = m.pattern;
            e.row = m.row;
            e.seconds = m.seconds;
            e.loops = m.loops;
            e.late = std::max(0.0, (frames - m.frame) / rate_);
            if (m.end)
            {
                send(kEvEnd, e);
                continue;
            }
            if (m.loop)
                send(kEvLoop, e);
            if (m.newPattern)
                send(kEvPattern, e);
            if (m.row % m.rowsPerMeasure == 0)
                send(kEvMeasure, e);
            if (m.row % m.rowsPerBeat == 0)
                send(kEvBeat, e);
            send(kEvRow, e);
            if (mask & (1u << kEvNote))
                for (int c = 0; c < channels(); ++c)
                {
                    const Cell x = cell(m.pattern, m.row, c);
                    if (x.note < 0)
                        continue;
                    e.channel = c;
                    e.note = x.note;
                    e.instrument = x.instrument;
                    send(kEvNote, e);
                }
        }
        while (ticks_.size() > 1 && ticks_[1].frame <= heard_)
            ticks_.pop_front();
        return n;
    }
    void dropPending() override
    {
        rows_.clear();
        if (!ticks_.empty())
            ticks_.erase(ticks_.begin(), ticks_.end() - 1);
        heard_ = rendered_;
        now_ = head_;
        now_.seconds = songTime(rendered_);
        now_.frame = rendered_;
        now_.end = finished_;
    }
    State state() override
    {
        const RowMark& m = synced_ ? now_ : head_;
        State s;
        s.order = m.order;
        s.pattern = m.pattern;
        s.row = m.row;
        s.rows = patternRows(m.pattern);
        s.speed = m.speed;
        s.tempo = m.tempo;
        s.rowsPerBeat = m.rowsPerBeat;
        s.rowsPerMeasure = m.rowsPerMeasure;
        s.loops = m.loops;
        s.playing = m.playing;
        s.rendered = rendered_;
        s.loopFrame = loopFrame_;
        s.heard = synced_ ? heard_ : rendered_;
        s.ended = synced_ ? now_.end : finished_;
        s.finished = finished_;
        s.seconds = m.seconds + (m.end ? 0 : std::max(0.0, s.heard - m.frame) / rate_ * m.tempoFactor);
        const double factor = m.tempoFactor > 0 ? m.tempoFactor : tempo_.now;
        if (m_sndFile->m_nTempoMode == TempoMode::Modern)
            s.bpm = m.tempo * factor;
        else if (m.speed > 0)
            s.bpm = m.tempo * (m_sndFile->m_nTempoMode == TempoMode::Alternative ? 60.0 : 24.0) / (m.speed * m.rowsPerBeat) * factor;
        return s;
    }
    void level(int channel, double& left, double& right) override
    {
        left = right = 0;
        if (channel < 0 || channel >= channels() || ticks_.empty())
            return;
        const Levels& l = synced_ ? ticks_.front() : ticks_.back();
        if (synced_ && (l.frame > heard_ || now_.end))
            return;
        left = l.v[static_cast<std::size_t>(channel) * 2] / 128.0;
        right = l.v[static_cast<std::size_t>(channel) * 2 + 1] / 128.0;
    }

    // ----------------------------------------------------------------------------------------------------- moving
    double seek(double seconds) override
    {
        seconds = std::max(0.0, seconds);
        restart(set_position_seconds(seconds));
        // libopenmpt goes to the first row after that time: one back
        int order = head_.order, row = head_.row;
        for (int tries = 0; time_ > seconds + 1e-6 && tries < 300; ++tries)
        {
            if (--row < 0)
            {
                while (--order >= 0 && orderPattern(order) < 0) {}
                if (order < 0)
                    break;
                row = patternRows(orderPattern(order)) - 1;
            }
            const double at = timeAt(order, row); // below 0: a row that the song jumps over
            if (at >= 0 && at <= seconds + 1e-6)
                return seekOrder(order, row);
        }
        return time_;
    }
    double seekOrder(int order, int row) override
    {
        restart(set_position_order_row(order, row));
        return time_;
    }
    void jump(int order, int row, int when) override
    {
        jumpOrder_ = order;
        jumpRow_ = row;
        jumpWhen_ = when;
    }
    void selectSubsong(int subsong) override
    {
        select_subsong(subsong);
        restart(0);
    }

    // ----------------------------------------------------------------------------------------------------- settings
    void setOption(int option, double value, double seconds) override
    {
        switch (option)
        {
        case kVolume: volume_.set(value, seconds); break;
        case kStereoWidth: width_.set(value, seconds); break;
        case kTempo: tempo_.set(value, seconds); break;
        case kPitch: pitch_.set(value, seconds); break;
        case kLoops: set_repeat_count(static_cast<int>(value)); break;
        case kInterpolation: set_render_param(openmpt::module::RENDER_INTERPOLATIONFILTER_LENGTH, static_cast<int>(value)); break;
        case kRamping: set_render_param(openmpt::module::RENDER_VOLUMERAMPING_STRENGTH, static_cast<int>(value)); break;
        case kAmiga: {
            static const char* const types[] = {"auto", "auto", "a500", "a1200", "unfiltered"};
            amiga_ = static_cast<int>(value);
            ctl_set_text("render.resampler.emulate_amiga_type", types[amiga_], true);
            ctl_set_boolean("render.resampler.emulate_amiga", amiga_ > 0, true);
            break;
        }
        case kSampleRate: rate_ = static_cast<int>(value); break;
        case kSeekSamples: ctl_set_boolean("seek.sync_samples", value != 0, true); break;
        default: break;
        }
    }
    double getOption(int option) const override
    {
        switch (option)
        {
        case kVolume: return volume_.now;
        case kStereoWidth: return width_.now;
        case kTempo: return tempo_.now;
        case kPitch: return pitch_.now;
        case kLoops: return get_repeat_count();
        case kInterpolation: return get_render_param(openmpt::module::RENDER_INTERPOLATIONFILTER_LENGTH);
        case kRamping: return get_render_param(openmpt::module::RENDER_VOLUMERAMPING_STRENGTH);
        case kAmiga: return amiga_;
        case kSampleRate: return rate_;
        case kSeekSamples: return ctl_get_boolean("seek.sync_samples", true) ? 1 : 0;
        default: return 0;
        }
    }

    void setVolume(bool instrument, int index, double value, double seconds, int when) override
    {
        each(instrument, index, [&](Strip& s) { wish(s.volume, s.volumeWish, value, seconds, when); });
    }
    void setMuted(bool instrument, int index, bool muted, double seconds, int when) override
    {
        each(instrument, index, [&](Strip& s) { wish(s.open, s.openWish, muted ? 0 : 1, seconds, when); });
    }
    void setPan(bool instrument, int index, double value, double seconds, int when) override
    {
        each(instrument, index, [&](Strip& s) { wish(s.pan, s.panWish, value, seconds, when); });
    }
    Gain gain(bool instrument, int index) const override
    {
        const Strip& s = (instrument ? instruments_ : strips_)[static_cast<std::size_t>(index)];
        Gain g;
        g.volume = s.volumeWish.when ? s.volumeWish.value : s.volume.target;
        g.pan = s.panWish.when ? s.panWish.value : s.pan.target;
        g.muted = (s.openWish.when ? s.openWish.value : s.open.target) == 0;
        return g;
    }

    // ----------------------------------------------------------------------------------------------------- notes
    double notePlay(int instrument, int note, double volume, double pan) override
    {
        const int channel = play_note(instrument - 1, note, volume, pan);
        noteId_ += MAX_CHANNELS;
        notes_[static_cast<std::size_t>(channel)] = noteId_ + channel;
        bend_[static_cast<std::size_t>(channel)] = 1;
        return noteId_ + channel;
    }
    bool noteEnd(double id, int action) override
    {
        const int c = noteChannel(id);
        if (c < 0)
            return false;
        if (action == kOff)
        {
            // A sample without an instrument has no release: it would sound for ever when it loops
            if (get_num_instruments() == 0)
                note_fade(c);
            note_off(c);
        } else if (action == kFade)
            note_fade(c);
        else
            stop_note(c);
        return true;
    }
    bool noteSet(double id, double volume, double pan, double semitones) override
    {
        const int c = noteChannel(id);
        if (c < 0)
            return false;
        m_sndFile->m_PlayState.Chn[static_cast<std::size_t>(c)].nVolume = static_cast<int>(std::lround(volume * 256));
        set_channel_panning(c, pan);
        bend_[static_cast<std::size_t>(c)] = std::pow(2.0, semitones / 12);
        return true;
    }
    bool notePlaying(double id) const override { return noteChannel(id) >= 0; }

    int noteRender(int instrument, int note, double volume, double hold, std::int16_t* out, int frames) override
    {
        SongImpl alone(file_.data(), file_.size(), true);
        for (int o : {kInterpolation, kRamping, kAmiga, kSampleRate, kPitch})
            alone.setOption(o, getOption(o), 0);
        alone.instruments_ = instruments_;
        std::int16_t skip[2];
        alone.render(skip, nullptr, 1); // the song's first tick, with nothing to hear
        alone.m_sndFile->GMHold();
        const double id = alone.notePlay(instrument, note, volume, 0);
        const int holdFrames = hold < 0 ? frames : static_cast<int>(std::min<double>(frames, std::floor(hold * rate_)));
        int done = 0;
        bool held = true;
        while (done < frames)
        {
            if (held && done >= holdFrames)
            {
                alone.noteEnd(id, kOff);
                held = false;
            }
            const int got = alone.render(out + done * 2, nullptr, std::min({frames - done, 256, held ? holdFrames - done : frames}));
            done += got;
            if (got == 0 || !alone.sounding(id))
                break;
        }
        while (done > 0 && std::abs(static_cast<int>(out[done * 2 - 1])) <= 1 && std::abs(static_cast<int>(out[done * 2 - 2])) <= 1)
            --done; // the silence behind it
        return done;
    }

private:
    Info info_;
    bool haveInfo_ = false, hold_ = false;
    std::vector<char> file_; // for noteRender
    std::map<std::int64_t, double> times_;
    float mix_[kChunk * 2] = {};
    int rate_ = 48000, amiga_ = 0, loops_ = 0;
    Fade volume_, width_, tempo_, pitch_;
    std::vector<Strip> strips_, instruments_;

    // Where the next sound is rendered
    double rendered_ = 0, countBase_ = 0, time_ = 0, tickFrame_ = 0, tickFactor_ = 0, loopFrame_ = 0;
    bool finished_ = false, looped_ = false, jumped_ = true, timed_ = true;
    RowMark head_;
    int jumpOrder_ = -1, jumpRow_ = 0, jumpWhen_ = kPattern;

    // What was heard
    double heard_ = 0;
    bool synced_ = false;
    RowMark now_;
    std::deque<RowMark> rows_;
    std::deque<Levels> ticks_;

    double noteId_ = 0;
    double notes_[MAX_CHANNELS] = {}, bend_[MAX_CHANNELS] = {};

    template <class F>
    void each(bool instrument, int index, F f)
    {
        std::vector<Strip>& v = instrument ? instruments_ : strips_;
        if (index < (instrument ? 1 : 0))
            for (Strip& s : v)
                f(s);
        else
            f(v[static_cast<std::size_t>(index)]);
    }
    static void wish(Fade& fade, Wish& w, double value, double seconds, int when)
    {
        w = Wish{when, value, seconds};
        if (when == kNow)
            fade.set(value, seconds);
    }

    double songTime(double frame) const { return time_ + (frame - tickFrame_) / rate_ * tickFactor_; }
    void restart(double seconds)
    {
        PlayState& p = m_sndFile->m_PlayState;
        p.m_flags.reset(SONG_ENDREACHED);
        p.m_flags.reset(SONG_FADINGSONG);
        finished_ = looped_ = false;
        jumped_ = timed_ = true;
        time_ = seconds;
        tickFrame_ = rendered_;
        tickFactor_ = 0; // no song time passes until the next tick
        loops_ = 0;
        loopFrame_ = rendered_;
        jumpOrder_ = -1;
        head_ = RowMark();
        head_.frame = rendered_;
        head_.seconds = seconds;
        head_.order = p.m_nNextOrder;
        head_.row = static_cast<int>(p.m_nNextRow);
        head_.pattern = std::max(0, orderPattern(head_.order));
        head_.speed = static_cast<int>(p.m_nMusicSpeed);
        head_.tempo = p.m_nMusicTempo.ToDouble();
        if (get_pattern_rows_per_beat(head_.pattern) > 0)
            head_.rowsPerBeat = get_pattern_rows_per_beat(head_.pattern);
        if (get_pattern_rows_per_measure(head_.pattern) > 0)
            head_.rowsPerMeasure = get_pattern_rows_per_measure(head_.pattern);
    }
    void pushRow(const RowMark& m)
    {
        rows_.push_back(m);
        if (rows_.size() > kMaxRows)
            rows_.pop_front();
    }
    int noteChannel(double id) const
    {
        const double c = std::fmod(id, static_cast<double>(MAX_CHANNELS));
        if (!(id >= MAX_CHANNELS) || c != std::floor(c) || notes_[static_cast<std::size_t>(c)] != id)
            return -1;
        const ModChannel& chn = m_sndFile->m_PlayState.Chn[static_cast<std::size_t>(c)];
        if (static_cast<int>(c) < channels() || chn.nMasterChn != 0 || (chn.nLength == 0 && !chn.dwFlags[CHN_ADLIB]))
            return -1;
        return static_cast<int>(c);
    }
    bool sounding(double id) const
    {
        const int c = noteChannel(id);
        if (c < 0)
            return false;
        const ModChannel& chn = m_sndFile->m_PlayState.Chn[static_cast<std::size_t>(c)];
        return !(chn.dwFlags[CHN_NOTEFADE] && chn.nFadeOutVol == 0 && chn.leftVol == 0 && chn.rightVol == 0);
    }

    // ----------------------------------------------------------------------------------------------------- from libopenmpt
    void BeforeTick() override
    {
        const PlayState& p = m_sndFile->m_PlayState;
        const double frame = countBase_ + static_cast<double>(p.m_lTotalSampleCount);
        const double passed = std::max(0.0, frame - tickFrame_) / rate_;
        time_ = songTime(frame);
        tickFrame_ = frame;

        if (!hold_ && m_sndFile->GMRowEnds())
        {
            const bool pattern = p.m_nNextOrder != p.m_nCurrentOrder || p.m_nNextRow == 0 || jumped_;
            const int nextRow = static_cast<int>(p.m_nNextRow);
            const int beat = p.m_nCurrentRowsPerBeat ? static_cast<int>(p.m_nCurrentRowsPerBeat) : 4;
            const int measure = p.m_nCurrentRowsPerMeasure ? static_cast<int>(p.m_nCurrentRowsPerMeasure) : 16;
            const auto due = [&](int when) {
                return pattern || (when != kPattern && nextRow % (when == kMeasure ? measure : when == kBeat ? beat : 1) == 0);
            };
            if (jumpOrder_ >= 0 && due(jumpWhen_))
            {
                m_sndFile->GMJump(static_cast<ORDERINDEX>(jumpOrder_), static_cast<ROWINDEX>(jumpRow_));
                jumpOrder_ = -1;
                jumped_ = true;
                timed_ = false;
            }
            const auto grant = [&](Fade& fade, Wish& w) {
                if (w.when == kNow || !due(w.when))
                    return;
                fade.set(w.value, w.seconds);
                w.when = kNow;
            };
            for (std::vector<Strip>* v : {&strips_, &instruments_})
                for (Strip& s : *v)
                {
                    grant(s.volume, s.volumeWish);
                    grant(s.open, s.openWish);
                    grant(s.pan, s.panWish);
                }
        }
        for (std::vector<Strip>* v : {&strips_, &instruments_})
            for (Strip& s : *v)
                s.step(passed);
        tempo_.step(passed);
        pitch_.step(passed);
        width_.step(passed);
        m_sndFile->m_nTempoFactor = static_cast<std::uint32_t>(std::lround(65536.0 / tempo_.now));
        m_sndFile->m_nFreqFactor = static_cast<std::uint32_t>(std::lround(65536.0 * pitch_.now));
        m_sndFile->m_MixerSettings.m_nStereoSeparation = static_cast<int>(std::lround(width_.now * MixerSettings::StereoSeparationScale));
        tickFactor_ = tempo_.now;
    }
    void Loop() override
    {
        looped_ = true;
        timed_ = false;
        ++loops_;
    }
    void Tick() override
    {
        if (hold_)
            return;
        const PlayState& p = m_sndFile->m_PlayState;
        if (p.m_nTickCount == 0)
        {
            head_.newPattern = p.m_nCurrentOrder != head_.order || jumped_ || looped_;
            head_.order = p.m_nCurrentOrder;
            head_.pattern = p.m_nPattern;
            head_.row = static_cast<int>(p.m_nRow);
            head_.speed = static_cast<int>(p.m_nMusicSpeed);
            head_.tempo = p.m_nMusicTempo.ToDouble();
            head_.rowsPerBeat = p.m_nCurrentRowsPerBeat ? static_cast<int>(p.m_nCurrentRowsPerBeat) : 4;
            head_.rowsPerMeasure = p.m_nCurrentRowsPerMeasure ? static_cast<int>(p.m_nCurrentRowsPerMeasure) : 16;
            if (!timed_)
            {
                const double t = timeAt(head_.order, head_.row);
                if (t >= 0)
                    time_ = t;
                else if (looped_)
                    time_ = 0;
            }
            if (looped_)
                loopFrame_ = tickFrame_;
            head_.loop = looped_;
            head_.loops = loops_;
            looped_ = jumped_ = false;
            timed_ = true;
            head_.frame = tickFrame_;
            head_.seconds = time_;
            head_.tempoFactor = tempo_.now;
            head_.playing = get_current_playing_channels();
            pushRow(head_);
        }
        Levels l;
        if (ticks_.size() >= kMaxTicks)
        {
            l = std::move(ticks_.front());
            ticks_.pop_front();
        }
        l.frame = tickFrame_;
        l.v.assign(strips_.size() * 2, 0);
        for (std::size_t i = 0; i < p.Chn.size(); ++i)
        {
            const ModChannel& chn = p.Chn[i];
            const std::size_t c = stripOf(i, chn);
            if (c >= strips_.size())
                continue;
            int left = chn.nLeftVU, right = chn.nRightVU;
            if (chn.dwFlags[CHN_ADLIB] && !chn.dwFlags[CHN_KEYOFF])
                left = right = chn.nRealVolume / 128;
            l.v[c * 2] = std::max(l.v[c * 2], static_cast<std::uint8_t>(std::min(128, left)));
            l.v[c * 2 + 1] = std::max(l.v[c * 2 + 1], static_cast<std::uint8_t>(std::min(128, right)));
        }
        ticks_.push_back(std::move(l));
    }
    // Old notes that still ring (new note actions) belong to the channel they come from. Notes of the game belong to none
    std::size_t stripOf(std::size_t i, const ModChannel& chn) const { return i < strips_.size() ? i : static_cast<std::size_t>(chn.nMasterChn) - 1; }
    const Strip& instrumentStrip(const ModChannel& chn) const
    {
        std::size_t n = 0;
        if (get_num_instruments() > 0)
        {
            if (chn.pModInstrument)
                for (std::size_t i = 1; i < instruments_.size() && !n; ++i)
                    if (m_sndFile->Instruments[i] == chn.pModInstrument)
                        n = i;
        } else if (chn.pModSample)
            n = static_cast<std::size_t>(chn.pModSample - &m_sndFile->GetSample(0));
        return instruments_[n < instruments_.size() ? n : 0];
    }
    int gained(int volume, CHANNELINDEX nChn, const ModChannel& chn) const
    {
        const std::size_t c = stripOf(nChn, chn);
        if (c < strips_.size() && hold_)
            return 0;
        const double g = instrumentStrip(chn).gain() * (c < strips_.size() ? strips_[c].gain() : 1.0);
        return g == 1.0 ? volume : std::min(16384, static_cast<int>(std::lround(volume * g)));
    }
    void Mix(CHANNELINDEX nChn, ModChannel& chn) override
    {
        chn.nRealVolume = gained(chn.nRealVolume, nChn, chn);
        const std::size_t c = stripOf(nChn, chn);
        const double pan = std::max(-1.0, std::min(1.0, instrumentStrip(chn).pan.now + (c < strips_.size() ? strips_[c].pan.now : 0.0)));
        if (c >= strips_.size() && bend_[nChn] != 1 && noteChannel(notes_[nChn]) == nChn) // a note of the game, higher or lower
            chn.increment = SamplePosition(static_cast<SamplePosition::value_t>(std::llround(static_cast<double>(chn.increment.GetRaw()) * bend_[nChn])));
        if (pan != 0.0) // a part of the way to that side
            chn.nRealPan += static_cast<int>(std::lround(pan * (pan < 0 ? chn.nRealPan : 256 - chn.nRealPan)));
    }
    int32 OplVolume(CHANNELINDEX nChn, ModChannel& chn) override { return gained(chn.nCalcVolume, nChn, chn); }
};

} // namespace

std::string libraryVersion() { return openmpt::string::get("library_version"); }
std::string extensions()
{
    std::string all;
    for (const std::string& e : openmpt::module_impl::get_supported_extensions())
        all += (all.empty() ? "" : ";") + e;
    return all;
}
bool probe(const void* data, std::size_t size)
{
    const std::size_t head = std::min<std::size_t>(size, openmpt::module_impl::probe_file_header_get_recommended_size());
    return openmpt::module_impl::probe_file_header(openmpt::probe_file_header_flags_default2, static_cast<const std::uint8_t*>(data), head, size)
        == openmpt::probe_file_header_result_success;
}
std::unique_ptr<Song> Song::load(const void* data, std::size_t size) { return std::make_unique<SongImpl>(data, size, false); }

} // namespace gmom
