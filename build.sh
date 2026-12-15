#!/bin/bash

build() {
	docker run \
	    -u $(id -u):$(id -g) \
	    -v ${PWD}:/workspace \
	    -v ${DOWS}:/opt/dows \
	    --rm -it \
	    luna \
	    bash -c "cmake -S ./$1/linux -B ./build/$1 -DCMAKE_BUILD_TYPE=Release && cmake --build ./build/$1 -j12"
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

cp ./Version.h ./Luna-Project64/Source/Project64-core

mkdir -p ./build
build AziAudio
build GLideN64
build parallel-rsp
build pj64-parallelrdp
build LMapper
build Luna-DirectInput8
build nrage-input
build Luna-Project64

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
publish RSP parallel-rsp

cp ./build/Luna-Project64/libluna.so ./release
cp ./build/Luna-Project64/luna.res ./release
cp ./build/Luna-Project64/Project64 ./release

