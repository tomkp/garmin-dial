# Dial Face

An analog watch face for the Garmin Forerunner 165 (and 165 Music), laid
out like a chronograph: hands over three small gauges, for heart rate,
steps and the battery, with the date and VO2 max round the dial.

![Awake](screenshots/awake.png) ![Step goal reached](screenshots/goal.png) ![Always on](screenshots/always-on.png)

Awake, three quarters of the way to the day's step goal; with the goal
reached, the steps and their whole arc yellow; and always on. At the
watch's 390 by 390.

**[tomkp.github.io/garmin-dial](https://tomkp.github.io/garmin-dial/)** · **[Install it](#install-it)** · [What it shows](#what-it-shows) · [Building it yourself](#building-it-yourself)

## Install it

Dial Face is awaiting approval for Garmin's Connect IQ store. Until then,
it goes onto the watch over USB, from a computer.

**1. Download the file for your watch**

| Your watch | Download |
|---|---|
| Forerunner 165 | [DialFace-fr165.prg](https://github.com/tomkp/garmin-dial/releases/latest/download/DialFace-fr165.prg) |
| Forerunner 165 Music | [DialFace-fr165m.prg](https://github.com/tomkp/garmin-dial/releases/latest/download/DialFace-fr165m.prg) |

The Music is the model that can store songs. The model's name is on the
box, and on the watch under Settings → System → About.

**2. Plug the watch into the computer**

- **Windows:** the watch shows up in File Explorer, like a USB stick.
- **Mac:** the watch doesn't show up in Finder. Install
  [OpenMTP](https://openmtp.ganeshrvel.com) (free), open it, and the watch
  appears on the right-hand side. If OpenMTP can't see the watch, quit
  Preview and try again.

**3. Copy the file into the watch's `GARMIN/APPS` folder**

Drag the `.prg` file you downloaded into `GARMIN` → `APPS`. Then eject the
watch and unplug it.

**4. Choose it on the watch**

Hold the **UP** button → **Watch Face** → scroll to **Dial Face** and
select it.

There are no settings: the step goal, the heart rate zones and Always On
are the watch's own.

If it isn't in the list, the file is probably the one for the other
model: delete it from `GARMIN/APPS` and copy the right one. To remove Dial
Face, delete `DialFace-fr165.prg` (or `-fr165m`) from `GARMIN/APPS` the
same way you copied it.

## What it shows

| | What it shows |
|---|---|
| **Hands** | Off-white hour and minute hands, outlined in black so they stand off whatever they cross. While the watch is awake, a thin yellow seconds hand sweeps over them |
| **Marks** | A minute track round the edge, a longer mark every five minutes, and two at 12 |
| **9 o'clock** | **BPM**, heart rate: live from the wrist sensor, or the last reading in the watch's history. The red arc is how hard your heart is working, from your resting heart rate (empty) to the top of heart rate zone 5 (full) |
| **3 o'clock** | **STEPS** today. The yellow arc fills toward the day's step goal, and the count turns yellow once you've reached it |
| **6 o'clock** | **BATT %**, the battery. White; red at 15% and under; green while it charges |
| **Round the top** | The date (`SUN 4 OCT`), in grey |
| **Round the bottom** | **VO2 MAX**, the running figure from the watch's Performance Stats, in grey |

Each gauge is an arc of 270°, open at the bottom for its label, with the
reading in the middle. Colour carries the meaning: yellow is movement (the
seconds, your steps), red is your heart, and white and grey are everything
else. A reading the watch doesn't have shows as a dim `--` with an empty
arc: heart rate with the watch off your wrist, or VO2 max before the watch
has worked one out (it needs outdoor runs with heart rate).

The text is the watch's own Roboto Condensed, which the 165 can draw at any
size and round a curve (`Graphics.getVectorFont` and `drawRadialText`), so
there are no bundled fonts. The day and month are in English whatever the
watch's language.

### Always on

With **Always On** turned on in the watch's display settings, the screen
stays lit between glances. Garmin turns it off if a watch face lights more
than a tenth of the screen in this mode, or any pixel for more than three
minutes running. Moving the picture round to spread the wear doesn't work
for hands: the hour hand turns only half a degree a minute, so its pixels
would stay lit for an hour wherever the dial went.

So the always-on dial is drawn plainly in grey (the hour marks, the hands
and the date), and then a checkerboard of black pixels is laid over it,
moved a pixel across every minute. Every pixel lit one minute is black the
next, whatever's drawn, so it works for the hands and the curved date too.

## Building it yourself

You only need this to change the code. The scripts are for macOS.

### Set up Garmin's SDK (once)

```sh
brew install --cask connectiq-sdk-manager
```

Then open **SDK Manager** and:

1. sign in with a Garmin account (a free one will do);
2. under **SDKs**, download the latest Connect IQ SDK and set it as the
   current one;
3. under **Devices**, download **Forerunner 165** and **Forerunner 165
   Music**.

The SDK's compiler needs Java. If `java -version` finds none,
`brew install --cask temurin` installs one.

### Build it

```sh
git clone https://github.com/tomkp/garmin-dial.git
cd garmin-dial
scripts/build.sh           # bin/DialFace-fr165.prg, for the Forerunner 165
scripts/build.sh fr165m    # bin/DialFace-fr165m.prg, for the 165 Music
```

The first build makes `developer_key.der`, the key every build is signed
with. It's kept out of git. Keep a copy if you mean to put a build of your
own in the Connect IQ store, which only takes updates signed with the key
an app was first uploaded with.

Then copy `bin/DialFace-fr165.prg` to the watch as in [Install it](#install-it).

## Working on it

```sh
scripts/sim.sh                 # the face on the simulator
scripts/sim.sh demo            # with made-up readings, for screenshots
scripts/test.sh                # the unit tests, on the simulator
scripts/package.sh             # bin/DialFace.iq for the Connect IQ store
python3 scripts/drawables.py   # redraw the always-on mask and the launcher icon
```

The simulator has walked no steps and has no VO2 max, so `sim.sh demo`
builds in `source/Demo.mc` in place of the watch's readings. On the
simulator, Settings → Display Mode → Always-On shows the always-on dial.
`scripts/drawables.py` needs Pillow and numpy.

### How it's built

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
gauges arcs. The always-on mask is a 392 by 392 PNG of black and clear
pixels, drawn at x = -1 on even minutes and x = 0 on odd ones.

## For agents

Notes for an AI agent setting this up for someone.

- It's a Connect IQ watch face in Monkey C, for the devices `fr165`
  and `fr165m` only.
- To install without building, download `DialFace-fr165.prg` or
  `DialFace-fr165m.prg` from
  `https://github.com/tomkp/garmin-dial/releases/latest/download/` and copy
  it to `GARMIN/APPS` on the watch, which mounts over MTP (not as a disk on
  macOS).
- Building needs macOS, with Garmin's SDK Manager, an SDK and both devices
  downloaded, and Java. `scripts/build.sh [fr165|fr165m]` writes
  `bin/DialFace-<device>.prg`; `scripts/test.sh` runs the unit tests on the
  simulator; `scripts/sim.sh demo` runs it there with made-up data.
- `developer_key.der`, which `scripts/key.sh` makes on the first build,
  stays out of git.
- There are no settings.

## See also

[Dot Face](https://github.com/tomkp/garmin-dots), a dot-matrix watch face,
and [Pacer](https://github.com/tomkp/garmin-pacer), a data field for races,
both for the same watch.

## Licence

[MIT](LICENSE).
