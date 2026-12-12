# Dot & Dash, the arcade game

An 8K cartridge (F8 bankswitching, no extra RAM, no extra chips). A test build: it plays from title to game over, and has not yet run on a real console.

## Play

```
make run     play it in Stella
make check   run it without a window and count the TV lines
```

| Control | In Stella | Does |
| --- | --- | --- |
| Stick | Arrow keys | Drive. On the title, left and right choose the level |
| Fire | Space | Start a game. Held while driving, the map |
| Colour/B&W switch | F3 colour, F4 B&W | Night, day |
| Select | F1 (Fn+F1 on a Mac laptop) | On the title, the next level |
| Reset | F2 (Fn+F2 on a Mac laptop) | Back to the title |

## The game

- A blinking dash marks an address, and a soft ping sounds while you are in its room. Drive onto it to collect the parcel. A second address appears in another room; drive onto that to deliver.
- Each delivery scores one and makes the clock run faster, from about 42 seconds a leg down to about 16 on NORMAL.
- If the clock runs out the parcel is lost. Three lost parcels end the shift.
- The van cannot move while it touches a person. A bump with the car costs a moment.
- The town is four rooms, two by two, and it wraps round: drive off the east side and you come in on the west. Traffic does the same. A town this small would otherwise have roads that seem to lead somewhere and do not.
- Above the picture: the clock as a bar (yellow to collect, green to deliver, red when short), then the score on the left and the parcels you may still lose on the right.
- On the title: the last score on the left and the best since switching on on the right, and under them the level. Push the stick left or right, or press Select, to choose EASY, NORMAL or HARD. The level sets how fast the clock runs: about 53, 42 or 32 seconds a leg at the start, down to about 32, 16 or 13.
- The cartridge carries no credits. The web page, the README and `AI-USE.md` say how it was made and whose games it learns from.

## How it is built

`src/dotdash.asm` is the whole game. The cartridge's first half holds the rooms' tables, the pictures and the loop that draws the town; the second holds the rules and the title.

`tools/make_rooms.py` holds each room as a drawing in text and turns it into tables, cutting the big blocks into buildings. `tools/make_title.py` makes the title's letters and the score's digits. `../look-test/README.md` explains the rooms and what the look test found.

The town's tables hold 96 two-line steps. This game draws 88 of them, leaving out a row of buildings at the top and bottom to make room for the clock and score.

## Known faults

- The first frame of each game is 263 TV lines, one too many. Every other frame is 262. The cause is not found.
- Driving head-on into the car's lane can leave the van and the car bumping each other until the van changes lane.
- Only four rooms.
