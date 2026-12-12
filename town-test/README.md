# Dot & Dash, the town test

Test ROM 2 of the open-world game's spec (`../docs/01-spec.md`): a town of sixty rooms in a plain 32K cartridge, with city limits and a map that fills in as you explore. There are no parcels and no clock here. You drive, and the town is the test.

![A room in the Docks, and the map with six rooms found](docks-and-map.png)

## Play

```
make run     play it in Stella
make check   run it without a window and count the TV lines
```

| Control | In Stella | Does |
| --- | --- | --- |
| Stick | Arrow keys | Drive |
| Fire, held | Space | The map |
| Colour/B&W switch | F3 colour, F4 B&W | Night, day |
| Reset | F2 (Fn+F2 on a Mac laptop) | Start again |

## What to look at

- The town is 10 rooms across and 6 down. The van starts in Old Town, the top left quarter. The Docks are top right, the Works bottom left and the Heights bottom right. Each has its own colours.
- The line under the picture names a district when you enter it, then goes back to the count of rooms found: `ROOMS  06/60`.
- The main road runs east and west through every room. Roads north and south are in some rooms and not others, so getting to another row means finding a way.
- At the edge of town the road runs off the screen, the van stops, and the line says `CITY LIMITS`.
- The map shows a block for each room found, in its district's colour, between two grey lines that mark the top and bottom of the town. The van's room blinks.
- `town.png` is the whole town in one picture. Look at it after exploring, or before.

Questions for the player: does it feel like a town or like the same few rooms? Is finding the roads between rows fun or a chore? Is the map enough?

## What was found, 2026-12-12

Checked by program only. No person has played this build yet.

- **Sixty rooms fit, with room for many more.** A room is 60 bytes: three playfield bytes for each of its 20 rows. The whole town is 3,600 bytes of the cartridge's 32,768. Stored the arcade game's way it would be 23,000.
- **One drawing loop serves every room.** When the van enters a room the game copies its 60 bytes into the cartridge's extra memory, and the loop reads them from there. Looking up the row costs the loop one cycle more a step than the arcade game's, and it had four to spare.
- **Every frame is 262 TV lines**, in play, with the map up, and on the frames where a room is copied. A scripted random drive of 9,000 frames, two and a half minutes, kept time throughout. The arcade game's one long frame at the start is gone here.
- **The cartridge is the kind called F4SC**: eight banks of 4K and 128 bytes of extra memory. This test uses three banks: the drawing loop and colours, the rules, and the town. Five are empty.
- **Memory.** The console's 128 bytes hold the game and the text line. The cartridge's 128 hold the room (60), the map (36) and the line's letters (12), with 20 left.
- **Scripted drives** crossed rooms east, west, north and south, reached the west and east city limits, entered the Docks, and opened the map.

## How the town is made

`tools/make_town.py` builds it. A room is a top half, the main road, and a bottom half. There are eight drawings of each half. A half ends at the room's edge with a road up the middle, two roads further out, or no road, and two rooms that meet share the same kind of edge, so a road that leaves one room arrives on road in the next. Which rooms get which is fixed by a seed, so the town is the same every build.

Of the 60 rooms, 27 are different from one another. The rest repeat a combination already used, in the same or another district's colours.

The tool refuses a town where a half's road cannot be reached from the main road, where two rooms do not meet, or where two rows of the town have fewer than four roads between them.

## Not done here

- Parcels, the clock, addresses, a title. This is the arcade game's van, car and people in a bigger town.
- Rooms drawn one at a time by hand. The storage allows it: every room has its own 60 bytes. Only the tool makes them from halves.
- The map does not show roads, only rooms found.
- Day colours, the map and the text were looked at in screenshots, not on a television.
