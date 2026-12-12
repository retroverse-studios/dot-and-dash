# Dot & Dash, the town test. `make` builds it, `make run` plays it in Stella,
# `make check` runs it without a window and counts the TV lines.

ROM      := build/towntest.bin
DASM_INC := $(shell dirname $$(dirname $$(readlink -f $$(which dasm))))/machines/atari2600
CHECK    := node $(HOME)/.claude/skills/atari-2600/scripts/check.mjs

all: $(ROM)

build/town.inc: tools/make_town.py
	@mkdir -p build
	python3 tools/make_town.py build

$(ROM): src/towntest.asm build/town.inc
	dasm src/towntest.asm -Ibuild -I$(DASM_INC) -f3 -v0 -o$@ -lbuild/towntest.lst -sbuild/towntest.sym
	@size=$$(wc -c < $@); if [ $$size -ne 32768 ]; then echo "FAIL: ROM is $$size bytes, not 32768"; exit 1; fi

run: $(ROM)
	stella $(ROM)

check: $(ROM)
	$(CHECK) $(ROM) --png build/towntest.png

clean:
	rm -rf build

.PHONY: all run check clean
