# Dot & Dash, the text-line test

Test ROM 1 of the open-world game's spec (`../docs/01-spec.md`): twelve letters under the town, naming the job. It is the arcade game with a slightly shorter town and the line added. An 8K cartridge.

![The town with TO CHAPEL under it](line.png)

## Play

```
make run     play it in Stella
make check   run it without a window and count the TV lines
```

Arrow keys drive, Space is fire, F2 is Reset (Fn+F2 on a Mac laptop). The rules are the arcade game's.

## What to look at

- When a job is called the line says where to collect: `GET KILN ROW`. With the parcel aboard it says where to take it: `TO CHAPEL`.
- The eight addresses have names: BAKERY, KILN ROW, THE MILL, QUAYSIDE, CHAPEL, TANNERY, MARKET and STATION. They are placeholders.
- Is it big enough to read on a television? Is 12 letters enough? Does the town miss the two rows it gave up?

## What was found, 2026-12-12

Michael played the first build and said the text works.

- **It works.** Every frame is 262 TV lines but the first of each game, which is 263 as in the arcade game.
- **How it is drawn.** The two players are each shown three times, side by side, which makes 48 fine dots: 12 letters of 3 dots and a gap. It is the trick behind six-digit scores. Under the town the van and the car are not being drawn, so the line costs them nothing.
- **It is small.** The line is 48 dots of the screen's 160, under a third of the width, and each letter is 3 dots by 10 TV lines.
- **It costs the town 16 TV lines.** The town is 80 steps tall, not 88: one row of buildings fewer at the top and one at the bottom.
- **A new line takes six frames to appear**, a tenth of a second, and the line is dark while it is made. It reads as a blink.
- **It costs memory.** The line needs 34 of the console's 128 bytes. With the arcade game's 85 that leaves 9. The open-world game needs the cartridge's extra 128 bytes for this reason alone.
- **Letters come from a tool.** `tools/make_text.py` holds the letters and the messages as text.

## Fixed after the first play, 2026-12-12

Michael played it and got the van stuck inside a building. A side lane in the first room ran off the top of the shorter picture; driving up it wrapped the van into the room below, where that spot is a building. The rooms' top and bottom drawn rows now take the edge rows' buildings, so lanes end inside the room, and the room tool refuses a town whose drawn edges do not match. The arcade game did not have the fault; its tool has the same check now.

## Not tried

- A second line, or a line of 24 letters shown as two halves on alternate frames. That would flicker.
- Numbers that change, such as pay or a clock. The same code would show them; only the making of the line differs.
- The score and lives are still drawn at the top as in the arcade game. The spec moves them into the line.
