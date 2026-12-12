# Dot & Dash, the look test. `make` builds it, `make run` plays it in Stella,
# `make check` runs it without a window and counts the TV lines.

ROM      := build/look.bin
DASM_INC := $(shell dirname $$(dirname $$(readlink -f $$(which dasm))))/machines/atari2600
CHECK    := node $(HOME)/.claude/skills/atari-2600/scripts/check.mjs

all: $(ROM)

build/rooms.inc: tools/make_rooms.py
	@mkdir -p build
	python3 tools/make_rooms.py $@

$(ROM): src/look.asm build/rooms.inc
	dasm src/look.asm -Ibuild -I$(DASM_INC) -f3 -v0 -o$@ -lbuild/look.lst -sbuild/look.sym
	@size=$$(wc -c < $@); if [ $$size -ne 8192 ]; then echo "FAIL: ROM is $$size bytes, not 8192"; exit 1; fi

run: $(ROM)
	stella $(ROM)

check: $(ROM)
	$(CHECK) $(ROM) --png build/look.png

clean:
	rm -rf build

.PHONY: all run check clean
