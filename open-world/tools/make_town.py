#!/usr/bin/env python3
"""Build a town of 60 rooms, 10 across and 6 down, from a few drawings.

A room is drawn as its left half, 20 blocks across; the 2600 mirrors it.
'#' is building, '.' is road. A room is 20 rows of 8 TV lines:

    rows 0-7    a top half, drawn below
    rows 8-11   the main road, open from side to side in every room
    rows 12-19  a bottom half, drawn below

A half ends at the room's top or bottom edge in one of three ways: C, a road
up the middle; D, two roads a third of the way in; X, no road. Two rooms, one
above the other, meet with the same kind of edge, so every road that leaves
a room arrives on road. The top and bottom rows of the town have X edges
there. At the sides the main road runs off the screen and the game stops
the van: the city limits.

The town is in four districts of 15 rooms, each with its own colours.

A room is kept as 60 bytes: three playfield bytes for each row. The game
copies them into the cartridge's extra memory when the van enters.

Usage: make_town.py BUILD_DIR   (writes town.inc, colours.inc, lists.inc,
text.inc there, and town.png beside this tool's folder)
"""
import os
import sys

COLS, HALF, ROWS, STEPS = 20, 8, 20, 4
ACROSS, DOWN = 10, 6
TOWN_AT = 0xF100                       # where the rooms start in their bank
SEED = 2600

EDGE = {"C": "#" * 18 + "..", "D": "########....########", "X": "#" * 20}

# Top halves, top row first. Row 0 is the edge.
TOPS = {
    "C": ["""
##################..
#######....#######..
#######.............
#######.............
#######.............
#######....#######..
#######....#######..
#######....#######..
""", """
##################..
###.................
###.................
###.................
#.#...#.##...###....
#.#...#.##...###....
###.................
###.................
""", """
##################..
######......######..
####................
####................
####................
######......######..
######......######..
######......######..
""", """
##################..
##################..
###.................
###.................
###.................
###...####...####...
##################..
##################..
"""],
    "D": ["""
########....########
########....########
########............
########............
########............
########....########
########....########
########....########
""", """
########....########
###.................
###.................
###.................
######.#....###....#
######.#....###....#
######.#....###....#
######.#....###....#
""", """
########....########
########....########
####................
####................
####................
######......########
########....########
########....########
""", """
########....########
###.........########
###.........########
###.........########
###...##....########
###...##....########
########....########
########....########
"""],
}

# Bottom halves, top row first. Row 7 is the edge.
BOTTOMS = {
    "C": ["""
##################..
##################..
#####...............
#####...............
#####...............
#####....#########..
#####....#########..
##################..
""", """
########....######..
########....######..
########....######..
###.........######..
###.........######..
###.........######..
#.#...############..
##################..
""", """
######......######..
######......######..
####................
####................
####................
####..########......
##################..
##################..
""", """
##################..
##..................
##..................
##..................
##...####....####...
##...####....####...
##################..
##################..
"""],
    "D": ["""
########....########
########....########
########....########
###.................
###.................
###.................
########....########
########....########
""", """
########....########
########....########
########....########
###.................
###.................
###.................
######.#....########
########....########
""", """
########....########
###..............###
###..............###
###..............###
###..####....####..#
###..####....####..#
########....########
########....########
""", """
########....########
########....########
#####...............
#####...............
#####...............
########....########
########....########
########....########
"""],
}

# The districts: a name of 12 letters at most, and (first row, hue) bands.
# The hue is the high digit of a 2600 colour.
DISTRICTS = [
    ("OLD TOWN", [(0, 0x5), (3, 0xA), (5, 0x8), (12, 0x2), (15, 0xC), (18, 0x4)]),
    ("THE DOCKS", [(0, 0x8), (2, 0xA), (5, 0x9), (12, 0x7), (16, 0xB)]),
    ("THE WORKS", [(0, 0x2), (4, 0x3), (12, 0x1), (16, 0xF)]),
    ("THE HEIGHTS", [(0, 0x6), (3, 0xC), (6, 0x5), (12, 0xD), (14, 0x6), (17, 0xC)]),
]
START = (2, 1)                         # the depot's room: across, down

NIGHT = [[0xC, 0x6, 0x4, 0x2], [0x6, 0x6, 0x6, 0x6], [0xA, 0x4, 0xA, 0x4]]
DAY = [[0xE, 0xA, 0xA, 0x8], [0xC, 0xC, 0xC, 0xC], [0xE, 0xA, 0xE, 0xA]]
MORNING = [[0xC, 0x8, 0x8, 0x6], [0xA, 0xA, 0xA, 0xA], [0xC, 0x8, 0xC, 0x8]]
DUSK = [[0xE, 0x8, 0x6, 0x4], [0x8, 0x8, 0x8, 0x8], [0xC, 0x6, 0xC, 0x6]]
# The four parts of a shift: each has its buildings' brightness and the
# colour of the road. Morning's road is a dark grey, dusk's a dark amber.
TIMES = [(MORNING, 0x02), (DAY, 0x04), (DUSK, 0x20), (NIGHT, 0x00)]
RIM = 0xE
DAY_ROAD = 0x04
WIDTHS = [3, 4, 2, 5, 3]


def parse(text, kind, top):
    rows = text.strip().splitlines()
    assert len(rows) == HALF, f"{len(rows)} rows, not {HALF}: {text}"
    for r in rows:
        assert len(r) == COLS and set(r) <= set("#."), repr(r)
        assert r[0] == "#", f"a half is open at the side: {r}"
    edge = rows[0] if top else rows[-1]
    assert edge == EDGE[kind], f"edge {edge} is not a {kind} edge"
    return rows


def closed(rows, top):
    """The same half with no road out: for the town's top and bottom rows."""
    rows = list(rows)
    rows[0 if top else -1] = EDGE["X"]
    return rows


def rnd(*key):
    """A fixed number from a key, so the town is the same every build."""
    h = SEED
    for k in key:
        h = (h * 1103515245 + 12345 + k * 7919) & 0x7FFFFFFF
        h ^= h >> 13
    return h


def district(x, y):
    return (2 if y >= DOWN // 2 else 0) + (1 if x >= ACROSS // 2 else 0)


def alleys(rows, bands):
    """Cut one-block alleys into each band. Never beside a street."""
    out = []
    for r, row in enumerate(rows):
        b = max(i for i, (first, _) in enumerate(bands) if first <= r)
        w = WIDTHS[(b + bands[b][1]) % len(WIDTHS)]
        cells = list(row)
        if not 8 <= r <= 11:
            for c in range(1, COLS - 1):
                if (c + b) % (w + 1) == w and row[c - 1] == row[c] == row[c + 1] == "#":
                    cells[c] = "."
        out.append("".join(cells))
    return out


def pf_bytes(row):
    b = [c == "#" for c in row]
    pf0 = sum(b[i] << (4 + i) for i in range(4))
    pf1 = sum(b[4 + i] << (7 - i) for i in range(8))
    pf2 = sum(b[12 + i] << i for i in range(8))
    return pf0, pf1, pf2


def reaches_road(rows, top):
    """Can the half's edge road be driven to from the main road? A van needs
    two blocks' width; this asks only for touching road squares."""
    grid = [r + r[::-1] for r in rows]
    start_row, goal_row = (HALF - 1, 0) if top else (0, HALF - 1)
    seen = {(start_row, c) for c in range(2 * COLS) if grid[start_row][c] == "."}
    todo = list(seen)
    while todo:
        r, c = todo.pop()
        for rr, cc in ((r + 1, c), (r - 1, c), (r, c + 1), (r, c - 1)):
            if 0 <= rr < HALF and 0 <= cc < 2 * COLS and grid[rr][cc] == "." and (rr, cc) not in seen:
                seen.add((rr, cc))
                todo.append((rr, cc))
    goal = [c for c in range(2 * COLS) if grid[goal_row][c] == "."]
    return all((goal_row, c) in seen for c in goal)


def build():
    tops = {k: [parse(t, k, True) for t in v] for k, v in TOPS.items()}
    bottoms = {k: [parse(t, k, False) for t in v] for k, v in BOTTOMS.items()}
    for k in "CD":
        for h in tops[k]:
            assert reaches_road(h, True), f"a {k} top's road does not reach the main road"
        for h in bottoms[k]:
            assert reaches_road(h, False), f"a {k} bottom's road does not reach the main road"

    # The kind of edge between each room and the one below it.
    edge = {}
    for x in range(ACROSS):
        edge[(x, -1)] = edge[(x, DOWN - 1)] = "X"
        for y in range(DOWN - 1):
            n = rnd(x, y, 1) % 100
            edge[(x, y)] = "C" if n < 45 else "D" if n < 80 else "X"
    for y in range(DOWN - 1):
        links = [x for x in range(ACROSS) if edge[(x, y)] != "X"]
        assert len(links) >= 4, f"only {len(links)} roads between rows {y} and {y + 1}"

    rooms = []
    for y in range(DOWN):
        for x in range(ACROSS):
            up, down = edge[(x, y - 1)], edge[(x, y)]
            if up == "X":
                kind = "CD"[rnd(x, y, 2) % 2]
                pool = tops[kind]
                top = closed(pool[rnd(x, y, 3) % len(pool)], True)
            else:
                pool = tops[up]
                top = pool[rnd(x, y, 3) % len(pool)]
            if down == "X":
                kind = "CD"[rnd(x, y, 4) % 2]
                pool = bottoms[kind]
                bottom = closed(pool[rnd(x, y, 5) % len(pool)], False)
            else:
                pool = bottoms[down]
                bottom = pool[rnd(x, y, 5) % len(pool)]
            rows = top + ["." * COLS] * 4 + bottom
            assert len(rows) == ROWS
            rooms.append(rows)

    # Every road that leaves a room arrives on road in the room below.
    for y in range(DOWN - 1):
        for x in range(ACROSS):
            a, b = rooms[y * ACROSS + x], rooms[(y + 1) * ACROSS + x]
            assert a[-1] == b[0], f"rooms {x},{y} and {x},{y + 1} do not meet"
    for x in range(ACROSS):
        assert rooms[x][0] == EDGE["X"] and rooms[(DOWN - 1) * ACROSS + x][-1] == EDGE["X"]
    return rooms


def colour_tables(bands):
    """Colours for the 96 steps the game counts, for each part of the shift:
    index 95 is the top. The town's 20 rows are steps 87 down to 8."""
    out = []
    starts = {first for first, _ in bands}
    ends = {first - 1 for first, _ in bands} | {ROWS - 1}
    for lums, road in TIMES:
        cols = []
        for y in range(96):
            row, step = divmod(95 - y, STEPS)
            r = row - 2
            if not 0 <= r < ROWS:
                cols.append(0)
                continue
            b = max(i for i, (first, _) in enumerate(bands) if first <= r)
            hue = bands[b][1]
            c = hue << 4 | lums[b % 3][step]
            if (step == 1 and r in starts) or (step == STEPS - 1 and r in ends):
                c = hue << 4 | RIM                 # a bright rim round a band
            if step == 0 and r in starts and r > 0:
                c = road                           # a gap above a band, the road's colour
            cols.append(c)
        out.append(cols)
    return out


def table(name, values, per=16):
    out = []
    for i in range(0, len(values), per):
        out.append(("%-9s" % (name if i == 0 else "")) + ".byte " + ",".join("$%02X" % v for v in values[i:i + per]))
    return out


FONT = {
    " ": "000 000 000 000 000",
    "A": "010 101 111 101 101", "B": "110 101 110 101 110", "C": "011 100 100 100 011",
    "D": "110 101 101 101 110", "E": "111 100 110 100 111", "F": "111 100 110 100 100",
    "G": "011 100 101 101 011", "H": "101 101 111 101 101", "I": "111 010 010 010 111",
    "J": "001 001 001 101 010", "K": "101 101 110 101 101", "L": "100 100 100 100 111",
    "M": "101 111 111 101 101", "N": "110 101 101 101 101", "O": "010 101 101 101 010",
    "P": "110 101 110 100 100", "Q": "010 101 101 110 011", "R": "110 101 110 101 101",
    "S": "011 100 010 001 110", "T": "111 010 010 010 010", "U": "101 101 101 101 111",
    "V": "101 101 101 101 010", "W": "101 101 111 111 101", "X": "101 101 010 101 101",
    "Y": "101 101 010 010 010", "Z": "111 001 010 100 111",
    "0": "111 101 101 101 111", "1": "010 110 010 010 111", "2": "111 001 111 100 111",
    "3": "111 001 111 001 111", "4": "101 101 111 001 001", "5": "111 100 111 001 111",
    "6": "111 100 111 101 111", "7": "111 001 001 001 001", "8": "111 101 111 101 111",
    "9": "111 101 111 001 111", "/": "001 001 010 100 100",
}
ORDER = list(FONT)
# Message 0 is the count of rooms found; the game writes its two digits.
# Messages 0 and 6 have numbers the game writes in; 8 and 9 take a name.
MESSAGES = ["CASH    0000", "CITY LIMITS"] + [name for name, _ in DISTRICTS] + \
           ["PAID      00", "TOO LATE", "GET         ", " TO         ", "LAST JOB",
            "MIDDAY", "DUSK", "NIGHT", "RAIN", "RAIN STOPS", "HALE WATCHES", "PULL OVER", "PRONTO FIRST", "PLAIN PARCEL"]
# The old wire: eight customers each know a line of the story, in two halves.
CLUES = [
    ("LIBRARY", "DOT KEPT A", "COPY OF ALL"),
    ("MARKET", "A DOOR UNDER", "THE CHAPEL"),
    ("CUSTOMS", "FOUR DOORS", "ONE KEY"),
    ("ROPEWALK", "A DOOR BY", "THE ICEHOUSE"),
    ("GASWORKS", "A DOOR IN", "KILN ROW"),
    ("PRINTERS", "THE PAYROLL", "WENT BELOW"),
    ("STATION", "THE KEY IS", "A RHYTHM"),
    ("MANOR", "A DOOR IN", "THE ORCHARD"),
]
CLUE0 = len(MESSAGES)
assert CLUE0 == 20, "the game expects the clues to start at message 20"
for _, a, b in CLUES:
    MESSAGES += [a, b]
MESSAGES += ["THE OLD WIRE", "CAVED IN", "A SHUT DOOR", "THE OFFICE", "THE COPYBOOK",    # 36 to 40
             "RANK FOUNDER", "FINCH PAYS", "PRONTO SHUTS"]                                 # 41 to 43: the endings

# Forty addresses, ten to a district. Eight letters at most.
NAMES = [
    ["BAKERY", "CHAPEL", "MARKET", "LIBRARY", "CHEMIST", "COBBLER", "TAILOR", "BUTCHER", "GROCER", "FLORIST"],
    ["QUAYSIDE", "CUSTOMS", "FISHERY", "CHANDLER", "DRY DOCK", "NET SHED", "ICEHOUSE", "PIER 3", "BOATYARD", "ROPEWALK"],
    ["TANNERY", "THE MILL", "FORGE", "FOUNDRY", "GASWORKS", "SAWMILL", "BREWERY", "POTTERY", "PRINTERS", "KILN ROW"],
    ["VILLA", "MANOR", "ORCHARD", "NURSERY", "SCHOOL", "SURGERY", "TEA ROOM", "PAVILION", "CINEMA", "STATION"],
]


def spot(rows, top):
    """Where a half's address stands: on a side street three rows deep, as
    far to the left as there is one, so it is off the main road and a van
    driving along the street runs onto it. Returns (row, column) or None."""
    lo, hi = (2, HALF - 2) if top else (1, HALF - 3)
    best = None
    for r in range(lo, hi + 1):
        for c in range(1, COLS - 3):
            if all(rows[rr][cc] == "." for rr in (r - 1, r, r + 1) for cc in (c - 1, c, c + 1, c + 2)):
                far = (HALF - 1 - r) if top else r
                key = (c, -far)
                if best is None or key < best[0]:
                    best = (key, (r, c))
    return best[1] if best else None


def addresses(rooms):
    """Give each name a room of its district and a place in it."""
    out = []
    for d, names in enumerate(NAMES):
        mine = [i for i in range(60) if district(i % ACROSS, i // ACROSS) == d]
        spots = {}
        for i in mine:
            found = []
            t = spot(rooms[i][:HALF], True)
            if t:
                found.append((t[0], t[1]))
            b = spot(rooms[i][ROWS - HALF:], False)
            if b:
                found.append((ROWS - HALF + b[0], b[1]))
            if found and i != START[1] * ACROSS + START[0]:
                spots[i] = found
        order = sorted(spots, key=lambda i: rnd(i, 9))
        assert len(order) >= len(names), f"district {d} has only {len(order)} rooms with a place for an address"
        for name, i in zip(names, sorted(order[:len(names)])):
            r, c = spots[i][rnd(i, 10) % len(spots[i])]
            assert len(name) <= 8, name
            out.append((name, i, c * 4, 87 - 4 * r - 2))
    return out



# The title, options and end-of-shift screens' words, 12 letters each.
FRONT = [
    ("OVER", "SHIFT OVER"),
    ("GAME", "GAME    EASY"), ("", "GAME  NORMAL"), ("", "GAME    HARD"), ("", "GAME  CUSTOM"),
    ("CLOCK", "CLOCK   LONG"), ("", "CLOCK NORMAL"), ("", "CLOCK  SHORT"), ("", "CLOCK    OFF"),
    ("MARK", "MAP MARK  ON"), ("", "MAP MARK OFF"),
    ("WEATHER", "WEATHER  DRY"), ("", "WEATHER VARY"), ("", "WEATHER  WET"),
    # who else is about: the police and the rival firm, each on or off
    ("TOWN", "TOWN    BOTH"), ("", "TOWN  PRONTO"), ("", "TOWN  POLICE"), ("", "TOWN   QUIET"),
    ("LIGHT", "LIGHT  CYCLE"), ("", "LIGHT    DAY"), ("", "LIGHT  NIGHT"),
    ("SOUND", "SOUND     ON"), ("", "SOUND    OFF"),
    ("PRESS", "PRESS FIRE"), ("BLANK", ""),
    ("DELIV", "DELIVERED 00"), ("LOST", "LOST      00"),
    ("PAY", "PAY     0000"), ("BUMPS", "BUMPS     00"),
    ("BEAT", "BEAT PRONTO"), ("", "PRONTO WON"), ("PRONTO", "PRONTO  0000"),
    ("RANK", "RANK TRAINEE"), ("", "RANK  DRIVER"), ("", "RANK  SENIOR"), ("", "RANK PARTNER"),
    ("BANK", "BANK    0000"),
    ("TAKE", "TAKE     VAN"), ("", "TAKE SCOOTER"), ("", "TAKE   LORRY"),
    ("BUY", "SCOOTER  100"), ("", "LORRY    150"), ("", "DOCKS     60"), ("", "WORKS    120"), ("", "HEIGHTS  180"),
    ("", "HEIGHTS   90"),                  # Pronto's permit, at half price
    ("OWN", "SCOOTER  OWN"), ("", "LORRY    OWN"), ("", "DOCKS   OPEN"), ("", "WORKS   OPEN"), ("", "HEIGHTS OPEN"),
]
# The ledger's words: the firm's report card, in its own bank.
LEDGER = [
    ("SHIFT", "THE SHIFT"), ("DELIV", "DELIVERED 00"), ("LOST", "LOST      00"),
    ("PAY", "PAY     0000"), ("BUMPS", "BUMPS     00"), ("FINES", "FINES     00"),
    ("MINS", "MINS LEFT 00"),
    ("FIRM", "THE FIRM"), ("BANK", "BANK    0000"),
    ("RANK", "RANK TRAINEE"), ("", "RANK  DRIVER"), ("", "RANK  SENIOR"), ("", "RANK PARTNER"),
    ("SHIFTS", "SHIFTS    00"), ("BEST", "BEST    0000"), ("VEH", "VEHICLES  00"),
    ("DIST", "DISTRICTS 00"),
    ("CASH", "CASH    0000"),
    ("NOTE", "NOTEBOOK"), ("HALE", "HALE   QUIET"), ("", "HALE WATCHES"), ("BLANK", ""),
    ("RIVAL", "RIVAL PRONTO"), ("WINS", "BEATEN    00"),
    ("FINCH", "FINCH   NODS"), ("", "FINCH TRUSTS"),
    ("WIRE", "OLD WIRE 0/8"), ("FOUNDER", "RANK FOUNDER"),
    ("BOOK", "BOOK  ABOARD"), ("", "BOOK LIBRARY"), ("", "BOOK   FINCH"), ("", "BOOK    HALE"),
]
NAME = "DOT & DASH"
AMP = "010 101 010 101 011"


def half(bits):
    """20 blocks to the three playfield registers."""
    pf0 = sum(bits[i] << (4 + i) for i in range(4))
    pf1 = sum(bits[4 + i] << (7 - i) for i in range(8))
    pf2 = sum(bits[12 + i] << i for i in range(8))
    return pf0, pf1, pf2


def front(build_dir):
    """The front screens' letters and words, for their own bank."""
    out = ["; Made by tools/make_town.py. Do not edit.",
           "; Letters: five rows each, bottom row first. FGlyph has them in the top",
           "; three bits, FGlyphR four bits to the right, for a line's second letter."]
    for label, shift in (("FGlyph", 5), ("FGlyphR", 1)):
        for i, ch in enumerate(ORDER):
            rows = FONT[ch].split()[::-1]
            out.append(("%-8s" % (label if i == 0 else "")) + ".byte " +
                       ",".join("$%02X" % (int(r, 2) << shift) for r in rows) + "  ; " + ch)
    out.append("FDIG0   = %d" % (ORDER.index("0") * 5))
    for i, (name, m) in enumerate(FRONT):
        if name:
            out.append("S_%s = %d" % (name, i))
        assert len(m) <= 12, m
        m = m if len(m) == 12 else m.center(12)
        out.append("FStr%-2d  .byte %s  ; %s" % (i, ",".join(str(ORDER.index(c) * 5) for c in m), m))
    out.append("S_TOTAL = S_BANK")         # the same words
    # No table of where each line is: they are twelve bytes each, in order,
    # and the cartridge multiplies.
    out.append("; The name in big letters: five rows, bottom row first, six bytes across.")
    rows = []
    for r in range(5):
        bits = []
        for ch in NAME:
            bits += [int(b) for b in (AMP if ch == "&" else FONT[ch]).split()[r]] + [0]
        rows.append(half(bits[:20]) + half(bits[20:]))
    for i in range(6):
        out.append("Name%d   .byte " % i + ",".join("$%02X" % rows[4 - r][i] for r in range(5)))
    open(os.path.join(build_dir, "front.inc"), "w").write("\n".join(out) + "\n")


def main(build_dir):
    rooms = build()
    out = ["; Made by tools/make_town.py. Do not edit.",
           "; 60 rooms of 60 bytes: PF0 for rows 0-19, top row first, then PF1, then PF2."]
    cut = []
    for i, rows in enumerate(rooms):
        bands = DISTRICTS[district(i % ACROSS, i // ACROSS)][1]
        rows = alleys(rows, bands)
        cut.append(rows)
        data = [pf_bytes(r)[k] for k in range(3) for r in rows]
        out += table("", data, 20)
    open(os.path.join(build_dir, "town.inc"), "w").write("\n".join(out) + "\n")

    out = ["; Made by tools/make_town.py. Do not edit.",
           "; A district's colours for each step: Col, the part of the shift (0",
           "; morning, 1 day, 2 dusk, 3 night), the district. Two to a page."]
    for d, (_, bands) in enumerate(DISTRICTS):
        for t, cols in enumerate(colour_tables(bands)):
            if t % 2 == 0:
                out.append("        align 256")
            out += table("Col%d%d" % (t, d), cols)
    out.append("        align 256")
    out.append("; Which row of the room each step shows.")
    out += table("RowOf", [min(max((95 - y) // STEPS - 2, 0), ROWS - 1) for y in range(96)])
    open(os.path.join(build_dir, "colours.inc"), "w").write("\n".join(out) + "\n")

    out = ["; Made by tools/make_town.py. Do not edit."]
    out += table("RoomLo", [(TOWN_AT + 60 * i) & 255 for i in range(60)])
    out += table("RoomHi", [(TOWN_AT + 60 * i) >> 8 for i in range(60)])
    out += table("RoomDist", [district(i % ACROSS, i // ACROSS) for i in range(60)])
    addr = addresses(rooms)
    # Is there a road from each room to the one below it?
    link = [1 if i < 50 and any(a == "." and b == "." for a, b in zip(rooms[i][ROWS - 1], rooms[i + ACROSS][0])) else 0
            for i in range(60)]
    out += table("LinkDn", link)
    out += table("AddrRoom", [a[1] for a in addr])
    out += table("AddrCol", [a[1] % ACROSS for a in addr])
    out += table("AddrRow", [a[1] // ACROSS for a in addr])
    out += table("AddrX", [a[2] for a in addr])
    out += table("AddrY", [a[3] for a in addr])
    names = ["Col%d%d" % (t, d) for t in range(4) for d in range(4)]
    out += ["; The colours' places: four times the part of the shift, plus the district.",
            "ColLo   .byte " + ",".join("<" + n for n in names),
            "ColHi   .byte " + ",".join(">" + n for n in names),
            "SkyCol  .byte " + ",".join("$%02X" % road for _, road in TIMES)]
    out.append("STARTX  = %d" % START[0])
    out.append("STARTY  = %d" % START[1])
    # How many rooms the shortest drive is from every room to every other.
    near = [[j for j in (i - 1, i + 1) if j // ACROSS == i // ACROSS and 0 <= j < 60]
            + ([i + ACROSS] if link[i] else []) + ([i - ACROSS] if i >= ACROSS and link[i - ACROSS] else [])
            for i in range(60)]
    road = ["; Made by tools/make_town.py. Do not edit.",
            "; Road + 60 x from + to: rooms driven through on the shortest way."]
    furthest = 0
    for a in range(60):
        d = {a: 0}
        todo = [a]
        while todo:
            i = todo.pop(0)
            for j in near[i]:
                if j not in d:
                    d[j] = d[i] + 1
                    todo.append(j)
        assert len(d) == 60, f"room {a} cannot reach every room"
        furthest = max(furthest, max(d.values()))
        road += table("Road" if a == 0 else "", [d[b] for b in range(60)], 20)
    open(os.path.join(build_dir, "road.inc"), "w").write("\n".join(road) + "\n")
    print("the longest drive is %d rooms" % furthest)
    open(os.path.join(build_dir, "lists.inc"), "w").write("\n".join(out) + "\n")

    out = ["; Made by tools/make_town.py. Do not edit.",
           "; The letters' pictures are in bank 6 (six.inc). A message's letters are",
           "; places in that table: five times the letter's number."]
    out.append("DIGIT0  = %d" % (ORDER.index("0") * 5))
    front(build_dir)
    assert not any(link[50:]), "a road leaves the bottom of the town"
    six = ["; Made by tools/make_town.py. Do not edit.",
           "; Bank 6's own copies of three lists, and the ledger's letters and words."]
    six += table("RLinkDn", [1 if v else 0 for v in link])
    six += table("RAddrCol", [a[1] % ACROSS for a in addr])
    six += table("RAddrRow", [a[1] // ACROSS for a in addr])
    six += table("RAdRoom", [a[1] for a in addr])
    names_at = [a[0] for a in addr]
    six += table("ClueAt", [names_at.index(c[0]) for c in CLUES])
    ledger = LEDGER + [("CLUE" if (k, n) == (0, 0) else "", part) for k, c in enumerate(CLUES) for n, part in enumerate(c[1:])]
    # The old wire's four doors stand where these addresses do. Where the van
    # comes up beside each (DSX, DSY, DSF in openworld.asm) was worked out from
    # the rooms' walls, so it must be worked out again if one of these moves.
    doors = [("CHAPEL", (3, 12, 29)), ("ICEHOUSE", (18, 16, 77)), ("ORCHARD", (39, 24, 25)), ("KILN ROW", (54, 16, 21))]
    six.append("; The old wire's doors: the room and the place in it.")
    for n, (name, was) in enumerate(doors):
        door = addr[names_at.index(name)]
        assert tuple(door[1:4]) == was, name + " has moved: work out DSX, DSY and DSF in openworld.asm again"
        six += ["DOOR%dR  = %d" % (n, door[1]), "DOOR%dX  = %d" % (n, door[2]), "DOOR%dY  = %d" % (n, door[3])]
    six += ["; Who will take the copy book.", "TAPPER  = %d" % names_at.index("LIBRARY"), "STATION = %d" % names_at.index("STATION")]
    pier = [k for k, a in enumerate(addr) if a[0] == "PIER 3"][0]
    six.append("PIER3   = %d" % pier)
    six.append("PIER3R  = %d" % addr[pier][1])
    for label, shift in (("LGlyph", 5), ("LGlyphR", 1)):
        for i, ch in enumerate(ORDER):
            rows = FONT[ch].split()[::-1]
            six.append(("%-8s" % (label if i == 0 else "")) + ".byte " +
                       ",".join("$%02X" % (int(r, 2) << shift) for r in rows) + "  ; " + ch)
    six.append("LDIG0   = %d" % (ORDER.index("0") * 5))
    for i, (name, m) in enumerate(ledger):
        if name:
            six.append("L_%s = %d" % (name, i))
        assert len(m) <= 12, m
        m = m if len(m) == 12 else m.center(12)
        six.append("LStr%-2d  .byte %s  ; %s" % (i, ",".join(str(ORDER.index(c) * 5) for c in m), m))
    six.append("LStrLo  .byte " + ",".join("<LStr%d" % i for i in range(len(ledger))))
    six.append("LStrHi  .byte " + ",".join(">LStr%d" % i for i in range(len(ledger))))
    open(os.path.join(build_dir, "six.inc"), "w").write("\n".join(six) + "\n")
    msgs = ["; Messages: 12 letters each, as places in Glyph."]
    for i, m in enumerate(MESSAGES):
        assert len(m) <= 12, m
        m = m if len(m) == 12 else m.center(12)
        msgs.append("Msg%d    .byte %s  ; %s" % (i, ",".join(str(ORDER.index(c) * 5) for c in m), m))
    names = ["; Made by tools/make_town.py. Do not edit.",
             "; The addresses' names, 8 letters each, as places in Glyph."]
    for k, a in enumerate(addr):
        names.append(("Names   " if k == 0 else "        ") + ".byte " +
                     ",".join(str(ORDER.index(c) * 5) for c in a[0].ljust(8)) + "  ; " + a[0])
    open(os.path.join(build_dir, "names.inc"), "w").write("\n".join(names + msgs) + "\n")
    # The messages stand one after another, 12 bytes each, so the game finds
    # message n at Msg0 + 12n and needs no table of their places.
    assert len(MESSAGES) <= 85
    open(os.path.join(build_dir, "text.inc"), "w").write("\n".join(out) + "\n")

    picture(cut, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "town.png"), addr)
    listing = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "addresses.txt")
    open(listing, "w").write("".join("%-9s %-12s room %d across, %d down\n" % (
        a[0], DISTRICTS[district(a[1] % ACROSS, a[1] // ACROSS)][0], a[1] % ACROSS + 1, a[1] // ACROSS + 1)
        for a in addr))
    kinds = len({tuple(r) for r in rooms})
    print("60 rooms, %d of them different; %d bytes of town" % (kinds, 60 * 60))


def picture(rooms, path, addr=()):
    """The whole town as one picture, for people. Not used by the game."""
    try:
        from PIL import Image
    except ImportError:
        return
    hue_rgb = {0x1: (200, 190, 60), 0x2: (210, 140, 50), 0x3: (210, 110, 60), 0x4: (200, 80, 80),
               0x5: (200, 80, 160), 0x6: (150, 90, 200), 0x7: (110, 100, 210), 0x8: (80, 110, 210),
               0x9: (70, 140, 210), 0xA: (70, 170, 200), 0xB: (60, 180, 160), 0xC: (80, 180, 90),
               0xD: (150, 180, 70), 0xF: (180, 150, 90)}
    s = 4
    w, h = 2 * COLS * s, ROWS * s * 2
    im = Image.new("RGB", (ACROSS * (w + s), DOWN * (h + s)), (40, 40, 48))
    for i, rows in enumerate(rooms):
        x0, y0 = (i % ACROSS) * (w + s), (i // ACROSS) * (h + s)
        bands = DISTRICTS[district(i % ACROSS, i // ACROSS)][1]
        for r, row in enumerate(rows):
            b = max(k for k, (first, _) in enumerate(bands) if first <= r)
            col = hue_rgb[bands[b][1]]
            for c, ch in enumerate(row + row[::-1]):
                fill = col if ch == "#" else (16, 16, 20)
                for yy in range(2 * s):
                    for xx in range(s):
                        im.putpixel((x0 + c * s + xx, y0 + r * 2 * s + yy), fill)
    for _, i, x, y in addr:                # a white mark at each address
        x0, y0 = (i % ACROSS) * (w + s), (i // ACROSS) * (h + s)
        px, py = x0 + x // 4 * s, y0 + (87 - y) // 4 * 2 * s
        for yy in range(2 * s):
            for xx in range(2 * s):
                im.putpixel((px + xx, py + yy), (255, 255, 255))
    im.save(path)


if __name__ == "__main__":
    main(sys.argv[1])
