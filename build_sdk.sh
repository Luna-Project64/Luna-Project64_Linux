#!/bin/bash

docker run \
    -u $(id -u):$(id -g) \
    -v ${PWD}:/workspace \
    -v /opt/dows:/opt/dows \
    --rm -it \
    luna
