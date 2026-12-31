#!/bin/bash
# Builds Luna and its plugins for macOS (ARM64), see README.md
# usage: build_macos.sh [project...]; without arguments everything is built and put to ./release
set -eu
cd "$(dirname "$0")"

DOWS="${DOWS:-$PWD/dows/dows-release}"
export MACOSX_DEPLOYMENT_TARGET="${MACOSX_DEPLOYMENT_TARGET:-12.0}"
BUILD=./build/macos
ALL="AziAudio GLideN64 parallel-rsp pj64-parallelrdp LMapper Luna-DirectInput8 nrage-input RAIntegration Luna-Project64"

if [ ! -d "$DOWS/lib" ]; then
	echo "dows SDK is not found in $DOWS, run build_sdk_macos.sh first" >&2
	exit 1
fi

build() {
	local flags="-ffast-math"
	[ "$1" = Luna-Project64 ] && flags=""
	cmake -S "./$1/linux" -B "$BUILD/$1" -DCMAKE_BUILD_TYPE=Release -DCMAKE_MAKE_PROGRAM=/usr/bin/make -DDOWS="$DOWS" \
		-DCMAKE_OSX_DEPLOYMENT_TARGET="$MACOSX_DEPLOYMENT_TARGET" \
		-DCMAKE_C_FLAGS="$flags" -DCMAKE_CXX_FLAGS="$flags"
	cmake --build "$BUILD/$1" -j"${JOBS:-$(sysctl -n hw.ncpu)}" -- ${MAKE_ARGS:-}
}

cmp -s ./Version.h ./Luna-Project64/Source/Project64-core/Version.h || cp ./Version.h ./Luna-Project64/Source/Project64-core

for project in ${@:-$ALL}; do
	build "$project"
done

# only some projects were asked for
[ $# -eq 0 ] || exit 0

publish() {
	mkdir -p "./release/Plugin64/$1"
	cp -f "$BUILD/$2/lib$3.dylib" "./release/Plugin64/$1"
	if [ -f "$BUILD/$2/$3.res" ]; then
		cp -f "$BUILD/$2/$3.res" "./release/Plugin64/$1"
	fi
}

rm -rf ./release
cp -r ./template ./release
cp -r "$DOWS/lib" ./release/rt
cp -r "$DOWS/Fonts" ./release

publish Audio AziAudio AziAudio
publish GFX GLideN64 GLideN64
publish GFX pj64-parallelrdp pj64-parallel-rdp
publish Input LMapper LMapper
publish Input Luna-DirectInput8 LunaDInput
publish Input nrage-input NRage_Input_V2.4
publish RSP parallel-rsp parallel-rsp

cp "$BUILD"/Luna-Project64/libluna.dylib "$BUILD"/Luna-Project64/luna.res "$BUILD"/Luna-Project64/Project64 ./release
cp "$BUILD"/RAIntegration/libra.dylib "$BUILD"/RAIntegration/ra.res ./release

echo "Done: $PWD/release"
