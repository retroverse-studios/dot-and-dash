#!/usr/bin/env python3
"""Turn the room drawings below into playfield and colour tables.

Each room is drawn as its left half: 20 blocks across, 24 rows down.
'#' is building, '.' is road. The 2600 mirrors the left half to make the
right half. A row is 8 TV lines tall and a block is 4 dots wide.

The test town is 2 rooms by 2: rooms 0 and 1 along the bottom, 2 and 3
along the top. The van stops at the town's outer edges. The check below
still treats the town as wrapping round, which asks a little more of the
drawings than the game needs.

Usage: make_rooms.py build/rooms.inc   (it writes build/lists.inc too)
"""
import sys

ROWS, COLS, STEPS = 24, 20, 4          # 4 two-line steps to a row

# Each room: its drawing, then (first row, hue) colour bands. The hue is the
# high digit of a 2600 colour: 4 red, 5 pink, 6 purple, 8 blue, A cyan,
# C green, 2 orange, 1 yellow.
#
# The drawing gives the streets. The tool then cuts the big blocks into
# buildings: each band is a row of buildings a few blocks wide with an alley
# one block wide between them, and a gap two TV lines tall above it. The van
# cannot fit down either. Bands take turns at three kinds of roof.
ROOMS = [
    ("""
##################..
##################..
#######....#######..
#######....#######..
#######.............
#######.............
#######.............
#######....#######..
#######....#######..
#######....#######..
....................
....................
....................
....................
##################..
##################..
#####...............
#####...............
#####...............
#####....#########..
#####....#########..
#####....#########..
##################..
##################..
""", [(0, 0x5), (4, 0xA), (7, 0x8), (14, 0x2), (19, 0xC)]),
    ("""
########....########
########....########
########....########
########....########
########............
########............
########............
########....########
########....########
########....########
....................
....................
....................
....................
########....########
########....########
########....########
###.................
###.................
###.................
########....########
########....########
########....########
########....########
""", [(0, 0x6), (4, 0x4), (7, 0x1), (14, 0xA), (20, 0x5)]),
    ("""
##################..
##################..
###.................
###.................
###.................
###...####...###....
###...####...###....
###.................
###.................
###.................
....................
....................
....................
....................
########....######..
########....######..
########....######..
###.........######..
###.........######..
###.........######..
###...############..
###...############..
##################..
##################..
""", [(0, 0xC), (5, 0x1), (7, 0xB), (14, 0x4), (20, 0x8)]),
    ("""
########....########
########....########
########....########
###.................
###.................
###.................
########....###....#
########....###....#
########....###....#
########....###....#
....................
....................
....................
....................
########....########
########....########
########....########
###.................
###.................
###.................
########....########
########....########
########....########
########....########
""", [(0, 0x8), (3, 0x2), (6, 0x5), (14, 0x6), (17, 0xC), (20, 0xA)]),
]

# Brightness of the four steps of a row, top to bottom. The bright top line
# of every row reads as a lit edge or a row of windows.
# Three kinds of roof: lit floors, a flat roof with a bright rim, and stripes.
NIGHT = [[0xC, 0x6, 0x4, 0x2], [0x6, 0x6, 0x6, 0x6], [0xA, 0x4, 0xA, 0x4]]
DAY = [[0xE, 0xA, 0xA, 0x8], [0xC, 0xC, 0xC, 0xC], [0xE, 0xA, 0xE, 0xA]]
RIM_NIGHT, RIM_DAY = 0xE, 0xE
WIDTHS = [3, 4, 2, 5, 3]                # building widths, by band


def alleys(rows, bands):
    """Cut one-block alleys into each band. Never beside a street, so a
    street keeps its width, and never at the two ends of the half row."""
    out = []
    for r, row in enumerate(rows):
        b = max(i for i, (first, _) in enumerate(bands) if first <= r)
        w = WIDTHS[(b + bands[b][1]) % len(WIDTHS)]
        cells = list(row)
        for c in range(1, COLS - 1):
            if (c + b) % (w + 1) == w and row[c - 1] == row[c] == row[c + 1] == "#":
                cells[c] = "."
        out.append("".join(cells))
    return out


# The map: each room is a block. Held fire shows it.
MAP = """
....................
..################..
..################..
..################..
..################..
..################..
..################..
..################..
..################..
..################..
..################..
....................
....................
..################..
..################..
..################..
..################..
..################..
..################..
..################..
..################..
..################..
..################..
....................
"""


TRIM = 2                               # the text test leaves out two rows top and bottom


def parse(text):
    rows = [r for r in text.strip().splitlines()]
    assert len(rows) == ROWS, f"{len(rows)} rows, not {ROWS}"
    for r in rows:
        assert len(r) == COLS and set(r) <= set("#."), repr(r)
    return rows


def pf_bytes(row):
    b = [c == "#" for c in row]
    pf0 = sum(b[i] << (4 + i) for i in range(4))
    pf1 = sum(b[4 + i] << (7 - i) for i in range(8))
    pf2 = sum(b[12 + i] << i for i in range(8))
    return pf0, pf1, pf2


def full(row):
    return row + row[::-1]


def check(rooms):
    """A road that leaves one room must arrive on road in the next."""
    n = len(rooms)
    for i, rows in enumerate(rooms):
        up = rooms[i ^ 2]
        side = rooms[i ^ 1]
        assert full(rows[0]) == full(up[-1]), f"room {i}: top does not match the bottom of room {i ^ 2}"
        # The game draws rows TRIM to ROWS-1-TRIM, so those are the rows the
        # van crosses between. They must match too, or a lane that runs off
        # the top of one room puts the van inside a building in the next.
        assert full(rows[TRIM]) == full(up[ROWS - 1 - TRIM]), \
            f"room {i}: top drawn row does not match the bottom drawn row of room {i ^ 2}"
        for r in range(ROWS):
            assert rows[r][0] == side[r][0], f"room {i}, row {r}: side edge does not match room {i ^ 1}"


def table(name, values):
    out = [name]
    for i in range(0, len(values), 16):
        out.append("        .byte " + ",".join(f"${v:02X}" for v in values[i:i + 16]))
    return out


def main(path):
    rooms = [parse(t) for t, _ in ROOMS]
    # The drawings were made for a taller picture. The rows now at the
    # picture's edge take the edge rows' buildings, so no side lane runs off
    # the top or bottom.
    for rows in rooms:
        rows[TRIM] = rows[0]
        rows[ROWS - 1 - TRIM] = rows[ROWS - 1]
    check(rooms)
    out = ["; Made by tools/make_rooms.py. Do not edit."]
    names = ["Pf0", "Pf1", "Pf2", "ColN", "ColD"]
    count = 0
    for i, (rows, (_, bands)) in enumerate(zip(rooms, ROOMS)):
        hue, band = [], []
        for r in range(ROWS):
            hue.append([h for first, h in bands if first <= r][-1])
            band.append(max(b for b, (first, _) in enumerate(bands) if first <= r))
        starts = {first for first, _ in bands}
        ends = {first - 1 for first, _ in bands} | {ROWS - 1}
        rows = alleys(rows, bands)
        tabs = {n: [] for n in names}
        # Index 95 is the top two TV lines, index 0 the bottom two.
        for y in range(ROWS * STEPS):
            line = ROWS * STEPS - 1 - y
            r, step = divmod(line, STEPS)
            p0, p1, p2 = pf_bytes(rows[r])
            night, day = NIGHT[band[r] % 3][step], DAY[band[r] % 3][step]
            if step == 0 and r in starts and r > 0:
                p0 = p1 = p2 = 0                  # the gap above a band
            if (step == 1 and r in starts) or (step == STEPS - 1 and r in ends):
                night, day = RIM_NIGHT, RIM_DAY   # a bright rim round a band
            tabs["Pf0"].append(p0)
            tabs["Pf1"].append(p1)
            tabs["Pf2"].append(p2)
            tabs["ColN"].append(hue[r] << 4 | night)
            tabs["ColD"].append(hue[r] << 4 | day)
        for n in names:
            if count % 2 == 0:
                out.append("        align 256")   # no table crosses a page
            count += 1
            out += table(f"R{i}{n}", tabs[n])
    # The map is a fifth room: dim blue blocks, the same by night and day.
    rows = parse(MAP)
    tabs = {n: [] for n in names}
    for y in range(ROWS * STEPS):
        r, step = divmod(ROWS * STEPS - 1 - y, STEPS)
        for n, v in zip(names, pf_bytes(rows[r])):
            tabs[n].append(v)
        tabs["ColN"].append(0x84)
    for n in names[:4]:
        if count % 2 == 0:
            out.append("        align 256")
        count += 1
        out += table(f"R{len(rooms)}{n}", tabs[n])
    out.append(f"R{len(rooms)}ColD = R{len(rooms)}ColN")
    rooms.append(rows)
    # The lists of where the tables are go in a file of their own, because
    # the rules that read them live in the cartridge's other half.
    lists = ["; Made by tools/make_rooms.py. Do not edit."]
    for n in names:
        lists.append(f"{n}Lo  .byte " + ",".join(f"<R{i}{n}" for i in range(len(rooms))))
        lists.append(f"{n}Hi  .byte " + ",".join(f">R{i}{n}" for i in range(len(rooms))))
    open(path.replace("rooms.inc", "lists.inc"), "w").write("\n".join(lists) + "\n")
    open(path, "w").write("\n".join(out) + "\n")


if __name__ == "__main__":
    main(sys.argv[1])
