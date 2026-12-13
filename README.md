# Mac creative apps on Linux (HACKSTAGE 2026)

**Challenge:** Tools for Artists & Talents (custom). **Team:** Pear Software and Services (pearOS): Alexandru Balan (Software Developer and CEO), Catalin Enache (AI Content Creator & Researcher), Ioana Lazar (Marketing & Social Media).

> **Pe scurt (RO):** în 24 de ore am făcut să ruleze pe Linux aplicații Mac reale pentru artiști: GarageBand (pian, înregistrare, redare),
> Hype 4 (animații HTML5), QuickTime Player și Photo Booth, fără Mac. Aplicațiile sunt cele originale, nemodificate; noi am scris
> stratul care le face să ruleze. Mai jos: ce merge, ce nu, ce era făcut dinainte și ce s-a făcut aici.

Artists pick their tools; the tools should not pick their hardware. Many of the best creative apps exist only on the Mac. This project
runs them, as they are, on a Linux laptop: the Mach-O binary, the same APIs, the same file formats. Nothing here imitates an app; the
real app runs.

## The video

[`media/hackstage-2026-video.mp4`](media/hackstage-2026-video.mp4): 2 min 46 s, Romanian, original music. The team, GarageBand, Hype, Photo Booth, why Linux, the numbers.

## The pitch, slide by slide

PDF of the presentation: [hackstage-2026-presentation.pdf](hackstage-2026-presentation.pdf) (21 pages).

**[Open the slides as a scrolling gallery](https://pearos-bsd.github.io/hackstage-2026/)** (scroll sideways or use the arrow keys). The same 21 slides (the last block answers the questions the jury asked: why this, why Linux and not Windows, and the open source idea; sources in [WHY.md](docs/WHY.md)), Apple keynote style, Inter font:

<table><tr><td><img src="docs/slides/slide-01.jpg" alt="slide 1"></td><td><img src="docs/slides/slide-02.jpg" alt="slide 2"></td></tr><tr><td><img src="docs/slides/slide-03.jpg" alt="slide 3"></td><td><img src="docs/slides/slide-04.jpg" alt="slide 4"></td></tr><tr><td><img src="docs/slides/slide-05.jpg" alt="slide 5"></td><td><img src="docs/slides/slide-06.jpg" alt="slide 6"></td></tr><tr><td><img src="docs/slides/slide-07.jpg" alt="slide 7"></td><td><img src="docs/slides/slide-08.jpg" alt="slide 8"></td></tr><tr><td><img src="docs/slides/slide-09.jpg" alt="slide 9"></td><td><img src="docs/slides/slide-10.jpg" alt="slide 10"></td></tr><tr><td><img src="docs/slides/slide-11.jpg" alt="slide 11"></td><td><img src="docs/slides/slide-12.jpg" alt="slide 12"></td></tr><tr><td><img src="docs/slides/slide-13.jpg" alt="slide 13"></td><td><img src="docs/slides/slide-14.jpg" alt="slide 14"></td></tr><tr><td><img src="docs/slides/slide-15.jpg" alt="slide 15"></td><td><img src="docs/slides/slide-16.jpg" alt="slide 16"></td></tr><tr><td><img src="docs/slides/slide-17.jpg" alt="slide 17"></td><td><img src="docs/slides/slide-18.jpg" alt="slide 18"></td></tr><tr><td><img src="docs/slides/slide-19.jpg" alt="slide 19"></td><td><img src="docs/slides/slide-20.jpg" alt="slide 20"></td></tr><tr><td><img src="docs/slides/slide-21.jpg" alt="slide 21"></td></tr></table>

## What runs, in the order we built it

### 1. A launcher: drop a `.app`, it starts
![launcher](docs/screenshots/launcher/01-launcher-idle-opening-stopped.png)
`tools/launcher/reef-launcher.py`: a GTK window. Drop a Mac app on it and it runs through `reef`, with its icon, a start indicator,
a Stop button and the recent apps.

### 2. QuickTime Player: video with picture and sound
![quicktime](docs/screenshots/quicktime/qt-03-mp4-playing.png)

### 3. Tumult Hype 4: a real animation tool
Start, document window, shapes, a recorded timeline animation, export as HTML5, preview in the browser.
`tools/hype-demo.py` builds a 20 s animation by driving the real app, then opens the result. The recording is in `media/`.
![hype timeline](docs/screenshots/hype/14-animation-recorded.png)
![hype result](docs/screenshots/hype/17-exported-animation-firefox.png)

### 4. GarageBand 10.4.15: instruments, recording, playback
New project, a Classic Electric Piano track, play it from the keyboard (Musical Typing), record, play back; the timeline draws the
recorded region and the playhead. Sound was measured on the speakers' sink (the tones come out at the pitches played).
![garageband sounding](docs/screenshots/garageband/09-musical-typing-sounding.png)
![garageband recording](docs/screenshots/garageband/10-recording-musical-typing.png)
![garageband timeline](docs/screenshots/garageband/13-arrange-playback.png)
`scripts/gb-demo.sh` runs the whole thing (about 150 s); `sh demo.sh g` (`scripts/gb-quick.sh`) does it event driven: the first note comes about 20 s after launch and the run is 90-100 s; `scripts/manea.py` and `scripts/trap.py` are two original pieces we wrote for it.

### 5. Photo Booth: live camera and effects
A virtual camera shows a photo (`assets/camera-autumn-lake.jpg`, Pixabay, see `assets/NOTICE.md`); the preview is upright and mirrored as on a Mac. **15 effects work live**, shown here on that photo (left to right, top to bottom: Normal, Sepia, Black and White, Comic Book, Color Pencil, Plastic Camera, Glow, Thermal Camera, X-Ray, Twirl, Squeeze, Mirror, Light Tunnel, Fish Eye, Stretch). The grid reopens after an effect is chosen, so effects can be switched live.
![the 15 working effects](docs/screenshots/photobooth/effects-working-sheet.jpg)
Weak: Bulge, Dent. No visible effect without a face in the picture: Space Alien, Nose Twirl, Chipmunk, Lovestruck, Dizzy, Blockhead, Bug Out, Frog.
`sh demo.sh 5` opens the Effects grid, applies Comic Book, Thermal Camera and X-Ray one after another and takes a photo (`PB_EFFECTS="sepia bw" sh demo.sh 5` picks other effects).
Clip [`media/photobooth-fx.mp4`](media/photobooth-fx.mp4) (50 s, stage): Comic Book, Thermal Camera and X-Ray switched live from the Effects grid, then a photo; switching is now reliable (0 black previews in 90 headless effect choices, was 6 in 85).
![photo booth on stage](docs/screenshots/stage/photobooth-comic-book-on-stage.png)

### 6. Audio MIDI Setup and Stickies: more small Mac apps
Audio MIDI Setup shows this laptop's real sound devices (ALSA "HDA Intel PCH", 48000 Hz, 2 channels, 32-bit float), the tie between
our CoreAudio/CoreMIDI work and GarageBand. Stickies shows its note window. (Digital Color Meter and ColorSync Utility open a window
but are empty; Preview, Font Book and Grapher crash.)
![audio midi setup](docs/screenshots/stage/audio-midi-setup-on-stage.png)

### 7. Keynote, Pages, Numbers: they start
Keynote reaches the theme chooser; creating a document does not work yet.
![keynote](docs/screenshots/keynote/kn-03-theme-chooser.png)

### 8. Finale: a song, recorded live in GarageBand on Linux
![finale](docs/screenshots/garageband/stage-recording-terminal-fastfetch.png)
`media/finale-song-recreation-stage.mp4` (88 s, with sound; the slow start is sped up): GarageBand windowed over a terminal running
`fastfetch`, so it is plain to see that this is Linux. The tune is an **approximate recreation of the hook of a 5GANG song**
(about 152 BPM, F minor; the tempo, key and chords come from analysing the official audio, the melody is only an approximation by
pitch tracking), played from the keyboard and recorded in GarageBand. It is not an official recording and does not claim to be one;
it is used with the group's consent, for this event. `scripts/sos.py` writes the key sequence.

## Honest status
Works: items 1-5 above. Rough edges: GarageBand can still crash right after launch under heavy load (a race we could not reproduce again after two fixes; `gb-quick.sh` restarts the app by itself); Hype cannot Save (export works); Photo Booth's eight face effects show nothing without a documented stub (`REEF_VISION_CENTRED_FACE=1`); Keynote cannot create a document. Not working: Voice Memos (a Catalyst app,
needs UIKit), Freeform, iMovie.

## What existed before the event, and what was made at it
See [DECLARATION.md](DECLARATION.md). In short: the runtime (**reef**, our reimplementation of the Mac app loader and libraries, built on
the open-source cutefish-reef package) and the pearOS project existed before, as open source. Made during the 24 hours: the wrappers that
GarageBand, Hype 4, QuickTime Player and Photo Booth needed (loader fix for chained fixups, CoreMIDI, CoreAudio timing, AppKit drawing and
window placement, CFNetwork, WebKit DOM, Core Image, ...), the launcher, the demo scripts and the compositions.
The wrapper code lives in `github.com/pearOS-bsd/reef-src` (git tag `hackathon-baseline` marks the state at the start; everything
after it is event work). Access for the jury on request.

## Run the demos
`sh demo.sh` shows a menu: **instant** recorded clips (`a` GarageBand 44 s, `l` the long one, `b` Hype, `c` Photo Booth, `s` all in a row; they start in about a second, with sound, in `media/`) and the **live** demos (Hype, GarageBand, QuickTime, Photo Booth, launcher, terminal backdrop). It needs `reef` and the wrappers
installed and the Mac apps on the machine. **No Apple or Tumult files are in this repository**: the apps come from the user's own Mac.

## Licence
Our code: BSD-2-Clause (`LICENSE`). Third-party code keeps its licences (see `DECLARATION.md`).
