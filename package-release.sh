#!/bin/bash
# Publisher only. Use an APFS workspace with the verified Sparkle distribution in sdk/.
set -euo pipefail
cd "$(dirname "$0")"
work="${1:?Pass an absolute APFS build directory}"
sdk="$work/sdk"
out="$work/release"
mkdir "$out"
mkdir "$out/stage"
app="$out/stage/HolidayOverlay.app"
mkdir -p "$app/Contents/"{MacOS,Frameworks,Resources}
lipo -create "$work/arm64" "$work/x86_64" -output "$app/Contents/MacOS/HolidayOverlay"
ditto "$sdk/Sparkle.framework" "$app/Contents/Frameworks/Sparkle.framework"
cp "$sdk/LICENSE" "$app/Contents/Resources/Sparkle-LICENSE.txt"
plist="$app/Contents/Info.plist"
sed -n '/^<?xml/,/^<\/plist>/p' build.sh > "$plist"
plutil -insert SUFeedURL -string https://raw.githubusercontent.com/wakeupbrk/HolidayOverlay/main/appcast.xml "$plist"
plutil -insert SUPublicEDKey -string 'DR/YE909zi/9CycYNxyUN9UIWsse8KNPnquLDiBbdVg=' "$plist"
plutil -insert SURequireSignedFeed -bool YES "$plist"
plutil -insert SUEnableAutomaticChecks -bool YES "$plist"
plutil -insert SUEnableSystemProfiling -bool NO "$plist"
plutil -insert SUScheduledCheckInterval -integer 86400 "$plist"
version=$(plutil -extract CFBundleShortVersionString raw "$plist")
build=$(plutil -extract CFBundleVersion raw "$plist")
codesign -fs - "$app"
codesign --verify --deep --strict --all-architectures "$app"
cd "$out"
COPYFILE_DISABLE=1 tar cf HolidayOverlay.tar -C stage HolidayOverlay.app
ln -s /Applications stage/Applications
hdiutil create -volname 'Holiday Overlay' -srcfolder stage -fs HFS+ -format UDZO HolidayOverlay.dmg
hdiutil verify HolidayOverlay.dmg
mkdir installed
mount="/Volumes/Holiday Overlay"
test ! -e "$mount"
hdiutil attach -readonly -nobrowse HolidayOverlay.dmg
test "$(readlink "$mount/Applications")" = /Applications
ditto "$mount/HolidayOverlay.app" installed/HolidayOverlay.app
hdiutil detach "$mount"
codesign --verify --deep --strict --all-architectures installed/HolidayOverlay.app
cmp stage/HolidayOverlay.app/Contents/MacOS/HolidayOverlay installed/HolidayOverlay.app/Contents/MacOS/HolidayOverlay
sign=("$sdk/bin/sign_update" --account HolidayOverlay-wakeupbrk)
signature=$("${sign[@]}" -p HolidayOverlay.dmg)
"${sign[@]}" --verify HolidayOverlay.dmg "$signature"
length=$(stat -f %z HolidayOverlay.dmg)
cat > appcast.xml <<XML
<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
<channel>
<title>Holiday Overlay</title>
<item>
<title>Holiday Overlay $version</title>
<sparkle:version>$build</sparkle:version>
<sparkle:shortVersionString>$version</sparkle:shortVersionString>
<sparkle:minimumSystemVersion>13.0</sparkle:minimumSystemVersion>
<enclosure url="https://github.com/wakeupbrk/HolidayOverlay/releases/download/v$version/HolidayOverlay.dmg" length="$length" type="application/octet-stream" sparkle:edSignature="$signature"/>
</item>
</channel>
</rss>
XML
"${sign[@]}" appcast.xml
"${sign[@]}" --verify appcast.xml
