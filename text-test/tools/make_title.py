#!/usr/bin/env python3
"""Make the title's letters and the score's digits as playfield tables.

The title is DOT & DASH in letters 3 blocks wide and 5 rows tall: ten
characters of 4 blocks fill the playfield's 40 exactly.

Usage: make_title.py build/title.inc
"""
import sys

FONT = {
    "D": "110 101 101 101 110", "O": "111 101 101 101 111", "T": "111 010 010 010 010",
    "&": "010 101 010 101 011", "A": "010 101 111 101 101", "S": "011 100 010 001 110",
    "H": "101 101 111 101 101", " ": "000 000 000 000 000",
    "I": "111 010 010 010 111", "E": "111 100 110 100 111", "L": "100 100 100 100 111",
    "Y": "101 101 010 010 010", "N": "110 101 101 101 101", "R": "110 101 110 101 101",
    "M": "101 111 101 101 101", "<": "001 010 100 010 001", ">": "100 010 001 010 100",
}
DIGITS = [
    "111 101 101 101 111", "010 110 010 010 111", "111 001 111 100 111", "111 001 111 001 111",
    "101 101 111 001 001", "111 100 111 001 111", "111 100 111 101 111", "111 001 001 001 001",
    "111 101 111 101 111", "111 101 111 001 111",
]
TEXT = "DOT & DASH"
# The three levels, chosen on the title with the stick. Ten characters is all
# a line holds.
LEVELS = ["<  EASY  >", "< NORMAL >", "<  HARD  >"]


def half(bits):
    """20 blocks to the three playfield registers."""
    pf0 = sum(bits[i] << (4 + i) for i in range(4))
    pf1 = sum(bits[4 + i] << (7 - i) for i in range(8))
    pf2 = sum(bits[12 + i] << i for i in range(8))
    return pf0, pf1, pf2


def main(path):
    rows = []
    for text in [TEXT] + LEVELS:
        assert len(text) == 10, text
        for r in range(5):
            bits = []
            for ch in text:
                bits += [int(b) for b in FONT[ch].split()[r]] + [0]
            rows.append(half(bits[:20]) + half(bits[20:]))
    out = ["; Made by tools/make_title.py. Do not edit.",
           "; Five rows of the name, bottom row first, then five for each level's",
           "; word: left half, then right."]
    order = [b + 4 - r for b in range(0, len(rows), 5) for r in range(5)]
    for i, name in enumerate(["T0L", "T1L", "T2L", "T0R", "T1R", "T2R"]):
        out.append(f"{name}    .byte " + ",".join(f"${rows[r][i]:02X}" for r in order))
    out.append("; Digits 0-9, five rows each, top row first, in bits 3 to 1.")
    for d, rows5 in enumerate(DIGITS):
        vals = [int(x, 2) << 1 for x in rows5.split()]
        out.append(("Font    " if d == 0 else "        ") + ".byte " + ",".join(f"${v:02X}" for v in vals))
    open(path, "w").write("\n".join(out) + "\n")


if __name__ == "__main__":
    main(sys.argv[1])
