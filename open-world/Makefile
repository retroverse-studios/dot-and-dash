# Dot & Dash, the open-world game. `make` builds it, `make run` plays it in Stella,
# `make check` runs it without a window and counts the TV lines.

ROM      := build/openworld.bin
DASM_INC := $(shell dirname $$(dirname $$(readlink -f $$(which dasm))))/machines/atari2600
CHECK    := node $(HOME)/.claude/skills/atari-2600/scripts/check.mjs

all: $(ROM)

build/town.inc: tools/make_town.py
	@mkdir -p build
	python3 tools/make_town.py build

$(ROM): src/openworld.asm src/ledger.asm build/town.inc
	dasm src/openworld.asm -Ibuild -Isrc -I$(DASM_INC) -f3 -v0 -o$@ -lbuild/openworld.lst -sbuild/openworld.sym
	@size=$$(wc -c < $@); if [ $$size -ne 32768 ]; then echo "FAIL: ROM is $$size bytes, not 32768"; exit 1; fi

# A test build: the job's address stands on the main road in every room, so
# a scripted drive can collect and deliver.
build/testjob.bin: src/openworld.asm src/ledger.asm build/town.inc
	dasm src/openworld.asm -Ibuild -Isrc -I$(DASM_INC) -f3 -v0 -DTESTJOB=1 -o$@ -sbuild/testjob.sym
# A test build with every room found, the most work the map has to do.
build/testfull.bin: src/openworld.asm src/ledger.asm build/town.inc
	dasm src/openworld.asm -Ibuild -Isrc -I$(DASM_INC) -f3 -v0 -DTESTFULL=1 -o$@ -sbuild/testfull.sym
# A test build with a shift of seven seconds, to reach the end of the shift.
build/testshift.bin: src/openworld.asm src/ledger.asm build/town.inc
	dasm src/openworld.asm -Ibuild -Isrc -I$(DASM_INC) -f3 -v0 -DTESTSHIFT=1 -o$@ -sbuild/testshift.sym
# A test build whose day turns every few seconds, with rain on at the start.
build/testcycle.bin: src/openworld.asm src/ledger.asm build/town.inc
	dasm src/openworld.asm -Ibuild -Isrc -I$(DASM_INC) -f3 -v0 -DTESTCYCLE=1 -o$@ -sbuild/testcycle.sym
# A test build with money for everything at the depot.
build/testrich.bin: src/openworld.asm src/ledger.asm build/town.inc
	dasm src/openworld.asm -Ibuild -Isrc -I$(DASM_INC) -f3 -v0 -DTESTRICH=1 -DTESTJOB=1 -o$@ -sbuild/testrich.sym

# Money for everything, and three shifts that beat Pronto: its permit at half price.
build/testwins.bin: src/openworld.asm src/ledger.asm build/town.inc
	dasm src/openworld.asm -Ibuild -Isrc -I$(DASM_INC) -f3 -v0 -DTESTRICH=1 -DTESTWINS=1 -DTESTJOB=1 -o$@ -sbuild/testwins.sym

# The endings: the copy book aboard, every address counted as address E, and
# Mr Finch's trust T. make build/testend.bin E=3 T=0 (3 the library, 17 Pier 3,
# 39 the station).
E ?= 3
T ?= 0
build/testend.bin: src/openworld.asm src/ledger.asm build/town.inc
	dasm src/openworld.asm -Ibuild -Isrc -I$(DASM_INC) -f3 -v0 -DTESTJOB=1 -DTESTBOOK=$(T) -DTESTEND=$(E) -o$@ -sbuild/testend.sym

# Every clue heard, so the chapel's door is open from the start.
build/testwire.bin: src/openworld.asm src/ledger.asm build/town.inc
	dasm src/openworld.asm -Ibuild -Isrc -I$(DASM_INC) -f3 -v0 -DTESTWIRE=1 -o$@ -sbuild/testwire.sym

run: $(ROM)
	stella -rc SAVEKEY $(ROM)

check: $(ROM)
	$(CHECK) $(ROM) --png build/openworld.png

clean:
	rm -rf build

# Copy the ROM to the web page's folder.
publish: $(ROM)
	cp $(ROM) ../site/open-world.bin

.PHONY: all run check clean publish
