#!/usr/bin/env python3
"""Make the text line's letters and messages.

The line is 12 characters, each 3 dots wide with a gap: 48 dots, which is
what the two players can show when each is placed three times. A player's
byte holds two characters, so a letter's row is kept in the byte's top
three bits and the game shifts it down for the second of a pair.

Usage: make_text.py build/text.inc
"""
import sys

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
    "9": "111 101 111 001 111", ":": "000 010 000 010 000", ".": "000 000 000 000 010",
}
ORDER = list(FONT)

# The eight addresses, in the order of the game's address tables: two to a
# room. Eight letters at most, to leave room for GET or TO.
NAMES = ["BAKERY", "KILN ROW", "THE MILL", "QUAYSIDE", "CHAPEL", "TANNERY", "MARKET", "STATION"]


def message(text):
    assert len(text) <= 12, text
    return text.center(12)


def main(path):
    out = ["; Made by tools/make_text.py. Do not edit.",
           "; Letters: five rows each, bottom row first, in the top three bits."]
    for i, ch in enumerate(ORDER):
        rows = FONT[ch].split()[::-1]
        data = ",".join("$%02X" % (int(r, 2) << 5) for r in rows)
        out.append(("Glyph   " if i == 0 else "        ") + ".byte %s  ; %s" % (data, ch))
    msgs = [message("GET " + n) for n in NAMES] + [message("TO " + n) for n in NAMES]
    out.append("; Messages: 12 letters each, as places in Glyph. Going to collect, then")
    out.append("; carrying, for each of the eight addresses.")
    for i, m in enumerate(msgs):
        data = ",".join(str(ORDER.index(c) * 5) for c in m)
        out.append("Msg%d   .byte %s  ; %s" % (i, data, m))
    out.append("MsgLo   .byte " + ",".join("<Msg%d" % i for i in range(16)))
    out.append("MsgHi   .byte " + ",".join(">Msg%d" % i for i in range(16)))
    open(path, "w").write("\n".join(out) + "\n")
    print("%d letters, %d messages" % (len(ORDER), len(msgs)))


if __name__ == "__main__":
    main(sys.argv[1])
