# Dial Face

An analog watch face for the Garmin Forerunner 165 (and 165 Music), laid
out like a chronograph. It shows the same readings as
[Dot Face](https://github.com/tomkp/garmin-dots) and
[Mono Face](https://github.com/tomkp/garmin-mono): the time and date, the
battery, steps, heart rate and VO2 max.

![Awake](screenshots/awake.png) ![Always on](screenshots/always-on.png)

## The dial

- **Hands:** off-white hour and minute batons, outlined in black so they
  stand off whatever they cross. While the watch is awake, a thin
  signal-yellow seconds hand sweeps over them, Braun-fashion.
- **Marks:** a minute track round the edge, a longer mark every five
  minutes, and two at 12.
- **Three gauges**, the registers of a chronograph, each a 270° arc open at
  the bottom for its label, with the reading in the middle:
  - **9 o'clock, heart rate.** The red arc is how hard your heart is
    working: how far your heart rate has risen from resting toward your
    maximum (the heart rate reserve). Resting comes from the watch's
    resting heart rate, and the maximum is the top of heart rate zone 5.
    Near nothing at rest, full in an all-out sprint.
  - **3 o'clock, steps.** The yellow arc fills toward the day's step goal.
    The count turns yellow once you've reached it.
  - **6 o'clock, battery.** White; red at 15% and under; green while it
    charges.
- **Round the dial:** the date curves across the top (`SAT 3 OCT`) and VO2
  max across the bottom, in grey.

Colour carries the meaning: yellow is movement (the seconds, your steps),
red is your heart, and white and grey are everything else. A reading the
watch doesn't have shows as a dim `--`, with an empty arc.

The text is the watch's own Roboto Condensed, which the 165 can draw at any
size and round a curve (`Graphics.getVectorFont` and `drawRadialText`), so
there are no bundled fonts. Dot Face draws its own letters and Mono Face
bundles JetBrains Mono; this is the third way.

### Always on

With **Always On** turned on in the watch's display settings, the screen
stays lit between glances. Garmin turns it off if a watch face lights more
than a tenth of the screen in this mode, or any pixel for more than three
minutes running. That rules out moving things round to spread the wear: the
hour hand turns only half a degree a minute, so its pixels would stay lit
for an hour wherever the dial went.

So the always-on dial is drawn plainly in grey (the hour marks, the hands,
the date), and then a checkerboard of black pixels is laid over it, moved a
pixel across every minute. Every pixel lit one minute is black the next,
whatever's drawn. This is Mono Face's trick done the other way round: Mono
Face splits its font into the checkerboard's two halves; here the mask goes
over the finished picture, so it works for hands and curved text too.

## Build and run

Needs Garmin's SDK Manager, signed in with a Garmin account, with an SDK and
the Forerunner 165 downloaded, and Python with Pillow and numpy to redraw
the bitmaps:

```sh
brew install --cask connectiq-sdk-manager
```

```sh
scripts/sim.sh                 # the face on the simulator
scripts/sim.sh demo            # with made-up readings, for screenshots
scripts/test.sh                # the unit tests, on the simulator
scripts/build.sh               # bin/DialFace-fr165.prg for the watch (fr165m for the Music)
scripts/package.sh             # bin/DialFace.iq for the Connect IQ store
python3 scripts/drawables.py   # redraw the always-on mask and the launcher icon
```

On the simulator, Settings → Display Mode → Always-On shows the always-on
dial.

Every build is signed with `developer_key.der`, which `scripts/key.sh` makes
the first time. It's kept out of git; keep a copy, as the Connect IQ store
only takes updates signed with the key an app was first uploaded with.

### Onto the watch

Plug the watch in. It connects over MTP, so it won't show in Finder:
[OpenMTP](https://openmtp.ganeshrvel.com) (`brew install --cask openmtp`)
copies files to it; quit Preview first if OpenMTP can't see the watch. Copy
`bin/DialFace-fr165.prg` (from `scripts/build.sh`) into the watch's
`GARMIN/Apps` folder and unplug it. Then on the watch: hold UP → **Watch
Face**, and scroll to **Dial Face**.

## How it's built

```
source/
  DialFaceView.mc  the dial, awake and always on
  Readings.mc      battery, steps, heart rate (and resting and maximum), VO2 max
  Demo.mc          made-up readings for `sim.sh demo`
  Format.mc        the date and readings, and the heart rate reserve
scripts/
  drawables.py     the always-on mask and the launcher icon
```

Everything on the dial is drawn: the hands and marks are polygons, the
gauges arcs. `Readings.mc` and `Demo.mc` come from Dot Face, with the
resting and maximum heart rates added for the heart gauge.
