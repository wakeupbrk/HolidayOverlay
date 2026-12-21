# Publishing a Mac release

Use a fresh APFS working directory for each build. The framework contains symbolic links. Keep the Sparkle signing key in the publisher’s Keychain. Never commit or distribute private keys.

1. Increment the marketing version and integer build in build.sh.
2. Download [Sparkle 2.11.0](https://github.com/sparkle-project/Sparkle/releases/download/2.11.0/Sparkle-2.11.0.tar.xz). Verify SHA-256 `34940e60a4f8a0b1c3bcbb8a6ecc15a0708b55d0b667e9a3bfc732df354bb89e`. Extract the distribution into `$work/sdk`. The release app includes the framework license.
3. Set `work` to the absolute APFS working directory and run the following from the repository root.

```bash
set -e
for arch in arm64 x86_64; do
  swiftc -whole-module-optimization -O -target "$arch-apple-macos13.0" \
    -F "$work/sdk" -framework Sparkle -Xlinker -rpath -Xlinker @executable_path/../Frameworks \
    Sources/HolidayOverlay/*.swift -o "$work/$arch"
done
python3 -m pip install --target "$work/tools" dmgbuild==2.0.0
PYTHONPATH="$work/tools" bash package-release.sh "$work"
```

4. Test the copied app, then upload HolidayOverlay.dmg and HolidayOverlay.tar from the release directory to the matching GitHub release. Keep the DMG name stable for the download button.
5. Publish the matching signed appcast.xml byte-for-byte at the repository root on main. Check the public feed and download. Never replace an existing signed release asset with different bytes.

The signing account is HolidayOverlay-wakeupbrk. Forks should use their own key, account, feed, bundle identifier and download URLs. See [Sparkle’s documentation](https://sparkle-project.org/documentation/).

Run `bash Artwork/render.sh` to regenerate the app icon and Retina installer background after editing Draw.swift. Use the release directory printed by the packaging script.
