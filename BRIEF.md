# Dot & Dash, a brief

A top-down driving game for the Atari 2600. You drive a courier's car through a city at night, one screen at a time, taking parcels from one address to another for money. The name is Dot & Dash, chosen 2026-12-12.

**Status, 2026-12-12:** this brief; a look test in `look-test/`; the arcade game in `arcade/`, an 8K cartridge that plays as a test build; a draft spec for the open-world game in `docs/01-spec.md`, not yet agreed; and a web page in `site/`.

The idea came from a note Michael brought (`idea.txt`, not kept in this repo): a list of features for an open-world cyberpunk city game: a city to explore, vehicles to unlock, courier missions and money, pedestrians and traffic, rain, day and night, and saved progress.

## What is settled

Michael settled these on 2026-12-12.

| Choice | Reason |
| --- | --- |
| Top-down view, one screen per city block, flipping at the edges | The 2600 scrolls smoothly up and down but only in coarse steps sideways. Flipping costs nothing and allows a large city |
| Buildings are solid playfield blocks in different colours | The playfield can take a new colour on any TV line, with no flicker. Neon at night suits it |
| Colour over one-colour detail, for this game | The playfield is 40 blocks across whatever is done. Finer detail would use up the sprites the cars need |
| No ARM chip | As in the other games. Extra ROM and RAM are fine |
| Some traffic, some pedestrians, some rain; no fixed amount | Whatever the machine allows is enough |
| Pedestrians are dots or dashes | They are drawn with the machine's smallest objects |
| Rain means fewer pedestrians | Rain and pedestrians use the same objects. People staying in when it rains also makes sense |
| The name is Dot & Dash, a courier firm | Pedestrians are dots and dashes, and a courier dashes. The firm's name goes on the side of the van |
| A cartoon town, not cyberpunk | The machine draws bright blocks and dots. It cannot draw cyberpunk |
| The van gives way to people | Played in the look test, 2026-12-12: "a good touch" |
| A map on held fire, showing the van and the address | The look test felt like wandering without one. Looking costs time, since the clock keeps running |
| Easy, Normal and Hard | The clock is one of the things a level changes. About 42 seconds a leg felt right in the look test |
| An options screen after the title | Easy, Normal and Hard are presets. A custom game sets each thing itself: the clock, compass on or off, whether the map shows the room or the exact spot. More settings can join later |
| A plain 32K cartridge for the open-world game | Decided 2026-12-12, replacing "size is not a worry": bigger cartridges of the lab kit's kind do not run on most flash carts. About 60 rooms. Still no ARM chip |
| The map fills in as you explore | Said 2026-12-12 |
| The town has edges and does not wrap round | Michael, 2026-12-12: a wrap would be used as a short cut. At the edge the road runs off the screen and the van stops. It costs the machine nothing |
| Day and night: the Colour/B&W switch, and a line on the options screen | The switch gives the player a say. The option is CYCLE, DAY or NIGHT. The change is shown: the colours step through dusk, or a short sunset or sunrise scene that fire skips |
| An open world is the aim | The town should feel big, and worth exploring for its own sake. Parcel jobs are the first thing to do in it, not the only one |
| Not first person | Wake Diver's view moves a square at a time and suits a slow dive, not driving. Confirmed 2026-12-12: the top-down look stays |

## What the machine can draw

The 2600's video chip has no screen memory. It has six things it can draw on each TV line.

| Object | Size | Use here |
| --- | --- | --- |
| Playfield | 40 blocks across, each 4 dots wide | Buildings and roads |
| Player 0 | 8 dots wide, any picture | Your car |
| Player 1 | 8 dots wide, any picture | Traffic |
| Missile 0, Missile 1 | A dot or dash, the colour of its player | Pedestrians, or rain |
| Ball | A dot or dash, the colour of the playfield | A pedestrian, or the parcel's address |

The program can change any of them between one TV line and the next. So Player 1 can be one car near the top of the screen and a different car lower down. The limit is per line: two player pictures on any one line. This is why traffic comes to about one car a street without flicker.

The chip can also draw a player two or three times across a line, at fixed gaps. The copies share one picture and move together. A convoy of two or three cars on one street is cheap; cars that move apart from each other are not.

The chip reports when two objects touch. The car hitting a building, another car or a pedestrian costs almost no program time to detect.

## The city

A grid of rooms, each one screen. Roads are black. Buildings are blocks of playfield, coloured line by line. Districts differ by colour and by the shapes of their blocks.

A room of 12 rows takes 36 bytes if its right half mirrors or repeats its left, and 72 if the two halves differ. 256 rooms is then 9K or 18K, before colours. Rooms can share rows and colour tables to save space.

Driving off an edge shows the next room. Three rules keep this fair in a car:

- A road that leaves one room arrives in the same place in the next.
- The car is not fast enough to cross a room before the player can react.
- Traffic never sits at the edge the player comes in by.

## The game

- **Courier work.** Pick up a parcel at one address and take it to another before time runs out. Pay depends on distance and time left.
- **Money.** Buys vehicles, and perhaps fuel or repairs.
- **Vehicles.** The firm's van first, then others. Each has its own picture, top speed and handling.
- **Traffic.** One car, or one convoy, on a street. Hitting it costs time or money.
- **Pedestrians.** Dots on the pavement and at crossings. Fewer in rain.
- **Rain.** Diagonal streaks made from the missiles. Roads might be slippery.
- **Day and night.** A change of colour tables. By day the buildings are dull and the sky is light. At night the roads are black and the signs are bright.
- **Saving.** A SaveKey or AtariVox in the second joystick port keeps money, vehicles and progress. It is a small memory chip, not a processor, and Stella supports it. A password is the fallback for players without one.

## The brand

Dot & Dash is the courier firm you drive for. The manual, the box and the landing page can all use the firm's look: a delivery van with "Dot & Dash" on its side, its colours, its paperwork. The manual could be the firm's handbook for new drivers. The town has no name yet.

## It is not someone else's game

`idea.txt` names its game "NEON DISTRICT: AFTERGLOW". This game takes that file's list of features and nothing else: its own name, its own town, its own look.

*Adventure* gives the idea of rooms that flip at the edges. Nothing else comes from it. Open-city crime games set a hope the machine cannot meet and are someone else's work. Call this a courier game.

Two web searches on 2026-12-12 found no well-known game called Dot & Dash and none on the 2600. Small games on itch.io are called *Dot Dash* and *DotDash*, and *Dots and Dashes* on Steam is the pen-and-paper boxes game. *Doggone It!* is a 2600 homebrew about a delivery driver, sold by AtariAge. Its store page and six screenshots show a different game: a 4K, single-screen action game where the driver walks parcels from his truck across a yard to a customer, dodging dogs, before the truck reaches the end of the street. There are three screens, a cat that gives power-ups, and no driving, no map and no money. The two games share only the job. The searches were not a trademark check.

## Acknowledgements

The project is open source and says where its ideas came from.

- The note of features the game began from.
- *Adventure* (Atari, 1980, by Warren Robinett), for a world made of rooms that flip at the screen's edges.
- *Doggone It!* (AtariAge, code and design by Andrew Pauley), a 2600 delivery game that was here first. Its truck shows the parcels left to deliver, and each of its screens has its own colours and shapes.
- Top-down maze driving games of the arcades, for a car among coloured blocks.

`PRIOR-ART.md` is now the full list.

## Machine

- 32K cartridge to start, growing if the city needs it. Rooms live in ROM.
- The console's 128 bytes of RAM should hold the state: where you are, money, vehicles owned, the job, the clock and the weather. Add the cartridge's extra 128 bytes only if needed.
- A new kernel. The lab kit's picture is one colour and flickers at 30 Hz; this game wants the playfield and real sprites. The kit's build, test and text tools should still serve.
- The tight limits are two players a line and the time in each frame.

## Parked ideas

- **Two players.** Racing each other for the same parcels, or each on a job of their own. A second van would take the object that draws traffic, so a room with both vans in it has no traffic, or flickers. Taking turns costs nothing. One driver first.

## Open questions

1. The town's name, and whether Dot and Dash are also two characters.
2. How big is the city, and is it drawn by hand, generated, or both?
3. Do the two halves of a room differ? It doubles the room data and makes the kernel harder, but mirrored rooms may all look alike.
4. Is day and night a clock in the game, or the console's Colour/B&W switch?
5. What does a crash cost: time, money, or damage to the car?
6. Is there anything in the city besides courier work: a rival, police, something hidden to find?
7. Does the SaveKey become required, or does the game work whole without it?

## Next step

A look test, as Wake Diver had: three or four rooms, one car to drive between them, one traffic car, and the night colours. It answers whether flipping feels right in a car and whether playfield blocks read as buildings.
