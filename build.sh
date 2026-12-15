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

mkdir -p ./build
build AziAudio
build GLideN64
build parallel-rsp
build pj64-parallelrdp
build LMapper
build Luna-DirectInput8

