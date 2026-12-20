#!/bin/bash
# Compiles the extension to WebAssembly on the Mac (emsdk 4.0.15) and makes GMOpenMPT.js here. From the laptop, Git Bash.
set -e
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
ssh macmini "~/tools/heavy.sh env X='$X' OPT='$OPT' bash -s" <<'R'
set -e -o pipefail
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
S=~/Github/GMOpenMPT/source/GMOpenMPT_gml/extensions/GMOpenMPT/source; O=/tmp/gmopenmpt_wasm; rm -rf $O; mkdir -p $O; cd $O
L=$S/third_party/libopenmpt
INC="-isystem $L -isystem $L/src -isystem $L/common -isystem $L/include -I$S -I$S/src -I$S/src/native -I$S/src/core -I$S/code_gen"
D="-DLIBOPENMPT_BUILD -DMPT_WITH_MINIZ -DMPT_WITH_MINIMP3 -DMPT_WITH_STBVORBIS -DSTB_VORBIS_NO_PULLDATA_API -DSTB_VORBIS_NO_STDIO"
# libopenmpt needs C++ exceptions: the WebAssembly ones (Chrome 95, Firefox 100, Safari 15.2 and newer) cost no speed
F="${OPT:--O2} -DNDEBUG -fwasm-exceptions -ffp-contract=off -fvisibility=hidden -ffunction-sections -fdata-sections -ffile-prefix-map=$S=. $D $X"
export INC F
printf '%s\n' $L/common/*.cpp $L/soundlib/*.cpp $L/soundlib/plugins/*.cpp $L/soundlib/plugins/dmo/*.cpp $L/sounddsp/*.cpp $L/libopenmpt/*.cpp \
  | xargs -P 4 -I{} sh -c 'em++ -std=c++17 $F -w $INC -c $1 -o l_$(basename $(dirname $1))_$(basename $1).o' _ {}
for c in miniz/miniz minimp3/minimp3 stb_vorbis/stb_vorbis; do emcc $F -w $INC -c $L/include/$c.c -o c_$(basename $c).o; done
printf '%s\n' $S/src/core/*.cpp $S/src/native/*.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp \
  | xargs -P 4 -I{} sh -c 'em++ -std=c++17 $F -Wall -Wextra $INC -c $1 -o $(basename $1).o' _ {}
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMOpenMPTInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
em++ $F *.o -o GMOpenMPT.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sINITIAL_MEMORY=8MB -sSTACK_SIZE=1MB \
  -sEXPORTED_FUNCTIONS=_malloc,_free$EXPORTS -sERROR_ON_UNDEFINED_SYMBOLS=0 -sFILESYSTEM=0 -Wl,--gc-sections
ls -la GMOpenMPT.wasm
R
mkdir -p _work/web
scp -q macmini:/tmp/gmopenmpt_wasm/GMOpenMPT.wasm _work/web/
python tools/web/make_web.py _work/web/GMOpenMPT.wasm
python tools/web/make_web.py --yy
