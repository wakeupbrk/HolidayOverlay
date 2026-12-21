<div align="center">

<img src="Artwork/Icon.png" width="112" alt="Holiday Overlay snow globe">

# Holiday Overlay

**A little celebration on your Mac, all year round.**

<a href="https://github.com/wakeupbrk/HolidayOverlay/releases/latest/download/HolidayOverlay.dmg"><img src="screenshots/download.svg" alt="Download Holiday Overlay for Mac" width="290"></a>

macOS 13 or later · Apple silicon and Intel

**Open the download → Drag HolidayOverlay into Applications → Open it there**

Look for the **❄ snowflake** in your menu bar. Decorations start automatically.

[See all 20 themes](GALLERY.md) · [Controls](#controls) · [First launch help](#get-started)

![Santa flying over a snow-covered Dock](screenshots/christmas.png)

</div>

## Get started

<img align="right" src="screenshots/panel.png" width="230" alt="Holiday Overlay settings">

1. [Download the Mac installer](https://github.com/wakeupbrk/HolidayOverlay/releases/latest/download/HolidayOverlay.dmg) and double-click **HolidayOverlay.dmg**.
2. Drag **HolidayOverlay** onto the **Applications** folder in the window. If you're updating, quit the old copy first and choose **Replace**.
3. Open **HolidayOverlay** from Applications. Click the snowflake in the menu bar to pick a theme or leave it on **Automatic**.

**No Terminal or Xcode needed.** You can eject the disk image after copying the app.

<details>
<summary><strong>Mac blocked the first launch?</strong></summary>

This build is ad hoc signed and hasn't been notarized by Apple. If you trust this download and macOS blocks it, open **System Settings → Privacy & Security** after trying to launch the app. Find HolidayOverlay and choose **Open Anyway** if offered.

</details>

<details>
<summary><strong>Downloaded a ZIP or TAR instead?</strong></summary>

Use the [Mac disk image](https://github.com/wakeupbrk/HolidayOverlay/releases/latest/download/HolidayOverlay.dmg) above. The green Code button downloads the source code. The TAR archive is an alternative for existing users.

</details>

### Updates

**Already using version 1.3.1 or earlier?** Install this version once using the button above.

Open **❄ → Preferences → Updates**. **Notify me** checks daily and asks before installation. Choose **Automatic** to download updates and install on quit, or **Manual** to check only when you press **Check Now**.

Update checks fetch a signed feed from GitHub. Performance tracking and Sparkle system profiling are off. The app verifies update signatures before installation.

### Try it out

- Press **⌃ ⌥ ⌘ C** to hide or restore the scene.
- Choose **Send Santa** in Christmas mode for an instant flyby.
- Hit **Clear Dock** to watch the snowplow go to work.
- Turn on **Preferences → Launch at login** to start each day with the current theme.

<br clear="right">

## Inside the scenes

| Valentine’s Day | Lunar New Year |
| :---: | :---: |
| [![Lovebirds carrying an envelope](screenshots/themes/valentines.png)](GALLERY.md#a-hidden-valentine) | [![Dragon and lanterns](screenshots/themes/lunarNewYear.png)](GALLERY.md) |

**[Browse all 20 scenes →](GALLERY.md)** · Try clicking the sealed letter in the Valentine’s rose arch.

## A change of season

| 🎃 Halloween | 🌸 Spring |
| :---: | :---: |
| [![Halloween flyby](screenshots/halloween.png)](screenshots/halloween.png) | [![Spring flowers](screenshots/spring.png)](screenshots/spring.png) |

*Captured with the app’s snapshot renderer on a mock desktop. [See all 20 themes →](#themes)*

## Controls

| Action | How |
|---|---|
| Open settings | Click the snowflake |
| Turn everything on/off | **⌃⌥⌘C** anywhere, right-click the snowflake, or the switch at the top of the panel |
| Pick a holiday, or go back to the calendar | **Change theme** next to the theme name at the top of the panel |
| Show or hide one decoration | The four tiles (their names follow the theme, e.g. Snow / Lights / Tree / Santa) |
| Snow amount, wind, how often Santa flies | The sliders |
| Light colors | Warm white / Cool / Theme |
| Santa (or this theme's flyer) right now | **Send Santa** (the button is renamed per theme) |
| Clear the Dock | **Clear Dock** (sends the snowplow, or this theme's sweeper) |
| Make the Dock snow fit exactly | **Preferences → Fit snow to Dock exactly → Allow…** (optional, see Permissions) |
| Sounds (off by default) | **Preferences → Sound effects** toggle |
| Start with your Mac | **Preferences → Launch at login** toggle |
| Quit | **Quit** in the panel (⌘Q while it's open) |

Settings are saved automatically and restored on the next launch.

### Things you can click

The overlay ignores the mouse everywhere except these:

- **The tree:** its lights run a quick chase and the star bursts with sparkles.
- **Santa, while he's flying:** he says "Ho ho ho!" and drops a bonus present.
- **A present on the ground:** it pops open into confetti.

Snow also swirls away from your cursor as you move it.

## Themes

Each theme swaps every part of the scene: what falls from the sky, the light colours, the
centrepiece next to the Dock, what flies past and what it drops, what piles up on the Dock, and
the little machine that clears it. Themes cross-fade when they change.

| Theme | Falls | Centrepiece | Flies past | Automatic dates |
|---|---|---|---|---|
| 🎆 New Year | Confetti | Countdown clock | Rocket | Dec 28 – Jan 4 |
| ❄️ Winter | Snow | Snowman | Snowy owl | Filler, Dec–Feb |
| 🧧 Lunar New Year | Plum petals | Plum tree with lanterns | Dragon | A week before to two weeks after |
| 💝 Valentine's Day | Petals and hearts | Rose arch and letter | Lovebirds | Feb 7–14 |
| ☘️ St Patrick's Day | Shamrocks | Rainbow and pot of gold | Rainbow balloon | Mar 10–17 |
| 🎨 Holi | Colour powder | Colour bowls | Pinwheel | 5 days before to the day after |
| 🐣 Easter | Petals | Egg tree | Bunny balloon | Two weeks before to Easter Monday |
| 🌷 Spring | Blossom | Tulips | Bluebird | Filler, Mar–May |
| ☀️ Summer | Dandelion seeds | Beach umbrella and sandcastle | Koi kite | Filler, Jun–Aug |
| 🥮 Mid-Autumn | Leaves | Moon and mooncakes | Moon rabbit | 5 days before to 2 after |
| 🍁 Autumn | Leaves | Autumn tree | Crow | Filler, Sep–Nov |
| 🎃 Halloween | Embers and bats | Jack-o'-lanterns and cat | Witch | Oct 17–31 |
| 🪔 Diwali | Sparks | Lamp and rangoli | Flying diya | 6 days before to the day after |
| 🦃 Thanksgiving | Leaves | Cornucopia | Geese | The week before to 3 days after (US) |
| 🕎 Hanukkah | Snow | Menorah | Dreidel | The eve, then all eight nights |
| 🎄 Christmas | Snow | Tree with gifts | Santa's sleigh | Dec 1–27 |
| 🌙 Ramadan & Eid | Stars | Lanterns and crescent | Crescent lantern | Ramadan, Eid al-Fitr, Eid al-Adha |
| 🌱 Nowruz | Blossoms | Sabzeh and goldfish | Dove | Mar 16 – Apr 2 |
| 💀 Día de Muertos | Marigold petals | Marigold altar | Monarch butterfly | Oct 28 – Nov 2 |
| 💦 Songkran | Water drops | Water bowl | Rain cloud | Apr 10–16 |

**Automatic** (the default) shows whatever the calendar says today. When holidays overlap, the
shorter one wins, so the day itself always gets its own theme (Halloween beats Autumn, Christmas
Eve and Day beat Hanukkah if they coincide). Days with no holiday get the season: Winter, Spring,
Summer or Autumn. The panel shows what comes next and when.

The last four in the table are **opt-in**: they're in the picker, but Automatic only uses them if
you tick them under **Change theme → Include in Automatic**.

**Picking a theme** in **Change theme** pins it until you choose **Automatic** again.

How the dates are worked out: Easter by the usual computus; Lunar New Year and Mid-Autumn from
the Chinese calendar; Hanukkah from the Hebrew calendar; Ramadan and the Eids from the Umm al-Qura
Islamic calendar, which can differ by a day from local moon sightings. Holi and Diwali come from a
built-in table for 2025–2036; outside those years they fall back to the season.

## Behaviour

- **Snow on the Dock builds up** while it snows: it's full after about 7 minutes at the default snow
  amount, or about 4 at "Blizzard". When it's full, or every 10–15 minutes once there's a decent
  layer, a little snowplow (with a snowman driving) comes along the Dock. It pushes the snow off the
  end in a spray and leaves a light dusting behind. **Clear Dock** sends it right away.
- **Dock magnification** lifts the drift around the pointer and lowers it again when you leave. The curve uses your Dock icon sizes and works across all themes without additional permissions.
- **The drift follows the Dock** as it grows and shrinks with your open apps, sliding to the new
  length. The tree moves with it.

- **Full-screen apps:** the decorations hide while a full-screen app (a video, a game) is in
  front, and come back on your normal desktop.
- **Multiple displays:** each display gets snow and lights. The tree, the Dock drift and Santa
  appear on the display with the Dock. Plugging displays in or out, changing resolution, and
  moving or resizing the Dock are handled automatically.
- **Dock on the left or right:** the drift is hidden and the tree moves to the bottom-right corner.
- **Turning it off:** everything fades out and rendering stops completely (0% CPU). Rendering also
  pauses while the display sleeps or the screen is locked.

## Permissions

None are needed:

- The hotkey uses Carbon's `RegisterEventHotKey`, which needs no Accessibility or Input
  Monitoring permission.
- The Dock's position is read from the screen layout and the Dock's own preferences. Its length
  is estimated from how many icons it has (calibrated to a real Dock). Minimised windows in the
  Dock can't be counted this way.
- **Optional:** **Fit snow to Dock exactly → Allow…** asks macOS for Accessibility access. With it,
  the app reads the Dock's exact size, including minimised windows. Nothing else uses it. Because
  `build.sh` signs the app ad hoc, macOS treats each rebuild as a new app, so you'd need to allow
  it again after rebuilding.
- Full-screen detection uses the system window list, which needs no permission.
- **Launch at login** uses `SMAppService`. macOS may show a "Login item added" notification,
  and you can manage the item in System Settings → General → Login Items.

## Performance

<img align="right" src="screenshots/preferences.png" width="235" alt="Motion and startup preferences">

Choose **Preferences → Motion**. Adaptive is the default.

| Mode | Calm | Action |
|---|---:|---:|
| Eco | 15 fps | 30 fps |
| Adaptive | 20 fps | 60 fps |
| Smooth | 30 fps | 60 fps |

Adaptive follows Eco targets while macOS Low Power Mode is on. These are requested frame rates. The display and system load affect actual delivery.

Flights, sweeps, clicks and stirring nearby particles can raise the frame rate. The string lights twinkle independently using Core Animation. Dock polling skips work when the screen sleeps or the session locks.

<br clear="right">

### Measuring rendering cost

Run the snapshot tool with `--fps 15`, `20`, `30` or `60` to compare a fixed scene at different simulated rates. The tool reports Metal command-buffer time after warmup. It excludes window compositing, the light strip and CPU work. Use `--clean` to hide the mock windows.

## Build and run

Local development builds omit the updater. See [release packaging](RELEASING.md) for the Sparkle build. You need macOS 13 or later and Xcode (or the Command Line Tools) with Swift 5.9 or later.

```bash
./build.sh        # builds a release binary and bundles build/HolidayOverlay.app
./run.sh          # launches it (builds first if needed; --rebuild forces a fresh build)
```

The app has no Dock icon. Look for the **snowflake in the menu bar**.

## Project layout

```
Sources/HolidayOverlay/
  main.swift            app entry, AppDelegate
  OverlayManager.swift  one overlay per display: show/hide, sleep/lock, full-screen, Dock polling
  HolidayScene.swift    the SpriteKit scene: frame loop, cursor, click-through hit testing, clicks
  Snow.swift            parallax snow with cursor swirl
  Studio.swift          seasonal illustrations, pendants and sweeper bodies
  FlightArt.swift       flyer frames and theme assembly
  Celebration.swift     motion profiles and Valentine reveal
  ThemePreview.swift    compact gallery compositions
  Lights.swift          Core Animation string lights
  Theme.swift           ThemeID and the pieces a theme is made of
  ThemeDefs.swift       the 20 themes: names, colours, particles, flyers, drift, sweeper
  ThemeCalendar.swift   which theme is on for a date, and what's next
  ArtKit.swift          shared drawing helpers, particles and dropped items
  ArtCenterpieces.swift each theme's centrepiece
  ArtFlyers.swift       flyers, sweepers and Dock drift textures
  Tree.swift            the centrepiece node: lights, topper, things around its base
  DockSnow.swift        the Dock drift (build-up, resizing) and the sweeper
  Santa.swift           Santa's sleigh, the generic flyer, flight path, dropped items
  Effects.swift         sparkle trail and bursts, confetti, snow puffs, speech bubble
  Textures.swift        all the art, drawn with Core Graphics
  DockGeometry.swift    finds the Dock without permissions
  HotKey.swift          global ⌃⌥⌘C via Carbon
  MenuBar.swift         status item and SwiftUI control panel
  Sound.swift           synthesized sleigh bells and pop
  Settings.swift        UserDefaults-backed settings
  Snapshot.swift        developer tools (see below)
```

### Developer tools

These are useful when screen capture isn't available:

```bash
# Render the scene offscreen over a mock desktop to a PNG
.build/release/HolidayOverlay --snapshot out.png --seconds 5 --santa 0.5
# ...with a full Dock drift and the plow mid-sweep
.build/release/HolidayOverlay --snapshot plow.png --seconds 6 --dock-depth 1 --plow 0.5
# ...in a given theme (ids: christmas, winter, newYear, lunarNewYear, valentines, stPatricks, holi,
#    easter, spring, summer, midAutumn, autumn, halloween, diwali, thanksgiving, hanukkah,
#    ramadanEid, nowruz, diaDeMuertos, songkran), stopping when the flyer reaches x = 860
.build/release/HolidayOverlay --snapshot h.png --theme halloween --seconds 30 --santa 0.2 --flyer-x 860
# Make a compact theme preview
.build/release/HolidayOverlay --snapshot scene.png --theme valentines --showcase --seconds 0.2
# Render the control panel's layout
.build/release/HolidayOverlay --panel-snapshot panel.png
# List which theme Automatic picks on each day of a year (all opt-ins on)
.build/release/HolidayOverlay --calendar 2027
# Print the frame rate every 5 seconds
HOLIDAY_DEBUG=1 build/HolidayOverlay.app/Contents/MacOS/HolidayOverlay
```

### Dock magnification checks

On macOS, run these commands from the project root to test the rise and return of the drift with simulated Dock settings.

```bash
mkdir -p build
swiftc $(find Sources/HolidayOverlay -name '*.swift' ! -name main.swift ! -name '._*') Tests/DockProfile/main.swift -o build/check-dock
./build/check-dock
```
