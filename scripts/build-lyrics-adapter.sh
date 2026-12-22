#!/usr/bin/env bash
# 仅构建 QQ 音乐播放信息读取所需的 MediaRemoteAdapter。首次构建缓存固定版本。
set -euo pipefail
app="${1:?app bundle required}"
revision=ca788dc4375c50433e64c7891a8002eda2018a3d
digest=bccf5d8b06592c55385f804e9a55b36d45feffdc801f7e4733f40a9e571d3e26
cache="build/MediaRemoteAdapter"
mkdir -p "$cache"
archive="$cache/$revision.tar.gz"
if [[ ! -f "$archive" ]]; then
    download="$(mktemp "$cache/download.XXXXXX")"
    curl --fail --silent --show-error --location --retry 2 --max-time 60 \
        "https://codeload.github.com/ungive/mediaremote-adapter/tar.gz/$revision" -o "$download"
    echo "$digest  $download" | shasum -a 256 -c -
    mv "$download" "$archive"
fi
echo "$digest  $archive" | shasum -a 256 -c -
src="$cache/$revision"
mkdir -p "$src"
tar -xzf "$archive" -C "$src" --strip-components=1
framework="$app/Contents/Frameworks/MediaRemoteAdapter.framework"
version="$framework/Versions/A"
mkdir -p "$version/Resources"
ln -s A "$framework/Versions/Current"
ln -s Versions/Current/MediaRemoteAdapter "$framework/MediaRemoteAdapter"
ln -s Versions/Current/Resources "$framework/Resources"
cat > "$version/Resources/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>com.vandenbe.MediaRemoteAdapter</string>
<key>CFBundleExecutable</key><string>MediaRemoteAdapter</string>
<key>CFBundlePackageType</key><string>FMWK</string>
<key>CFBundleVersion</key><string>0.1.0</string>
</dict></plist>
PLIST
archs=(-arch "$(uname -m)")
if [[ "${NOTCHISLAND_UNIVERSAL:-0}" == 1 ]]; then
    archs=(-arch arm64 -arch x86_64)
fi
xcrun clang -dynamiclib -O2 -fobjc-arc -mmacosx-version-min=14.0 "${archs[@]}" \
    -I"$src/include" -I"$src/src" "$src"/src/{adapter,private,utility}/*.m \
    -framework AppKit -framework Foundation -framework UniformTypeIdentifiers \
    -install_name @rpath/MediaRemoteAdapter.framework/Versions/A/MediaRemoteAdapter \
    -o "$version/MediaRemoteAdapter"
cp "$src/bin/mediaremote-adapter.pl" "$app/Contents/Resources/"
codesign --force --timestamp=none --sign "${NOTCHISLAND_SIGN_IDENTITY:--}" "$framework"
