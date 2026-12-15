#!/bin/bash

docker run \
    -u $(id -u):$(id -g) \
    -v ${PWD}:/workspace \
    -v ${SDK}:/opt/dows \
    --rm -it \
    -e SDL_LIBRARY=/workspace/sdl-release \
    luna \
    /workspace/dows/scripts/bundle-release.sh

