# CabTune

A tuner and a metronome, in [Cabby](https://github.com/cabby-lang/cabby), for the desktop and for a phone, in the suite's look (cards apart, in Cabpatch's Cabby style). Soundcorset's tuner and metronome were its model.

```sh
cabtune
```

## The tuner

Play a note and CabTune hears it through the microphone, twenty times a second: the note, big, with its octave; its pitch in Hz; and a needle showing how far off it is, in cents (a hundredth of a semitone), flat to the left and sharp to the right. The middle of the dial is green. Held within 3 cents for half a second, the note says **In tune** and its string is ticked. Otherwise it says **Tune up** or **Tune down**. The needle moves smoothly, and holds still while what it hears is unclear (a voice, a breath, a string dying away). The last note stays on it for a moment once it's quiet.

- **The tuning**, at the top left: Chromatic (any note), or an instrument's strings. Guitar (standard, Drop D, DADGAD, Open G, Open D, half a step down), Bass (four or five strings), Ukulele, Mandolin, Violin, Viola, Cello and Banjo.
- **The strings**, along the bottom: the one being tuned lights up, and each one heard in tune is ticked. CabTune picks whichever string is nearest the note. Tap a string to tune only that one (useful when a string is far out); tap it again to go back to any string.
- **A4's pitch**, at the top right: 440 Hz to begin with, from 415 to 466 (− and +), for playing with a piano or a band tuned a little high or low.

## The metronome

- **The tempo**, big, with its Italian name (Andante, Allegro...). Set it with − and +, the track under it, the wheel, the arrow keys, or a finger drawn up or down over it. Or **Tap** it in: three taps or more, at the speed you want.
- **The beats**, a dot each, the one playing lit. The first is marked and sounds higher (click the dots to turn that off). From 1 to 12 beats to a bar.
- **Split**: each beat as it is, or in quavers, triplets or semiquavers, which sound quieter between the beats.
- **Sound**: a click, a wood block or a beep.

Its time is exact. The bar is made as a sound file and the sound library plays it round and round, so the clicks keep the sound card's time, not a timer's.

## Keys

| | |
|---|---|
| **Tab** | the tuner, or the metronome |
| **Space** | the metronome started, or stopped |
| **Up**, **Down** | a beat a minute faster, or slower (**Page Up**, **Page Down**: ten) |
| **T** | the tempo tapped in |
| **Escape** | a list closed, or the metronome stopped (a phone's Back) |

Its settings are kept in `~/.config/cabtune/settings`: the tuning, A4's pitch, the tempo, the beats, how they're split, the first marked, and the sound.

## Building it

```sh
make                # cabtune
make test           # its tests (tests/run.sh)
sudo make install   # with a .desktop file (sudo make uninstall takes it out again)
```

It needs Cabby 1.124.0 or newer (a recording's pitch to a cent or so), built with its gui and sound libraries.

### On Android

`make apk` makes `cabtune.apk`: CabTune on a phone. Android asks whether it may use the microphone the first time the tuner listens. The microphone is only on while the tuner is shown. CI builds it and runs it in Android's emulator.

## Its tests

`make test` runs `tests/run.sh`. It checks CabTune's parts (notes, cents, tunings, the metronome's bar), then runs its window with a script and no screen. What it "hears" is a file (`CABBY_SOUND_IN`): a low E 20 cents flat, and an A in tune. The script also picks the bass from the tunings, and starts the metronome with its tempo tapped in.
