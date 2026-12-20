#!/bin/bash
# Builds tests/core_test.cpp with the engine and libopenmpt, and runs it. Linux or macOS.
# Usage: tests/run.sh [fast | safe] [more modules...]   safe = with the address and undefined behaviour sanitizers
cd "$(dirname "$0")/.." || exit 1
SRC=source/GMOpenMPT_gml/extensions/GMOpenMPT/source; L=$SRC/third_party/libopenmpt
MODE=fast; case "$1" in fast|safe) MODE=$1; shift;; esac
OUT=${GMOPENMPT_TEST_OUT:-/tmp/gmopenmpt_test}/$MODE; mkdir -p "$OUT/l"
CXX=${CXX:-clang++}; CC=${CC:-clang}
OPT="-O2 -DNDEBUG"; [ $MODE = safe ] && OPT="-O1 -g1 -fsanitize=address,undefined -fno-sanitize-recover=undefined -fno-sanitize=alignment,function,vptr"
DEF="-DLIBOPENMPT_BUILD -DMPT_WITH_MINIZ -DMPT_WITH_MINIMP3 -DMPT_WITH_STBVORBIS -DSTB_VORBIS_NO_PULLDATA_API -DSTB_VORBIS_NO_STDIO"
INC="-isystem $L -isystem $L/src -isystem $L/common -isystem $L/include -I$SRC/src/core"
F="$OPT -ffp-contract=off $DEF $INC"
for f in $L/common/*.cpp $L/soundlib/*.cpp $L/soundlib/plugins/*.cpp $L/soundlib/plugins/dmo/*.cpp $L/sounddsp/*.cpp $L/libopenmpt/*.cpp; do
    t=$OUT/l/$(echo "${f#$L/}" | tr '/' '_').o
    [ "$t" -nt "$f" ] && [ "$t" -nt $L/soundlib/Sndfile.h ] || echo "$CXX -std=c++17 -w $F -c $f -o $t"
done | tr '\n' '\0' | xargs -0 -r -n 1 -P "${JOBS:-4}" sh -c || exit 1
for f in miniz/miniz minimp3/minimp3 stb_vorbis/stb_vorbis; do
    [ -e $OUT/l/${f#*/}.o ] || $CC -w $F -c $L/include/$f.c -o $OUT/l/${f#*/}.o || exit 1
done
for f in $SRC/src/core/om_song.cpp tests/core_test.cpp; do
    $CXX -std=c++17 -Wall -Wextra -Wpedantic $F -c $f -o $OUT/$(basename $f).o || exit 1
done
$CXX $OPT $OUT/*.o $OUT/l/*.o -lpthread -o $OUT/test && $OUT/test source/GMOpenMPT_gml/datafiles/openmpt_test "$@"
