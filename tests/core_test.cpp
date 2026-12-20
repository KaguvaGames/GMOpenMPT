// Tests of the engine without GameMaker: tests/run.sh. Arguments: folder of the test modules [more modules...]
#include "om_song.h"

#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <exception>
#include <random>
#include <string>
#include <vector>

using namespace gmom;

static int g_passed = 0, g_failed = 0;
#define CHECK(x) check((x), #x, __LINE__)
static void check(bool ok, const char* what, int line)
{
    if (ok)
        ++g_passed;
    else
    {
        ++g_failed;
        std::printf("FAILED line %d: %s\n", line, what);
    }
}
static void nearly(double a, double b, double by, int line)
{
    if (std::abs(a - b) <= by)
        ++g_passed;
    else
    {
        ++g_failed;
        std::printf("FAILED line %d: %g is not %g +- %g\n", line, a, b, by);
    }
}
#define NEAR(a, b, by) nearly((a), (b), (by), __LINE__)

static std::vector<char> file(const std::string& path)
{
    std::vector<char> b;
    if (std::FILE* f = std::fopen(path.c_str(), "rb"))
    {
        char x[65536];
        std::size_t n;
        while ((n = std::fread(x, 1, sizeof x, f)) > 0)
            b.insert(b.end(), x, x + n);
        std::fclose(f);
    } else
        std::printf("no file %s\n", path.c_str());
    return b;
}
static std::unique_ptr<Song> open(const std::vector<char>& b) { return Song::load(b.data(), b.size()); }

struct Sound
{
    std::vector<std::int16_t> v;
    int rate = 48000;
    double time(int i) const { return i / static_cast<double>(rate); }
    int frames() const { return static_cast<int>(v.size() / 2); }
    // How strong one pitch is between two times, 0 to 1
    double tone(double hz, double from, double to, int channel = 2) const
    {
        const int a = static_cast<int>(from * rate), b = std::min(frames(), static_cast<int>(to * rate));
        double s = 0, c = 0, w = 0;
        for (int i = a; i < b; ++i)
        {
            const double window = 0.5 - 0.5 * std::cos(2 * 3.14159265358979 * (i - a) / (b - a));
            const double x = channel == 2 ? (v[static_cast<std::size_t>(i) * 2] + v[static_cast<std::size_t>(i) * 2 + 1]) / 2.0 : v[static_cast<std::size_t>(i * 2 + channel)];
            s += x * window * std::sin(2 * 3.14159265358979 * hz * i / rate);
            c += x * window * std::cos(2 * 3.14159265358979 * hz * i / rate);
            w += window;
        }
        return w > 0 ? 2 * std::sqrt(s * s + c * c) / w / 32768 : 0;
    }
    double pitch(double about, double from, double to) const // the strongest pitch within 60 cents
    {
        double best = 0, at = 0;
        for (double cents = -60; cents <= 60; cents += 1)
        {
            const double hz = about * std::pow(2, cents / 1200), t = tone(hz, from, to);
            if (t > best)
            {
                best = t;
                at = hz;
            }
        }
        return at;
    }
    double peak(double from, double to, int channel = 2) const
    {
        int m = 0;
        for (int i = static_cast<int>(from * rate); i < std::min(frames(), static_cast<int>(to * rate)); ++i)
            for (int c = 0; c < 2; ++c)
                if (channel == 2 || c == channel)
                    m = std::max(m, std::abs(static_cast<int>(v[static_cast<std::size_t>(i * 2 + c)])));
        return m / 32768.0;
    }
    double onset(double from, double level) const // the first frame louder than that
    {
        for (int i = static_cast<int>(from * rate); i < frames(); ++i)
            if (std::abs(static_cast<int>(v[static_cast<std::size_t>(i) * 2])) > level * 32768)
                return time(i);
        return -1;
    }
};
static Sound play(Song& s, double seconds, int block = 800)
{
    Sound x;
    x.rate = static_cast<int>(s.getOption(kSampleRate));
    const int frames = static_cast<int>(seconds * x.rate + 0.5);
    x.v.resize(static_cast<std::size_t>(frames) * 2);
    int done = 0;
    while (done < frames)
    {
        const int got = s.render(&x.v[static_cast<std::size_t>(done) * 2], nullptr, std::min(block, frames - done));
        done += got;
        if (!got)
            break;
    }
    x.v.resize(static_cast<std::size_t>(done) * 2);
    return x;
}
static std::uint32_t checksum(const Sound& s)
{
    std::uint32_t h = 2166136261u;
    for (std::int16_t x : s.v)
        h = (h ^ static_cast<std::uint16_t>(x)) * 16777619u;
    return h;
}

static const double kHz[4] = {220.0, 329.63, 440.0, 659.26};

static void tones(const std::string& dir, const std::string& kind)
{
    const std::vector<char> data = file(dir + "/tone." + kind);
    CHECK(probe(data.data(), data.size()));
    auto s = open(data);
    const Info i = s->info();
    CHECK(i.title == "GMOpenMPT test " + kind);
    CHECK(i.type == kind);
    CHECK(i.channels == 4);
    CHECK(i.orders >= 2 && i.patterns == 2 && i.subsongs == 1);
    CHECK(i.samples >= 5);
    NEAR(i.duration, 15.36, 0.001);
    NEAR(i.bpm, 125, 0.01);
    if (kind == "it")
    {
        CHECK(s->name(kChannelName, 0) == "Low" && s->name(kChannelName, 3) == "High");
        CHECK(s->name(kPatternName, 1) == "Clicks");
        CHECK(i.message.find("Second line.") != std::string::npos);
    }
    if (kind != "xm")
        CHECK(s->name(kSampleName, 1) == "sine 1" && s->name(kSampleName, 5) == "click");
    CHECK(s->name(kSampleName, 0).empty() && s->name(kSampleName, 99).empty() && s->name(kChannelName, -1).empty() && s->name(9, 0).empty());
    CHECK(s->cell(0, 0, 0).note == 57 && s->cell(0, 0, 3).note == 76 && s->cell(0, 0, 3).instrument == 4);
    CHECK(s->cell(1, 4, 0).note == 60 && s->cell(0, 1, 0).note == kNoteNone && s->cell(7, 0, 0).note == kNoteNone);
    CHECK(s->patternText(0).substr(0, 3) == "A-4");
    CHECK(s->orderPattern(0) == 0 && s->orderPattern(1) == 1 && s->orderPattern(500) == -1 && s->patternRows(0) == 64 && s->patternRows(9) == 0);
    NEAR(s->timeAt(1, 0), 7.68, 0.001);
    NEAR(s->timeAt(1, 4), 8.16, 0.001);

    // The right pitches, and the clicks at the right time
    const Sound x = play(*s, 20);
    NEAR(x.time(x.frames()), 15.36, 0.15); // ends by itself, with a short fade
    const double by = kind == "mod" ? 1.012 : kind == "s3m" ? 1.003 : 1.0013;
    for (double hz : kHz)
    {
        const double p = x.pitch(hz, 1, 3);
        CHECK(p / hz < by && hz / p < by);
        CHECK(x.tone(p, 1, 1.25) > 0.01);
    }
    NEAR(x.onset(0, 0.001), 0, 0.01);
    NEAR(x.onset(7.80, 0.01), 8.16, 0.001);
    CHECK(x.peak(8.0, 8.15) < 0.0002);
    NEAR(x.onset(8.3, 0.01), 8.64, 0.001);
    std::printf("checksum tone.%s %08x\n", kind.c_str(), checksum(x));

    // Block sizes change nothing
    s->seek(0);
    const Sound other = play(*s, 20, 777);
    int most = 0;
    for (std::size_t i = 0; i < x.v.size() && i < other.v.size(); ++i)
        most = std::max(most, std::abs(x.v[i] - other.v[i]));
    CHECK(other.frames() == x.frames() && most <= 1); // a rounding where a note ends

    // A muted channel is silent, the others are not; it comes back in the middle of its note
    s->seek(0);
    s->setMuted(false, 2, true, 0, kNow);
    const Sound m = play(*s, 4);
    CHECK(m.tone(kHz[2], 1, 1.25) < 0.0002);
    CHECK(m.tone(kHz[0], 1, 1.25) > 0.01);
    CHECK(s->gain(false, 2).muted && !s->gain(false, 1).muted);
    s->setMuted(false, 2, false, 0.5, kNow);
    const Sound back = play(*s, 3);
    CHECK(back.tone(kHz[2], 0.6, 0.85) > 0.01);
    CHECK(back.tone(kHz[2], 0, 0.1) < back.tone(kHz[2], 0.4, 0.5));

    // Half the volume is half as loud; panning
    s->seek(0);
    const double full = play(*s, 3).tone(kHz[1], 1, 1.25);
    s->seek(0);
    s->setVolume(false, 1, 0.5, 0, kNow);
    s->setPan(false, 0, -1, 0, kNow);
    s->setPan(false, 3, 1, 0, kNow);
    const Sound h = play(*s, 3);
    NEAR(h.tone(kHz[1], 1, 1.25) / full, 0.5, 0.03);
    CHECK(h.tone(kHz[0], 1, 1.25, 1) < 0.0005 && h.tone(kHz[0], 1, 1.25, 0) > 0.01);
    CHECK(h.tone(kHz[3], 1, 1.25, 0) < 0.0005 && h.tone(kHz[3], 1, 1.25, 1) > 0.01);
    s->setVolume(false, -1, 1, 0, kNow);
    s->setPan(false, -1, 0, 0, kNow);
    // By instrument
    s->seek(0);
    s->setMuted(true, 4, true, 0, kNow);
    const Sound n = play(*s, 3);
    CHECK(n.tone(kHz[3], 1, 1.25) < 0.0002 && n.tone(kHz[2], 1, 1.25) > 0.01);
    s->setMuted(true, 0, false, 0, kNow);
    // Pitch and tempo
    s->seek(0);
    s->setOption(kPitch, 1.5, 0);
    const Sound p = play(*s, 3);
    CHECK(p.tone(kHz[0] * 1.5, 1, 1.25) > 0.01 && p.tone(kHz[0], 1, 1.25) < 0.002);
    s->setOption(kPitch, 1, 0);
    s->setOption(kTempo, 2, 0);
    s->seek(0);
    const Sound t = play(*s, 20);
    NEAR(t.time(t.frames()), 7.68, 0.15);
    NEAR(t.onset(3.9, 0.01), 4.08, 0.002);
    s->setOption(kTempo, 1, 0);
    // Volume, and another rate
    s->setOption(kVolume, 0.25, 0);
    s->setOption(kSampleRate, 22050, 0);
    s->seek(0);
    const Sound q = play(*s, 3);
    NEAR(q.tone(kHz[1], 1, 1.25) / full, 0.25, 0.02);
    s->setOption(kVolume, 1, 0);
    s->setOption(kSampleRate, 48000, 0);

    // Seek
    NEAR(s->seek(8.16), 8.16, 0.0001);
    NEAR(s->seek(8.2), 8.16, 0.0001);
    NEAR(s->state().seconds, 8.16, 0.0001);
    CHECK(s->state().order == 1 && s->state().row == 4);
    NEAR(s->seek(7.65), 7.56, 0.0001);
    NEAR(s->seek(0.01), 0, 0.0001);
    NEAR(s->seek(15.3), 15.24, 0.0001);
    NEAR(s->seekOrder(1, 4), 8.16, 0.001);
    NEAR(play(*s, 1).onset(0.0, 0.01), 0, 0.001);
    CHECK(s->state().order == 1 && s->state().row == 12);
    // Sounding notes are there after a seek into the middle
    s->seek(3);
    CHECK(play(*s, 2).tone(kHz[0], 0.2, 0.45) > 0.01);
}

static void timeline(const std::string& dir)
{
    auto s = open(file(dir + "/tone.it"));
    s->setOption(kLoops, 1, 0);
    std::vector<Event> all;
    std::vector<std::int16_t> b(960 * 2);
    double heard = 0;
    for (int i = 0; i < 2000 && !s->state().ended; ++i)
    {
        s->render(b.data(), nullptr, 960);
        heard += i < 10 ? 0 : 960; // 10 blocks later
        s->sync(heard, [&](const Event& e) { all.push_back(e); }, 127);
        if (i == 60)
        {
            NEAR(s->state().seconds, 51 * 0.02, 0.0001);
            CHECK(s->state().heard == 51 * 960 && s->state().rendered == 61 * 960);
            double l = 0, r = 0;
            s->level(0, l, r);
            CHECK(l > 0.02 && r > 0.02);
        }
    }
    int n[kEvCount] = {};
    for (const Event& e : all)
        ++n[e.type];
    CHECK(n[kEvRow] == 256 && n[kEvBeat] == 64 && n[kEvMeasure] == 16 && n[kEvPattern] == 4 && n[kEvLoop] == 1 && n[kEvEnd] == 1);
    CHECK(n[kEvNote] == 2 * (4 + 16));
    for (const Event& e : all)
        if (e.type == kEvLoop)
            NEAR(e.seconds, 0, 0.0001);
    int bad = 0, k = 0;
    for (const Event& e : all)
        if (e.type == kEvRow)
        {
            bad += std::abs(e.seconds - (k % 128) * 0.12) > 0.0001 || e.late < 0 || e.late > 0.0201 || e.row != k % 64 || e.order != k / 64 % 2;
            ++k;
        }
    CHECK(bad == 0);
    CHECK(s->state().ended && s->state().loops == 1);
    CHECK(s->render(b.data(), nullptr, 960) == 0);
    s->seek(1);
    CHECK(!s->state().finished && s->render(b.data(), nullptr, 960) == 960);
    s->dropPending();
    CHECK(!s->state().ended);
    NEAR(s->state().seconds, 1.02, 0.12);

    // Jump at the next beat, and changes that wait
    s = open(file(dir + "/tone.it"));
    play(*s, 0.6); // row 4 or 5
    s->jump(1, 8, kBeat);
    s->setMuted(false, 0, true, 0, kMeasure);
    Sound x = play(*s, 4);
    NEAR(x.onset(0.40, 0.2), 0.96 - 0.6, 0.06);
    CHECK(s->state().order == 1);
    NEAR(s->state().seconds, 7.68 + 8 * 0.12 + 4.6 - 0.96, 0.01);
    CHECK(s->gain(false, 0).muted);

    // Endless
    s = open(file(dir + "/tone.mod"));
    s->setOption(kLoops, -1, 0);
    CHECK(play(*s, 100).frames() == 4800000);
    CHECK(s->state().loops == 6 && !s->state().finished);
    NEAR(s->state().seconds, 100 - 6 * 15.36, 0.001);
}

static void songs(const std::string& dir)
{
    auto s = open(file(dir + "/songs.it"));
    const Info i = s->info();
    CHECK(i.subsongs == 2 && i.instruments == 2 && i.samples == 1);
    CHECK(s->name(kInstrumentName, 2) == "Bell" && s->name(kPatternName, 2) == "Other song");
    const double d = i.duration;
    NEAR(d, 16 * 0.12 + 8 * 0.06 + 16 * 0.03, 0.02);
    s->selectSubsong(1);
    NEAR(s->info().duration, 32 * 6 * 2.5 / 100, 0.02);
    CHECK(s->state().order == 3 && s->state().pattern == 2);
    const Sound x = play(*s, 2);
    CHECK(x.tone(440 * std::pow(2, (48 - 69) / 12.0), 0.0, 0.3) > 0.05);
    std::printf("checksum songs.it %08x\n", checksum(x));

    // Notes of the game
    s->selectSubsong(0);
    s->setMuted(false, -1, true, 0, kNow);
    play(*s, 0.1);
    const double id = s->notePlay(1, 69, 1, 0);
    CHECK(s->notePlaying(id) && !s->notePlaying(id + 1) && !s->notePlaying(0) && !s->notePlaying(-5) && !s->notePlaying(1e300) && !s->notePlaying(std::nan("")));
    Sound n = play(*s, 0.5);
    CHECK(n.tone(440, 0.1, 0.5) > 0.05);
    CHECK(s->noteSet(id, 0.5, -1, 1));
    n = play(*s, 0.5);
    std::printf("pressed %.4f %.4f %.4f\n", n.tone(440 * std::pow(2, 1 / 12.0), 0.1, 0.5, 0), n.tone(440 * std::pow(2, 1 / 12.0), 0.1, 0.5, 1), n.pitch(466, 0.1, 0.5));
    CHECK(n.tone(440 * std::pow(2, 1 / 12.0), 0.1, 0.5, 0) > 0.03 && n.tone(440 * std::pow(2, 1 / 12.0), 0.1, 0.5, 1) < 0.001);
    CHECK(s->noteEnd(id, Song::kOff));
    play(*s, 3);
    CHECK(!s->notePlaying(id) && !s->noteEnd(id, Song::kStop) && !s->noteSet(id, 1, 0, 0));
    // One note alone
    std::vector<std::int16_t> b(48000 * 2 * 3);
    Sound a;
    const int got = s->noteRender(1, 69, 1, 0.5, b.data(), 48000 * 3);
    a.v.assign(b.begin(), b.begin() + got * 2);
    CHECK(got > 24000 && got < 48000 * 3);
    CHECK(a.tone(440, 0.1, 0.4) > 0.05);
    NEAR(a.onset(0, 0.005), 0, 0.002);
    CHECK(s->noteRender(1, 69, 1, 0.5, b.data(), 48000 * 3) == got); // the same again
    CHECK(s->noteRender(2, 60, 1, -1, b.data(), 1000) == 1000);

    auto m = open(file(dir + "/tone.mod"));
    const int got2 = m->noteRender(1, 69, 1, 0.5, b.data(), 48000 * 3);
    a.v.assign(b.begin(), b.begin() + got2 * 2);
    CHECK(got2 > 24000 && got2 < 48000 * 2.5);
    CHECK(a.tone(436, 0.1, 0.4) > 0.02 || a.tone(440, 0.1, 0.4) > 0.02);

    // AdLib: sounds, and its mute and volume work too
    auto o = open(file(dir + "/adlib.s3m"));
    Sound y = play(*o, 3);
    CHECK(y.peak(0.5, 3) > 0.02);
    std::printf("checksum adlib.s3m %08x, pitch %.2f\n", checksum(y), y.pitch(220, 0.5, 3));
    NEAR(y.pitch(220, 0.5, 3), 220, 3);
    double l = 0, r = 0;
    o->level(0, l, r);
    CHECK(l > 0.1);
    o->setMuted(false, 0, true, 0, kNow);
    play(*o, 0.1);
    CHECK(play(*o, 0.5).peak(0, 0.5) < 0.002);
    o->setMuted(false, 0, false, 0, kNow);
    CHECK(play(*o, 0.5).peak(0.2, 0.5) > 0.02);
}

static void broken(const std::vector<std::vector<char>>& files)
{
    int opened = 0, refused = 0;
    std::mt19937 dice(1);
    const auto attempt = [&](std::vector<char> b) {
        try
        {
            probe(b.data(), b.size());
            auto s = open(b);
            s->info();
            s->patternText(0);
            s->setOption(kLoops, -1, 0);
            play(*s, 0.3);
            s->seek(5);
            play(*s, 0.2);
            s->sync(1e9, [](const Event&) {}, 127);
            if (s->instruments() > 0)
                s->notePlay(1, 60, 1, 0);
            play(*s, 0.1);
            ++opened;
        } catch (const std::exception&)
        {
            ++refused;
        }
    };
    attempt({});
    attempt(std::vector<char>(1));
    attempt(std::vector<char>(100000));
    for (const std::vector<char>& f : files)
    {
        for (int i = 0; i < 60; ++i)
            attempt(std::vector<char>(f.begin(), f.begin() + static_cast<std::ptrdiff_t>(f.size() * static_cast<std::size_t>(i) / 60)));
        for (int i = 0; i < 150; ++i)
        {
            std::vector<char> b = f;
            for (int k = 0; k < 1 + i / 10; ++k)
                b[dice() % (i % 2 ? b.size() : std::min<std::size_t>(b.size(), 1100))] = static_cast<char>(dice());
            attempt(b);
        }
    }
    std::printf("broken files: %d played, %d refused\n", opened, refused);
    CHECK(refused > 20 && opened > 100);
}

int main(int argc, char** argv)
{
    const std::string dir = argc > 1 ? argv[1] : ".";
    std::printf("libopenmpt %s\n", libraryVersion().c_str());
    CHECK(extensions().find("it") != std::string::npos);
    try
    {
        for (const char* k : {"it", "xm", "s3m", "mod"})
            tones(dir, k);
        timeline(dir);
        songs(dir);
        std::vector<std::vector<char>> all;
        for (const char* f : {"tone.it", "tone.xm", "tone.s3m", "tone.mod", "songs.it", "adlib.s3m"})
            all.push_back(file(dir + "/" + f));
        for (int i = 2; i < argc; ++i)
        {
            all.push_back(file(argv[i]));
            auto s = open(all.back());
            const auto t0 = std::chrono::steady_clock::now();
            const Sound x = play(*s, 60);
            const double ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count();
            std::printf("checksum %s %08x: %s, %.2f s, %d channels, peak %.2f, %.2f ms for a second of it\n", std::strrchr(argv[i], '/') + 1, checksum(x),
                        s->info().typeLong.c_str(), s->info().duration, s->channels(), x.peak(0, 60), ms / x.time(x.frames()));
        }
        broken(all);
    } catch (const std::exception& e)
    {
        std::printf("exception: %s\n", e.what());
        ++g_failed;
    }
    std::printf("%d passed, %d failed\n", g_passed, g_failed);
    return g_failed ? 1 : 0;
}
