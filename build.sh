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
	cp -f ./build/$2/lib$2.so ./release/Plugin64/$2
	if [[ -f ./build/$2/$2.res ]]; then
		cp -f ./build/$2/$2.res ./release/Plugin64/$2
	fi
}

publish_ex() {
	mkdir -p ./release/Plugin64/$1
	cp -f ./build/$2/lib$3.so ./release/Plugin64/$2
	if [[ -f ./build/$2/$3.res ]]; then
		cp -f ./build/$2/$3.res ./release/Plugin64/$2
	fi
}

mkdir -p ./build
build AziAudio
build GLideN64
build parallel-rsp
build pj64-parallelrdp
build LMapper
build Luna-DirectInput8
build nrage-input

rm -rf ./release
cp -r ./template ./release

publish Audio AziAudio
publish GFX GLideN64
publish_ex GFX pj64-parallelrdp pj64-parallel-rdp
publish Input LMapper
publish_ex Input Luna-DirectInput8 LunaDInput
publish_ex Input nrage-input NRage_Input_V2.4
publish RSP parallel-rsp

