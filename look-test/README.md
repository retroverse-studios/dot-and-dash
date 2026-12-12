# The look test

Built 2026-12-12 to answer two questions from `../BRIEF.md` before there is a spec: does flipping from room to room feel right in a van, and do playfield blocks read as buildings?

![The rooms at night, a parcel about to be collected and one just delivered, and a room by day](rooms.png)

The pictures come from a headless emulator.

## Run it

```
make run     play it in Stella
make check   run it without a window and count the TV lines
```

Needs dasm, Python 3 and Stella.

| Control | In Stella | Does |
| --- | --- | --- |
| Stick | Arrow keys | Drive |
| Fire, held | Space | The map |
| Colour/B&W switch | F3 colour, F4 B&W | Night, day |
| Reset | F2 (Fn+F2 on a Mac laptop) | Start again |

## What is in it

- Four rooms, two by two, with city limits: at the town's edge the road runs off the screen and the van stops there.
- The van, which stops at buildings.
- One car in each room, on the main road. Cars keep left. Bump one and it backs off and waits, and the van sits still for a moment.
- Three people in each room: a dot on each pavement of the main road, walking opposite ways, and a dash that crosses the road and comes back. The van cannot move while it touches one, and the car waits for the one crossing.
- A parcel job. A blinking dash marks an address, and a soft ping sounds while you are in its room. Drive onto it to collect the parcel, then find the second address, which is always in another room, and drive onto that to deliver. There are eight addresses, two to a room.
- Two bars above the picture. The top one is the clock, about 42 seconds for each leg, shrinking to the middle: yellow while you go to collect, green while you carry the parcel, red when time is short. If it runs out the job is lost and another is offered. The lower bar grows by one for each parcel delivered, up to eight.
- A map on held fire. The four rooms are blocks, the van is shown where it is among them, and a blinking parcel marks the address. The town stands still while the map is up, but the clock keeps running.
- Night and day colours.

![The map](map.png)

It is an 8K cartridge with no extra RAM. One half holds the rooms and the loop that draws them, the other the rules.

## How the rooms are made

`tools/make_rooms.py` holds each room as a drawing in text, `#` for building and `.` for road, with a list of colour bands. Change a drawing and run `make`.

The drawing gives the streets. The tool then cuts each big block into buildings a few blocks wide, with an alley one block wide between them and a gap two TV lines tall above each band. The van fits down neither. Bands take turns at three kinds of roof: lit floors, a flat roof with a bright rim, and stripes. None of this costs the drawing loop anything, because the tables already hold every two-line step. The tool refuses to build a town where a road leaves one room and arrives in a wall in the next.

Only the left half of a room is drawn. The 2600 mirrors it to make the right half, which costs nothing. Rooms whose two halves differ need the playfield rewritten part way across every line; this drawing loop has no time for that.

## What it shows so far

- One colour to a TV line. Buildings side by side share a colour, and a tall building crosses colour bands.
- Going left or right the van is drawn at double width, 12 dots long and 10 lines tall. Going up or down it is 6 dots wide and 20 lines tall. A dot is about 1.6 lines wide on a TV, so the two are the same size. The car is double width too.
- The van turns on the spot. A turn that would put it in a wall is refused, so it must be lined up with a side street to turn into it. A real game would nudge it into line.
- The people are the machine's three small objects. Each takes a colour it cannot choose: one the van's, one the car's, and the one crossing takes the colour of the buildings beside it.
- The address has to borrow the dash, because nothing else is free. In the address's room nobody crosses the road.
- A row is 8 TV lines and the main road is 4 rows, which gives two lanes.

Not in it: rain, money, vehicles to buy, or saving.
