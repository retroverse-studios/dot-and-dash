# Dot & Dash, the arcade game. `make` builds it, `make run` plays it in Stella,
# `make check` runs it without a window and counts the TV lines.

ROM      := build/dotdash.bin
DASM_INC := $(shell dirname $$(dirname $$(readlink -f $$(which dasm))))/machines/atari2600
CHECK    := node $(HOME)/.claude/skills/atari-2600/scripts/check.mjs

all: $(ROM)

build/rooms.inc: tools/make_rooms.py
	@mkdir -p build
	python3 tools/make_rooms.py $@

build/title.inc: tools/make_title.py
	@mkdir -p build
	python3 tools/make_title.py $@

$(ROM): src/dotdash.asm build/rooms.inc build/title.inc
	dasm src/dotdash.asm -Ibuild -I$(DASM_INC) -f3 -v0 -o$@ -lbuild/dotdash.lst -sbuild/dotdash.sym
	@size=$$(wc -c < $@); if [ $$size -ne 8192 ]; then echo "FAIL: ROM is $$size bytes, not 8192"; exit 1; fi

run: $(ROM)
	stella $(ROM)

check: $(ROM)
	$(CHECK) $(ROM) --png build/dotdash.png

clean:
	rm -rf build

.PHONY: all run check clean

# Copy the ROM to the web page's folder.
publish: $(ROM)
	cp $(ROM) ../site/dot-and-dash.bin

.PHONY: publish
