# Declaration (HACKSTAGE 2026, Art. 5.2)

Challenge: Tools for Artists & Talents (custom): run Mac creative apps, such as GarageBand, on Linux.

## Existed before the event (open source, our own; not counted as event work)

| what | where | licence |
|---|---|---|
| reef-src: reconstruction of the programs and libraries of the cutefish-reef package, and wrappers for Mac frameworks (CoreAudio, AppKit, CoreServices ...) | `github.com/pearOS-bsd/reef-src` (private, access for the jury on request) | BSD-3-Clause (derived from cutefish-reef, Copyright 2026 Reion Wong) |
| third-party code, unchanged | `upstream/` of reef-src, with `PROVENANCE.md` | their own licences |
| pearOS BSD, the wider project | `github.com/pearOS-bsd` | BSD-2-Clause |

Baseline: git tag `hackathon-baseline` = commit `1a239afb0b71e38d7d73fb552eec5a97476e5ef4` of reef-src, pushed on 2026-12-12
before the build period. Everything after that tag is event work (`git log hackathon-baseline..HEAD`).
GarageBand support existed partly before (it did not run end to end); the other apps below are new work.

## Made during the event (2026-12-12 to 2026-12-13)

| what | result |
|---|---|
| Reef Launcher (`tools/launcher/`): a window where a dropped `.app` is started | new tool |
| GarageBand 10.4.15: loader fix (chained-fixup bind addend, as dyld does), CoreMIDI endpoints, real-time thread demotion, a CoreAudio start that waits for the first IO cycle as on macOS, a fix in the retain/release bookkeeping of Reef's libobjc, Time Manager timer thread, AppKit drawing focus (`focusView`) so the timeline draws, `presentError:` | piano track, recording and playback work; sound measured |
| Tumult Hype 4: socket bind, CFNetwork request URLs, legacy WebView DOM, popup windows (KWin placement), the demo script `tools/hype-demo.py` | document, shapes, timeline, HTML5 export; 20 s demo animation |
| QuickTime Player: file arguments, AVFoundation fixes | plays mp4 and mov with sound |
| Photo Booth: finish-launching order, Core Image, QuartzCore, AudioToolbox, Vision, ImageKit and more, a virtual camera | live preview, 15 effects that can be switched live, photos saved; the slow effects (about one frame per second) were made parallel and fast |
| Audio MIDI Setup, Stickies, and window-only starts of Digital Color Meter and ColorSync Utility: typed operator new/delete, AudioVideoBridging, AVRouting | Audio MIDI Setup shows the real sound devices |
| Keynote / Pages / Numbers Creator Studio: StoreKit, Accounts, Dispatch, Combine, ImagePlayground, CoreText, AppIntents | start; Keynote reaches the theme chooser |
| Demo scripts and two original compositions (`scripts/manea.py`, `scripts/trap.py`) | the demo menu `demo.sh` |

Known gaps: GarageBand can still crash right after launch under heavy load (a crash in the autorelease pool of a worker thread that we could not reproduce again after the fixes above; the quick demo restarts the app by itself); Hype cannot save a document (export works); Keynote cannot create a document; Preview, Font Book and Grapher crash; the Photo Booth effects that need a face show nothing unless a documented stub is switched on.

## Third-party material

- No Apple or Tumult files are in this repository. The apps are used from the user's own Mac.
- The finale of the demo is an approximate recreation of a hook of a 5GANG song, played in GarageBand (the tempo, key and chords come
  from analysing the official audio; the audio itself is not in this repository). It is used with the group's consent, for this
  event (Art. 9.1), and will be removed on the organizer's or the group's request. `media/finale-song-recreation-stage.mp4`, `scripts/sos.py`.
- No other third-party music, voices, images or trademarks.

## AI tools used

AI coding agents (Claude Code, Anthropic), directed by the founder, were used throughout the 24 hours: reading and disassembling
the apps' behaviour, writing and testing the wrappers, the scripts, the launcher, the documentation and the compositions' key
sequences. The founder set the goals, chose what to build, tested on a real desktop and decided what to ship.

## Reused from the pearOS-bsd organization during the event

Only the DisplayServices function signatures (from that repository's README). Everything else was written during the event.
