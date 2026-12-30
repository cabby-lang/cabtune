# CabTune: a tuner and a metronome, in Cabby.
#
#   make            cabtune, compiled
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): its parts, and its window run
#                   by a script with no screen, hearing a file
#   make install    into $(PREFIX)/bin, with a .desktop file
#   make uninstall  takes them out again
#   make apk        cabtune.apk, an Android app (Cabby's android/README.md
#                   says what that needs)
#
# Needs Cabby with a recording's pitch (#178), and its gui and sound
# libraries.

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cabtune

cabtune: $(SOURCES)
	$(CABBY) -c src/cabtune.cby -o $@

apk: $(SOURCES)
	$(CABBY) -c src/cabtune.cby --android --app-name CabTune --app-id org.cabby.cabtune -o cabtune.apk

check:
	$(CABBY) --check src/cabtune.cby
	$(CABBY) --style src/cabtune.cby src/notes.cby

test: cabtune
	tests/run.sh ./cabtune

# CabTune as a Mac app (CabTune.app: its icon in Launchpad, the Dock and
# Spotlight), made by Cabby's cabby-mac-app; make install on a Mac puts it
# in /Applications (APPLICATIONS=~/Applications: your own alone)
APPLICATIONS ?= /Applications
# (beside the cabby it's built with, if that's Cabby's own folder; else installed)
CABBY_MAC_APP ?= $(if $(wildcard $(dir $(CABBY))tools/cabby-mac-app),$(dir $(CABBY))tools/cabby-mac-app,cabby-mac-app)
CabTune.app: cabtune data/cabtune.svg
	$(CABBY_MAC_APP) CabTune ./cabtune data/cabtune.svg --microphone "To hear your guitar, to tune it."

install: cabtune
	install -d $(DESTDIR)$(PREFIX)/bin $(DESTDIR)$(PREFIX)/share/applications $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps
	install -m 755 cabtune $(DESTDIR)$(PREFIX)/bin/cabtune
	install -m 644 cabtune.desktop $(DESTDIR)$(PREFIX)/share/applications/cabtune.desktop
	install -m 644 data/cabtune.svg $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabtune.svg
ifeq ($(shell uname -s),Darwin)
	@# (on a Mac: CabTune.app in Applications, opened from Launchpad and the Dock)
	@# (with a Cabby that has cabby-mac-app, 1.114 or newer: else said, and left)
	@if command -v $(CABBY_MAC_APP) > /dev/null 2>&1; then \
		$(MAKE) CabTune.app && mkdir -p $(DESTDIR)$(APPLICATIONS) && rm -rf $(DESTDIR)$(APPLICATIONS)/CabTune.app && \
		cp -R CabTune.app $(DESTDIR)$(APPLICATIONS)/CabTune.app && \
		echo "CabTune is in $(APPLICATIONS): open it from Launchpad or Spotlight (and keep it in the Dock)"; \
	else echo "No CabTune.app: this Cabby hasn't cabby-mac-app (it's in 1.114 and newer)"; fi
endif

uninstall:
	rm -rf $(DESTDIR)$(APPLICATIONS)/CabTune.app
	rm -f $(DESTDIR)$(PREFIX)/bin/cabtune $(DESTDIR)$(PREFIX)/share/applications/cabtune.desktop \
		$(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabtune.svg

.PHONY: all apk check test install uninstall clean

clean:
	rm -f cabtune cabtune.apk
	rm -rf shots CabTune.app

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabtune apk: $(CABBY_BUILT)
