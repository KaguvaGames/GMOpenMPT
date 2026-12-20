"""Copies the part of libopenmpt that GMOpenMPT compiles into third_party/libopenmpt, and puts in GMOpenMPT's hook.

    python tools/vendor_libopenmpt.py <folder of an unpacked libopenmpt-0.8.10+release.makefile.tar.gz>

The archive: https://lib.openmpt.org/files/libopenmpt/src/
sha512 22c690c71bf116123f92a0f5e7c733ed949711b46eea0922955fb08611eec738c183353f768034a5042a0e4224f6ca9df1ff8489aee075fe1d101461cfb3b43e

The hook (marked "GMOpenMPT" in the files) is the only change to libopenmpt: each tick, after the song's own volume and panning of a
channel are worked out, GMOpenMPT may change them. libopenmpt's own interface has only 65 volume steps, which the song overwrites.
"""
import pathlib, shutil, sys

src = pathlib.Path(sys.argv[1])
dst = pathlib.Path(__file__).resolve().parents[1] / 'source/GMOpenMPT_gml/extensions/GMOpenMPT/source/third_party/libopenmpt'
PATTERNS = ['LICENSE', 'common/*.h', 'common/*.cpp', 'soundlib/*.h', 'soundlib/*.cpp', 'soundlib/plugins/**/*.h', 'soundlib/plugins/**/*.cpp',
            'sounddsp/*.h', 'sounddsp/*.cpp', 'src/mpt/**/*.hpp', 'src/openmpt/**/*.hpp', 'src/openmpt/**/*.cpp',
            'libopenmpt/*.h', 'libopenmpt/*.hpp', 'libopenmpt/*.cpp', 'build/svn_version/*.h',
            'include/miniz/miniz.[ch]', 'include/miniz/LICENSE', 'include/miniz/OpenMPT.txt', 'include/minimp3/minimp3.[ch]', 'include/minimp3/LICENSE',
            'include/minimp3/OpenMPT.txt', 'include/stb_vorbis/stb_vorbis.c', 'include/stb_vorbis/OpenMPT.txt']
LEAVE_OUT = ('src/openmpt/sounddevice', 'src/openmpt/streamencoder', 'src/openmpt/soundfile_write', 'src/mpt/out_of_memory/tests',
             'libopenmpt/libopenmpt_stream_callbacks', 'libopenmpt/libopenmpt_c.cpp')
files = sorted({f for p in PATTERNS for f in src.glob(p) if f.is_file()})
size = n = 0
for f in files:
    rel = f.relative_to(src).as_posix()
    if rel.startswith(LEAVE_OUT) or '/tests/' in rel:
        continue
    to = dst / rel
    to.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(f, to)
    size += f.stat().st_size
    n += 1


def patch(name, old, new):
    f = dst / name
    t = f.read_bytes().decode('utf-8')
    nl = '\r\n' if '\r\n' in t else '\n'
    old, new = old.replace('\n', nl), new.replace('\n', nl)
    assert t.count(old) == 1, f'{name}: libopenmpt has changed here, look at the hook again'
    f.write_bytes(t.replace(old, new).encode('utf-8'))


patch('soundlib/Sndfile.h', '\tPlayState m_PlayState;\n', '''\tPlayState m_PlayState;

\t// GMOpenMPT: what the extension sees and changes while a song is worked out
\tstruct GMMixHook
\t{
\t\tvirtual void BeforeTick() = 0;                                    // the next tick is worked out now
\t\tvirtual void Tick() = 0;                                          // it was; it starts at m_lTotalSampleCount
\t\tvirtual void Loop() = 0;                                          // the song starts again (called before Tick)
\t\tvirtual void Mix(CHANNELINDEX nChn, ModChannel &chn) = 0;         // may change nRealVolume and nRealPan
\t\tvirtual int32 OplVolume(CHANNELINDEX nChn, ModChannel &chn) = 0;  // instead of nCalcVolume
\tprotected:
\t\t~GMMixHook() = default;
\t};
\tGMMixHook *m_gmMixHook = nullptr;
\tbool GMRowEnds() const { return m_PlayState.m_nTickCount >= TICKS_ROW_FINISHED - 1u || m_PlayState.m_nTickCount + 1u >= m_PlayState.TicksOnRow(); }
\tvoid GMSeed(uint32 seed) { m_PRNG = mpt::fast_prng(seed); }
\t// The row after this one is another one
\tvoid GMJump(ORDERINDEX order, ROWINDEX row)
\t{
\t\tm_PlayState.m_nNextOrder = order;
\t\tm_PlayState.m_nNextRow = row;
\t\tm_PlayState.m_nextPatStartRow = 0;
\t\tfor(auto &chn : m_PlayState.Chn)
\t\t\tchn.nPatternLoop = chn.nPatternLoopCount = 0;
\t\tm_visitedRows.Initialize(true);
\t}
\t// This row never ends: only notes of the extension sound
\tvoid GMHold()
\t{
\t\tm_PlayState.m_nFrameDelay = 0x40000000;
\t\tm_PlayState.m_nBufferCount = 0;
\t\tm_PlayState.m_nGlobalVolume = m_nDefaultGlobalVolume;
\t\tfor(CHANNELINDEX i = 0; i < GetNumChannels(); i++)
\t\t\tm_PlayState.Chn[i].rowCommand.Clear();
\t}
''')
patch('soundlib/Sndmix.cpp', '\t\t\t} else if(ReadNote())\n\t\t\t{\n\t\t\t\t// Render next tick', '''\t\t\t} else if(GMReadNote())  // GMOpenMPT: was ReadNote
\t\t\t{
\t\t\t\t// Render next tick''')
patch('soundlib/Sndfile.h', '\tbool ReadNote();\n', '''\tbool ReadNote();
\tbool GMReadNote()  // GMOpenMPT
\t{
\t\tif(m_gmMixHook)
\t\t\tm_gmMixHook->BeforeTick();
\t\tconst bool more = ReadNote();
\t\tif(more && m_gmMixHook)
\t\t\tm_gmMixHook->Tick();
\t\treturn more;
\t}
''')
patch('soundlib/Sndmix.cpp', '\t\t\t\t// Forget all but the current row.\n', '''\t\t\t\tif(m_gmMixHook)  // GMOpenMPT
\t\t\t\t\tm_gmMixHook->Loop();
\t\t\t\t// Forget all but the current row.
''')
# The same random numbers on 32 and 64 bits
patch('common/mptRandom.h', 'using fast_prng = fast_engine;', 'using fast_prng = deterministic_fast_engine; /* GMOpenMPT: was fast_engine */')
patch('soundlib/Sndmix.cpp', '\t\t// Volume ramping\n\t\tchn.dwFlags.set(CHN_VOLUMERAMP', '''\t\tif(m_gmMixHook)  // GMOpenMPT
\t\t\tm_gmMixHook->Mix(nChn, chn);

\t\t// Volume ramping
\t\tchn.dwFlags.set(CHN_VOLUMERAMP''')
patch('soundlib/Sndmix.cpp', 'Util::muldivr_unsigned(chn.nCalcVolume * chn.nGlobalVol', 'Util::muldivr_unsigned((m_gmMixHook ? m_gmMixHook->OplVolume(nChn, chn) : chn.nCalcVolume) /* GMOpenMPT */ * chn.nGlobalVol')
print(f'{n} files, {size / 1e6:.1f} MB, hook in place')
