#!/bin/bash
# Compiles the extension to WebAssembly on the Mac (emsdk 4.0.15) and makes GMBigNum.js here. From the laptop, Git Bash.
# MAC_SSH: extra ssh options for the Mac (for example -o HostName=<its address> when its .local name fails).
set -e
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
ssh $MAC_SSH macmini "~/tools/heavy.sh bash -s" <<'R'
set -e -o pipefail
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
S=~/Github/GMBigNum/source/GMBigNum_gml/extensions/GMBigNum/source; O=/tmp/gmbignum_wasm; rm -rf $O; mkdir -p $O; cd $O
INC="-I$S -I$S/src -I$S/src/native -I$S/src/core -I$S/code_gen"
F="-O2 -DNDEBUG -fno-exceptions -fno-rtti -fvisibility=hidden -ffunction-sections -fdata-sections -ffp-contract=off -ffile-prefix-map=$HOME/=/"
export INC F
printf '%s\n' $S/src/core/*.cpp $S/src/native/*.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp \
  | xargs -P 4 -I{} sh -c 'em++ -std=c++17 $F -Wall -Wextra $INC -c $1 -o $(basename $1).o' _ {}
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMBigNumInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
em++ $F *.o -o GMBigNum.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sMAXIMUM_MEMORY=2GB -sINITIAL_MEMORY=4MB -sSTACK_SIZE=1MB \
  -sEXPORTED_FUNCTIONS=_malloc,_free$EXPORTS -sERROR_ON_UNDEFINED_SYMBOLS=0 -sFILESYSTEM=0 -Wl,--gc-sections
ls -la GMBigNum.wasm
R
mkdir -p _work/web
scp -q $MAC_SSH macmini:/tmp/gmbignum_wasm/GMBigNum.wasm _work/web/
ssh $MAC_SSH macmini 'rm -rf /tmp/gmbignum_wasm'
python tools/web/make_web.py _work/web/GMBigNum.wasm
python tools/web/make_web.py --yy
