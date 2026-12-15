# Luna Project64 Linux

This repository provides various scripts and templates to bundle Luna on Linux

# How to build

1. Create the container

```
sh ./prepare.sh
```

2. Build dows SDK. Path to dows sdk should be set as

```
sh ./build_sdk.sh
export DOWS=${PWD}/dows/dows-release
```

3. Build libraries

```
sh ./build.sh
```

