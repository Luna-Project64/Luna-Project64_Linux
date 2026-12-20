# Luna Project64 Linux

This repository provides various scripts and templates to bundle Luna on Linux

# How to build

0. Fetch the sources.

```
git submodule update --init --recursive
```

Fetch the tags for `RetroAchievements`:

```
git -C RAIntegration fetch --tags https://github.com/RetroAchievements/RAIntegration
git -C RAIntegration describe --tags --match 'RAIntegration.*'   # should print e.g. RAIntegration.1.5.0-28-g...
```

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

