# Dot & Dash, the arcade game

An 8K cartridge (F8 bankswitching, no extra RAM, no extra chips). A test build: it plays from title to game over, and has not yet run on a real console.

## Play

```
make run     play it in Stella
make check   run it without a window and count the TV lines
```

| Control | In Stella | Does |
| --- | --- | --- |
| Stick | Arrow keys | Drive |
| Fire | Space | Start a game. Held while driving, the map |
| Colour/B&W switch | F3 colour, F4 B&W | Night, day |
| Reset | F2 (Fn+F2 on a Mac laptop) | Back to the title |

## The game

- A blinking dash marks an address, and a soft ping sounds while you are in its room. Drive onto it to collect the parcel. A second address appears in another room; drive onto that to deliver.
- Each delivery scores one and makes the clock run faster, from about 42 seconds a leg down to about 16.
- If the clock runs out the parcel is lost. Three lost parcels end the shift.
- The van cannot move while it touches a person. A bump with the car costs a moment.
- The town is four rooms, two by two. At its edge the road runs off the screen and the van stops.
- Above the picture: the clock as a bar (yellow to collect, green to deliver, red when short), then the score on the left and the parcels you may still lose on the right.
- On the title: the last score on the left and the best since switching on on the right, and AI HELPED, so that a copy passed on without the web page still says how it was made.

## How it is built

`src/dotdash.asm` is the whole game. The cartridge's first half holds the rooms' tables, the pictures and the loop that draws the town; the second holds the rules and the title.

`tools/make_rooms.py` holds each room as a drawing in text and turns it into tables, cutting the big blocks into buildings. `tools/make_title.py` makes the title's letters and the score's digits. `../look-test/README.md` explains the rooms and what the look test found.

The town's tables hold 96 two-line steps. This game draws 88 of them, leaving out a row of buildings at the top and bottom to make room for the clock and score.

## Known faults

- The first frame of each game is 263 TV lines, one too many. Every other frame is 262. The cause is not found.
- Driving head-on into the car's lane can leave the van and the car bumping each other until the van changes lane.
- Only four rooms.
