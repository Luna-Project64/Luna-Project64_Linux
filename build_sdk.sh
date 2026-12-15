#!/bin/bash

docker run \
    -u $(id -u):$(id -g) \
    -v ${PWD}:/workspace \
    --rm -it \
    -e SDL_LIBRARY=/workspace/sdl-release \
    luna \
    bash /workspace/dows/scripts/bundle-release.sh

