#!/bin/sh
# CabTune's tests: its parts (tests/parts.cby: notes, cents, tunings, the
# metronome's bar), and its window run by a script with no screen, with
# what it "hears" a file (CABBY_SOUND_IN: a plucked string, made as a
# tone) and no sound played (CABBY_SOUND=none):
#
#   a flat low E heard (-20 cents: tune up); an A heard in tune, its
#   string ticked; the bass's tuning chosen from the list; the metronome
#   started, its tempo tapped in, its bar made and kept.
#
#   tests/run.sh ./cabtune [where-to-put-the-pictures]
set -eu
EXE=${1:-./cabtune}
case $EXE in /*) ;; *) EXE=$PWD/$EXE ;; esac
SHOTS=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
fail() { echo "FAIL: $*"; echo "--- what it printed"; cat "$WORK/out"; exit 1; }
ok() { echo "ok   $*"; }
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }
has() { grep -qF -- "$1" "$WORK/out" || fail "$2"; }
export CABBY_LOOK="$HERE/look" CABBY_SOUND=none CABTUNE_TELL=1 LANG=C.UTF-8
export HOME="$WORK/home" XDG_CONFIG_HOME="$WORK/home/.config" XDG_DATA_HOME="$WORK/home/.local/share"
mkdir -p "$HOME"

# its parts
cabby "$HERE/parts.cby" >"$WORK/out" 2>&1 || fail "the parts ran"
has "110 Hz: A2 0" "110 Hz is A2, in tune"
has "a flat E: E2 -20" "an E 20 cents flat"
has "A at 442: A4 +16" "A set to 442 Hz: 446 Hz is 16 cents sharp"
has "keys: E2 E4 C#4 82.4 Hz" "keys' names, and the low E's pitch"
has "tunings: 15 Guitar 6" "the tunings: the guitar's six strings"
has "nearest string: 2" "150 Hz: nearest the D string"
has "tempo: Allegro Largo" "tempos' names"
has "bar: true 192044" "a bar of 4 at 120: two seconds of clicks, as a WAV file"
ok "its parts: notes, cents, tunings, the metronome's bar"

# (real time passing, for what's heard, and the script's clock, for its timers)
listen=""
for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18; do listen="$listen pause 100; wait 100;"; done

CABBY_SOUND_IN="$HERE/flat-e.wav" CABBY_GUI_SCRIPT="$listen $(shot flat-e) close" timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "it ran (exit $?)"
has "heard E2 81.5 Hz -20 cents" "a flat low E: heard, 20 cents flat"
ok "a flat low E: heard as the guitar's E string, 20 cents flat"

CABBY_SOUND_IN="$HERE/a-string.wav" CABBY_GUI_SCRIPT="$listen $(shot in-tune) close" timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "it ran (exit $?)"
has "in tune A2" "the A string: in tune"
ok "the A string: in tune"

# a room's hum, then the top E plucked (a little sharp as it's plucked),
# fading into the hum: the hum's never taken for a note (it had pinned the
# needle at the low E's flat end, and, as the string faded, the A string),
# and the top E heard in tune
long_listen="$listen $listen"
CABBY_SOUND_IN="$HERE/hum-then-e.wav" CABBY_GUI_SCRIPT="$long_listen close" timeout 90 "$EXE" >"$WORK/out" 2>&1 || fail "it ran (exit $?)"
grep -q "heard E2\|heard A2" "$WORK/out" && fail "the hum taken for a note: $(grep heard "$WORK/out" | head -3)"
has "in tune E4" "the top E: in tune, once it's settled"
ok "a room's hum not taken for a note; the string heard while it rings"

# the same, interpreted: its first moments slower, so the room's first heard
# a few milliseconds into listening (that level, of a few milliseconds' sound,
# lower than the room's, made the hum a pluck)
CABBY_SOUND_IN="$HERE/hum-then-e.wav" CABBY_GUI_SCRIPT="$long_listen close" timeout 90 cabby "$HERE/../src/cabtune.cby" >"$WORK/out" 2>&1 || fail "it ran, interpreted (exit $?)"
grep -q "heard E2\|heard A2" "$WORK/out" && fail "interpreted, the hum taken for a note: $(grep heard "$WORK/out" | head -3)"
has "in tune E4" "interpreted, the top E: in tune"
ok "the hum not taken for a note as listening begins, a few milliseconds in"

# the tuning's list (its chip, at the top left), the bass (its eighth)
CABBY_GUI_SCRIPT="wait 100; press 1 50 92; wait 50; $(shot tunings) press 1 100 500; wait 50; $(shot bass) close" timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "it ran (exit $?)"
has "tuning Bass" "the bass chosen from the list"
grep -q "^tuning 7" "$XDG_CONFIG_HOME/cabtune/settings" 2>/dev/null || grep -rq "tuning" "$XDG_CONFIG_HOME" || fail "the tuning kept"
ok "a tuning chosen from the list, and kept"

# the metronome: Tab; Space starts it; three taps half a second apart: 120
CABBY_GUI_SCRIPT="wait 100; key tab; wait 50; key space; wait 100; key t; wait 500; key t; wait 500; key t; wait 100; pause 200; $(shot metronome) key space; close" timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "it ran (exit $?)"
has "page metronome" "Tab: the metronome"
has "playing 100 4/1 click" "Space: started, at 100"
has "playing 120 4/1 click" "tapped at half a second: 120"
has "stopped" "Space again: stopped"
bar=$(ls "$XDG_DATA_HOME"/cabtune/bar-*.wav 2>/dev/null | head -1)
[ -n "$bar" ] || bar=$(find "$HOME" -name 'bar-*.wav' | head -1)
[ -n "$bar" ] || fail "its bar made, as a sound file"
ok "the metronome: started, the tempo tapped in, stopped"

# a finger drawn along the tempo's track (a phone's drag): the tempo follows
# it, its knob under the finger (from 100 at x 145, 200 to the right: well
# past 200, where a drag up or down would have moved it a few)
CABTUNE_PAGE=metronome CABBY_GUI_SCRIPT="wait 100; key space; wait 100; swipe 145 266 200 0; wait 300; key space; close" timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "it ran (exit $?)"
last=$(grep -o 'playing [0-9]*' "$WORK/out" | tail -1 | cut -d' ' -f2)
[ "${last:-0}" -gt 200 ] || fail "a finger drawn along the track: past 200 (it was ${last:-none})"
ok "a finger drawn along the tempo's track"
echo "all passed"
