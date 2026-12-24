#!/bin/bash

docker run \
    -u $(id -u):$(id -g) \
    -v ${PWD}:/workspace \
    --rm \
    luna \
    bash /workspace/dows/scripts/bundle-release.sh

