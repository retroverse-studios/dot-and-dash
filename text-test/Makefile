# Dot & Dash, the text-line test. `make` builds it, `make run` plays it in Stella,
# `make check` runs it without a window and counts the TV lines.

ROM      := build/texttest.bin
DASM_INC := $(shell dirname $$(dirname $$(readlink -f $$(which dasm))))/machines/atari2600
CHECK    := node $(HOME)/.claude/skills/atari-2600/scripts/check.mjs

all: $(ROM)

build/rooms.inc: tools/make_rooms.py
	@mkdir -p build
	python3 tools/make_rooms.py $@

build/title.inc: tools/make_title.py
	@mkdir -p build
	python3 tools/make_title.py $@

build/text.inc: tools/make_text.py
	@mkdir -p build
	python3 tools/make_text.py $@

$(ROM): src/texttest.asm build/rooms.inc build/title.inc build/text.inc
	dasm src/texttest.asm -Ibuild -I$(DASM_INC) -f3 -v0 -o$@ -lbuild/texttest.lst -sbuild/texttest.sym
	@size=$$(wc -c < $@); if [ $$size -ne 8192 ]; then echo "FAIL: ROM is $$size bytes, not 8192"; exit 1; fi

run: $(ROM)
	stella $(ROM)

check: $(ROM)
	$(CHECK) $(ROM) --png build/texttest.png

clean:
	rm -rf build

.PHONY: all run check clean
