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

# How to release

The tag is `v` and the version from `Luna-Project64/Source/Project64-core/VersionLuna.h`, for example `v3.7.5`.
Users are notified when one of these three numbers has increased.

For a silent update add a fourth number: `v3.7.5.1` for 3.7.5a, `v3.7.5.2` for 3.7.5b. Users of 3.7.5 are not notified,
users of 3.7.4 are. The letter goes to `VERSION_LUNA_HOTFIX` and the title of the release, but not to the tag: the old
updater for Windows shows an error for tags with letters.

Attach the contents of `release` as `Project64.zip`, without a folder inside.

# How to build on macOS

Only ARM64 (Apple silicon) is supported. No container is needed, but Xcode (the full one, MoltenVK needs it) and [CMake](https://cmake.org/download/) are.
Nothing from Homebrew is used: libpng, freetype, libjpeg-turbo, libtiff, MoltenVK and bison are downloaded as sources with pinned checksums and built by `dows/scripts/build-deps-macos.sh`.

The result works on macOS 12 and later, `MACOSX_DEPLOYMENT_TARGET` changes that.

Fetch the sources and the tags as in step 0 above, then

```
./build_sdk_macos.sh
./build_macos.sh
./release/Project64
```

`build_macos.sh` can also build single projects, for example `./build_macos.sh GLideN64`. That does not update `release`.

Differences from Linux:

- Command is the Alt key, so Command+Enter switches to fullscreen.
- Settings and saves are in `~/.dows/Luna-Project64`, as on Linux.
- For a keyboard, pick "Luna DInput" as the input plugin.
- ParaLLEl-RDP runs on Vulkan with MoltenVK. As on other systems, it needs "Graphic HLE" to be disabled in the plugin settings.

## Making Luna.app

```
./package_macos.sh
```

puts `Luna.app` and a DMG to `build/macos/package`. Without a certificate it is only good for local tests. For a release:

1. Create a "Developer ID Application" certificate in Xcode: Settings, Accounts, Manage Certificates.
2. Save the notarization credentials once, it asks for an app-specific password: `xcrun notarytool store-credentials luna --apple-id <apple id> --team-id <team id>`
3. Run

```
SIGN_IDENTITY="Developer ID Application: <name> (<team id>)" NOTARY_PROFILE=luna ./package_macos.sh
```
