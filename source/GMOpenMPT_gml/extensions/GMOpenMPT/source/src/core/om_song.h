// One loaded song: libopenmpt's module with GMOpenMPT's own volumes, its timeline of what was rendered, and notes of the game.
// Nothing here knows GameMaker. Not for several threads.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <memory>
#include <string>

namespace gmom
{

enum When { kNow = 0, kRow = 1, kBeat = 2, kMeasure = 3, kPattern = 4 };
enum EventType { kEvRow = 0, kEvBeat = 1, kEvMeasure = 2, kEvPattern = 3, kEvNote = 4, kEvLoop = 5, kEvEnd = 6, kEvCount = 7 };
enum Option { kVolume = 0, kStereoWidth, kTempo, kPitch, kLoops, kInterpolation, kRamping, kAmiga, kSampleRate, kSeekSamples, kOptions };
enum NameKind { kChannelName = 0, kInstrumentName, kSampleName, kPatternName, kOrderName, kSubsongName, kNameKinds };
enum NoteKind { kNoteNone = -1, kNoteOff = -2, kNoteCut = -3, kNoteFade = -4, kNoteOther = -5 };

struct Info
{
    std::string title, artist, type, typeLong, container, tracker, date, message, warnings;
    double duration = 0, bpm = 0;
    int channels = 0, instruments = 0, samples = 0, patterns = 0, orders = 0, subsongs = 0, subsong = 0;
};

struct Cell
{
    int note = kNoteNone, instrument = 0, volumeCommand = 0, volume = 0, effect = 0, parameter = 0;
};

struct State
{
    int order = 0, pattern = 0, row = 0, rows = 0, speed = 0, rowsPerBeat = 4, rowsPerMeasure = 16, loops = 0, playing = 0;
    double seconds = 0, tempo = 0, bpm = 0, rendered = 0, heard = 0, loopFrame = 0;
    bool ended = false;    // the end was heard
    bool finished = false; // the end was rendered: render gives nothing more
};

struct Event
{
    int type = 0, order = 0, pattern = 0, row = 0, channel = -1, note = kNoteNone, instrument = 0, loops = 0;
    double seconds = 0, late = 0;
};

struct Gain // of a channel or an instrument
{
    double volume = 1, pan = 0;
    bool muted = false;
};

std::string libraryVersion();
std::string extensions();
bool probe(const void* data, std::size_t size);

class Song
{
public:
    // Throws std::exception when the file is no song
    static std::unique_ptr<Song> load(const void* data, std::size_t size);
    virtual ~Song() = default;

    virtual const Info& info() = 0;
    virtual int channels() const = 0;
    virtual int instruments() const = 0; // or samples, when the song has no instruments
    virtual std::string name(int kind, int index) = 0;
    virtual int count(int kind) const = 0;
    virtual int orderPattern(int order) const = 0;  // -1 the end, -2 skipped
    virtual int patternRows(int pattern) const = 0; // 0 = no such pattern
    virtual Cell cell(int pattern, int row, int channel) const = 0;
    virtual std::string patternText(int pattern) const = 0;
    virtual double timeAt(int order, int row) = 0;

    // One of s16 and f32; stereo. Returns the frames written: fewer at the end of the song
    virtual int render(std::int16_t* s16, float* f32, int frames) = 0;
    // So many frames were heard. Returns how many events it gave
    virtual int sync(double frames, const std::function<void(const Event&)>& event, unsigned mask) = 0;
    virtual void dropPending() = 0;
    virtual State state() = 0;
    virtual void level(int channel, double& left, double& right) = 0;

    virtual double seek(double seconds) = 0;
    virtual double seekOrder(int order, int row) = 0;
    virtual void jump(int order, int row, int when) = 0;
    virtual void selectSubsong(int subsong) = 0;

    virtual void setOption(int option, double value, double seconds) = 0; // already checked
    virtual double getOption(int option) const = 0;

    // instrument = true: index is an instrument (from 1). Index -1 for channels, 0 for instruments = all of them
    virtual void setVolume(bool instrument, int index, double value, double seconds, int when) = 0;
    virtual void setMuted(bool instrument, int index, bool muted, double seconds, int when) = 0;
    virtual void setPan(bool instrument, int index, double value, double seconds, int when) = 0;
    virtual Gain gain(bool instrument, int index) const = 0; // what it goes to

    virtual double notePlay(int instrument, int note, double volume, double pan) = 0;
    enum NoteAction { kOff, kStop, kFade };
    virtual bool noteEnd(double id, int action) = 0;
    virtual bool noteSet(double id, double volume, double pan, double semitones) = 0;
    virtual bool notePlaying(double id) const = 0;
    // One note alone, from its start: for a sound that plays at once. Returns the frames written: fewer when the note is over
    virtual int noteRender(int instrument, int note, double volume, double hold, std::int16_t* out, int frames) = 0;
};

} // namespace gmom
