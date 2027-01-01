#!/bin/bash
set -eu

# $1 = project, $2 = extra compiler flags
build_with() {
	CFLAGS="-flto=thin -fsplit-lto-unit -fwhole-program-vtables $2"
	LFLAGS="-fuse-ld=lld -flto=thin -Wl,--lto-O3 -Wl,--thinlto-jobs=all -Wl,-mllvm,-disable-auto-upgrade-debug-info -Wl,--no-dependent-libraries"
	docker run \
	    -u $(id -u):$(id -g) \
	    -v ${PWD}:/workspace \
	    -v ${DOWS}:/opt/dows \
	    --rm \
	    luna \
	    bash -c "cmake -S ./$1/linux -B ./build/$1 -DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_FLAGS=\"${CFLAGS}\" -DCMAKE_C_FLAGS=\"${CFLAGS}\" -DCMAKE_EXE_LINKER_FLAGS=\"${LFLAGS}\" -DCMAKE_SHARED_LINKER_FLAGS=\"${LFLAGS}\" && cmake --build ./build/$1 -j12"
}

build() {
	build_with "$1" "-ffast-math"
}

build_nofast() {
	build_with "$1" ""
}

publish() {
	mkdir -p ./release/Plugin64/$1
	cp -f ./build/$2/lib$2.so ./release/Plugin64/$1
	if [[ -f ./build/$2/$2.res ]]; then
		cp -f ./build/$2/$2.res ./release/Plugin64/$1
	fi
}

publish_ex() {
	mkdir -p ./release/Plugin64/$1
	cp -f ./build/$2/lib$3.so ./release/Plugin64/$1
	if [[ -f ./build/$2/$3.res ]]; then
		cp -f ./build/$2/$3.res ./release/Plugin64/$1
	fi
}

cmp -s ./Version.h ./Luna-Project64/Source/Project64-core/Version.h || cp ./Version.h ./Luna-Project64/Source/Project64-core

mkdir -p ./build
build AziAudio
build GLideN64
build parallel-rsp
build pj64-parallelrdp
build LMapper
build Luna-DirectInput8
build nrage-input
build pj64raphnetraw
build RAIntegration
build_nofast Luna-Project64
build_nofast LunaUpdater

rm -rf ./release
cp -r ./template ./release

cp -r ${DOWS}/lib ./release/rt
cp -r ${DOWS}/Fonts ./release

publish Audio AziAudio
publish GFX GLideN64
publish_ex GFX pj64-parallelrdp pj64-parallel-rdp
publish Input LMapper
publish_ex Input Luna-DirectInput8 LunaDInput
publish_ex Input nrage-input NRage_Input_V2.4
publish_ex Input pj64raphnetraw pj64raphnetraw
publish_ex Input pj64raphnetraw pj64raphnetraw_1player
publish RSP parallel-rsp

cp ./build/Luna-Project64/libluna.so ./release
cp ./build/Luna-Project64/luna.res ./release
cp ./build/RAIntegration/libra.so ./release
cp ./build/RAIntegration/ra.res ./release
cp ./build/Luna-Project64/Project64 ./release
cp ./build/LunaUpdater/LunaU ./release
cp ./build/LunaUpdater/LunaU.res ./release

strip_symbols() {
	rm -rf ./release-debug
	find ./release -type f | while read -r f; do
		[[ "$(head -c4 "$f" | tr -d '\0')" == $'\x7f'ELF ]] || continue
		id=$(readelf -n "$f" 2>/dev/null | sed -n 's/.*Build ID: *//p')
		if [[ -z "$id" ]]; then
			echo "warning: no build-id in $f, skipping strip" >&2
			continue
		fi
		dbg=./release-debug/.build-id/${id:0:2}/${id:2}.debug
		mkdir -p "$(dirname "$dbg")"
		objcopy --only-keep-debug --compress-debug-sections=zlib "$f" "$dbg"
		strip --strip-debug "$f"   # keep .symtab/.strtab so customers get function names in gdb backtraces
		objcopy --add-gnu-debuglink="$dbg" "$f"
	done
}
strip_symbols

