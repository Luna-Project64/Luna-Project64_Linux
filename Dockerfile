# syntax=docker/dockerfile:1

FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    wget \
    ca-certificates \
    procps \
    build-essential \
    python3 \
    python3-dev \
    make \
    cmake \
    ripgrep \
    fd-find \
    pkg-config \
    libglib2.0-dev \
    libfreetype-dev \
    libpng-dev \
    libfontconfig1-dev \
    clang-format-17 \
    clang \
    lld \
    llvm \
    bison \
    flex \
    libx11-dev \
    libxfixes-dev \
    libxi-dev \
    libxrandr-dev \
    libxrender-dev \
    libxinerama-dev \
    libxext-dev \
    libxcb-shape0-dev \
    libxcomposite-dev \
    libxv-dev \
    libxxf86vm-dev \
    libxcursor-dev \
    libxkbcommon-dev \
    libxkbregistry-dev \
    libvulkan-dev \
    libclang-rt-dev \
    libdbus-1-dev \
    libasound2-dev \
    libpulse-dev \
    libjack-dev \
    libsndio-dev \
    libusb-1.0-0-dev \
    libssl-dev \
    libglu1-mesa-dev \
    libgl-dev \
    valgrind \
    libwayland-dev

RUN rm -rf /var/lib/apt/lists*

RUN mkdir -p /workspace
WORKDIR /workspace

RUN ln -s /usr/lib/x86_64-linux-gnu/glib-2.0 /usr/lib/glib-2.0

RUN ln -s /usr/lib/llvm-18/bin/llvm-ar /usr/local/bin/llvm-ar && ln -s /usr/lib/llvm-18/bin/llvm-ranlib /usr/local/bin/llvm-ranlib

CMD ["/bin/bash"]

