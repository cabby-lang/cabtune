#!/bin/bash
# CabTune on Android, in the emulator (CI's android job): installed and
# started (the microphone allowed first, as a person would), its tuner
# shown; then Tab (the metronome) and Space (started); what it says (its
# test hook, CABTUNE_TELL) and its screen
# (as text, by Cabby's tests/android/look.py) shown in the log, and
# checked.
set -u
cd "$(dirname "$0")/.."
LOOK=${LOOK:-/opt/cabby/tests/android/look.py}
PKG=org.cabby.cabtune
APK=cabtune.apk
mkdir -p shots
adb wait-for-device
adb shell 'while [ "$(getprop sys.boot_completed)" != 1 ]; do sleep 1; done'
# (a busy emulator's "... isn't responding" dialogs, which take the taps: not shown)
adb shell settings put global hide_error_dialogs 1 2>/dev/null || true
adb install -r "$APK" || exit 1
# (the microphone allowed, as a person would when Android asks)
adb shell pm grant org.cabby.cabtune android.permission.RECORD_AUDIO || true
sleep 15
START=(-n "$PKG/org.cabby.app.CabbyActivity" -e CABTUNE_TELL 1)
for try in 1 2; do
	adb logcat -c
	adb shell am start -W "${START[@]}"
	sleep 2
	pid=$(adb shell pidof "$PKG" | tr -d '\r')
	sleep 13
	adb shell pidof "$PKG" >/dev/null && break
	echo "(not running: started again; it was process ${pid:-none})"
	[ -n "$pid" ] && adb logcat -d --pid="$pid" | grep -v glBind | tail -60
	# (what Cabby said, and any crash: by tag, as the process may be gone)
	adb logcat -d -s cabby:V AndroidRuntime:E DEBUG:V libc:V SDL:V | tail -40
	adb logcat -d -b crash | tail -40
	adb shell am force-stop "$PKG"
done
adb exec-out screencap -p > shots/android-tuner.png
# the metronome (Tab), started (Space)
adb shell am broadcast -a android.intent.action.CLOSE_SYSTEM_DIALOGS >/dev/null 2>&1
adb shell input keyevent KEYCODE_TAB
sleep 2
adb shell input keyevent KEYCODE_SPACE
sleep 3
adb exec-out screencap -p > shots/android.png
echo "--- CabTune on the screen"
python3 "$LOOK" shots/android.png || true
adb logcat -d > shots/android-logcat.txt
grep -E " cabby |$PKG| F DEBUG" shots/android-logcat.txt | grep -v "glBind\|uiautomator" | tail -40
fail=0
adb shell pidof "$PKG" >/dev/null && echo "ok: CabTune runs" || { echo "MISSING: CabTune isn't running"; fail=1; }
for want in "page metronome" "playing [0-9]+ 4/1"; do
	if grep -qE " cabby +: $want" shots/android-logcat.txt; then
		echo "ok: $want"
	else
		echo "MISSING: $want"; fail=1
	fi
done
exit $fail
