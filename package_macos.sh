#!/bin/bash
# Makes Luna.app and a DMG from ./release, see README.md
# SIGN_IDENTITY   "Developer ID Application: ..."; without it the app is only good for local tests
# NOTARY_PROFILE  profile saved by "xcrun notarytool store-credentials"; without it nothing is sent to Apple
set -euo pipefail
cd "$(dirname "$0")"

DOWS="${DOWS:-$PWD/dows/dows-release}"
SIGN_IDENTITY="${SIGN_IDENTITY:--}"
NOTARY_PROFILE="${NOTARY_PROFILE:-}"
BUNDLE_ID="${BUNDLE_ID:-io.github.luna-project64.luna}"
MIN_MACOS="${MACOSX_DEPLOYMENT_TARGET:-12.0}"
VERSION="${VERSION:-$(awk '/define VERSION_LUNA_(MAJOR|MINOR|PATCH) / { v = v s $3; s = "." } END { print v }' Luna-Project64/Source/Project64-core/VersionLuna.h)}"
OUT="$PWD/build/macos/package"
APP="$OUT/Luna.app"
RES="$APP/Contents/Resources"
DMG="$OUT/Luna-$VERSION-macos-arm64.dmg"

[ -x ./release/Project64 ] || { echo "error: run build_macos.sh first" >&2; exit 1; }
[ -n "$VERSION" ] || { echo "error: version is unknown, set VERSION" >&2; exit 1; }
if [ -n "$NOTARY_PROFILE" ] && [ "$SIGN_IDENTITY" = - ]; then
	echo "error: notarization needs SIGN_IDENTITY" >&2
	exit 1
fi

rm -rf "$OUT"
mkdir -p "$APP/Contents/MacOS" "$RES"

# Everything is in Resources, code signing does not allow data files in MacOS.
# Luna looks for its files next to the executable, there it finds links.
cp -R ./release/. "$RES"
mv "$RES/Project64" "$APP/Contents/MacOS/Project64"
for file in "$RES"/*; do
	ln -s "../Resources/$(basename "$file")" "$APP/Contents/MacOS/$(basename "$file")"
done

# Fonts of Microsoft and Monotype may not be redistributed like this. macOS has its own copies, dows loads them.
(cd "$RES/Fonts" && rm -f andalemo.ttf arial*.ttf ariblk.ttf comic*.ttf cour[bi]*.ttf couri.ttf georgia*.ttf \
	impact.ttf times*.ttf trebuc*.ttf verdana*.ttf webdings.ttf)
[ -f "$RES/Fonts/courier.ttf" ] || cp ./release/Fonts/courier.ttf "$RES/Fonts"

mkdir "$RES/Licenses"
for project in Luna-Project64 GLideN64 AziAudio parallel-rsp Luna-DirectInput8 nrage-input RAIntegration; do
	for file in "$project"/LICENSE* "$project"/license*; do
		[ -f "$file" ] && cp "$file" "$RES/Licenses/$(basename "$project")-$(basename "$file")"
	done
done
cp ./pj64-parallelrdp/src/parallel-rdp/LICENSE "$RES/Licenses/parallel-rdp-LICENSE"
cp "$DOWS/licenses/"* "$RES/Licenses"

ICONSET="$OUT/Luna.iconset"
mkdir "$ICONSET"
sips -s format png Luna-Project64/Source/Project64/UserInterface/Icons/PJ64.ICO --out "$OUT/icon.png" >/dev/null
for size in 16 32 128 256; do
	sips -z $size $size "$OUT/icon.png" --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
	sips -z $((size * 2)) $((size * 2)) "$OUT/icon.png" --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$RES/Luna.icns"
rm -rf "$ICONSET" "$OUT/icon.png"

cat >"$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleDevelopmentRegion</key><string>en</string>
	<key>CFBundleExecutable</key><string>Project64</string>
	<key>CFBundleIconFile</key><string>Luna</string>
	<key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>
	<key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
	<key>CFBundleName</key><string>Luna</string>
	<key>CFBundleDisplayName</key><string>Luna Project64</string>
	<key>CFBundlePackageType</key><string>APPL</string>
	<key>CFBundleShortVersionString</key><string>$VERSION</string>
	<key>CFBundleVersion</key><string>$VERSION</string>
	<key>LSApplicationCategoryType</key><string>public.app-category.games</string>
	<key>LSMinimumSystemVersion</key><string>$MIN_MACOS</string>
	<key>NSHighResolutionCapable</key><true/>
	<key>NSPrincipalClass</key><string>NSApplication</string>
</dict>
</plist>
PLIST
plutil -lint -s "$APP/Contents/Info.plist"

macho_files() {
	find "$APP/Contents" -type f \( -name '*.dylib' -o -path '*/MacOS/Project64' \)
}

macho_files | while read -r file; do
	# paths of the build machine
	otool -l "$file" | awk '$1 == "path" { print $2 }' | grep -v '^@' | sort -u | while read -r rpath; do
		install_name_tool -delete_rpath "$rpath" "$file" 2>/dev/null
	done || true
	if otool -L "$file" | tail -n +2 | awk '{ print $1 }' | grep -vE '^(@rpath/|/usr/lib/|/System/)'; then
		echo "error: $file depends on a library outside of the app" >&2
		exit 1
	fi
	minos="$(vtool -show-build "$file" | awk '/minos/ { print $2 }')"
	if [ "$(printf '%s\n' "$minos" "$MIN_MACOS" | sort -V | tail -1)" != "$MIN_MACOS" ]; then
		echo "error: $file needs macOS $minos" >&2
		exit 1
	fi
done

# The recompiler uses MAP_JIT, parallel-rsp and window thunks of ATL make usual memory executable
ENTITLEMENTS="$OUT/entitlements.plist"
plutil -create xml1 "$ENTITLEMENTS"
/usr/libexec/PlistBuddy \
	-c 'Add :com.apple.security.cs.allow-jit bool true' \
	-c 'Add :com.apple.security.cs.allow-unsigned-executable-memory bool true' "$ENTITLEMENTS"
SIGN=(codesign --force --options runtime --sign "$SIGN_IDENTITY")
if [ "$SIGN_IDENTITY" = - ]; then
	# without a team the libraries do not pass the validation
	/usr/libexec/PlistBuddy -c 'Add :com.apple.security.cs.disable-library-validation bool true' "$ENTITLEMENTS"
else
	SIGN+=(--timestamp)
fi

macho_files | grep '\.dylib$' | while read -r file; do
	"${SIGN[@]}" "$file"
done
"${SIGN[@]}" --entitlements "$ENTITLEMENTS" "$APP"
codesign --verify --deep --strict "$APP"

mkdir "$OUT/dmg"
cp -R "$APP" "$OUT/dmg"
ln -s /Applications "$OUT/dmg/Applications"
hdiutil create -quiet -volname "Luna $VERSION" -srcfolder "$OUT/dmg" -format UDZO "$DMG"
rm -rf "$OUT/dmg"

if [ "$SIGN_IDENTITY" != - ]; then
	codesign --force --timestamp --sign "$SIGN_IDENTITY" "$DMG"
fi
if [ -n "$NOTARY_PROFILE" ]; then
	xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait
	xcrun stapler staple "$DMG"
	spctl --assess --type open --context context:primary-signature --verbose "$DMG"
fi

echo "Done: $DMG"
