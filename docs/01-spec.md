# Dot & Dash: spec

**Draft, 2026-12-12.** Written after the look test (`../look-test/README.md`). `../BRIEF.md` holds what is settled. Where this draft goes further than the brief it says "proposed", and nothing proposed is agreed until Michael says so. The questions at the end are the ones that change the most.

## The game in a paragraph

You drive for Dot & Dash, a courier firm in a small town. A job gives you an address to collect from and an address to deliver to, and a clock. You find the way with a map, give way to people, keep clear of traffic, and get paid. Pay buys better vehicles and opens more of the town. A shift runs from morning to night, the weather changes, and your progress is saved between shifts.

## Screens

| Screen | Drawn with | What it is for |
| --- | --- | --- |
| Title | The lab kit's fine picture | The name, the van, and the courier walking to it |
| Options | The lab kit's text | Easy, Normal, Hard or Custom |
| The town | A new playfield kernel, as in the look test | Driving |
| The map | The lab kit's fine picture | Held fire. The whole town, the van and the address |
| End of shift | The lab kit's text | Parcels, pay, what you can now buy |

### Title

Wake Diver's title is drawn with the lab kit's picture: 96 dots by 80, in one colour, finer than the playfield's 40 blocks. That is the "different resolution". Its diver's descent and walk are ready-made pictures shown one after another.

Proposed for this game, in the same picture:

- A side view of a street. The depot's door is on the left. The van is parked on the right with DOT & DASH on its side. The kit's letters are 3 dots wide, so the name is 40 dots long and fits a van of about 56. This is the one place in the game where the van's livery can be read.
- Fire starts the shift. The courier comes out of the door with a parcel, walks to the van, hops up into the cab, and the van pulls away off the right of the screen. About five seconds. Fire again skips it.
- The game then opens in the depot's room, top-down, with the van leaving the yard.

### Options

A list on its own screen, after the title. Up and down choose a line, left and right change it.

| Line | Choices | Easy | Normal | Hard |
| --- | --- | --- | --- | --- |
| GAME | EASY, NORMAL, HARD, CUSTOM | | | |
| CLOCK | 60, 45, 30 seconds a leg, or OFF | 60 | 45 | 30 |
| COMPASS | ON, OFF | ON | OFF | OFF |
| MAP | SPOT, ROOM, OFF | SPOT | SPOT | ROOM |
| TRAFFIC | LIGHT, BUSY | LIGHT | BUSY | BUSY |
| WEATHER | DRY, CHANGING, WET | DRY | CHANGING | CHANGING |
| DAYLIGHT | CYCLE, DAY, NIGHT | CYCLE | CYCLE | CYCLE |
| SOUND | ON, OFF | | | |

Changing any line but SOUND turns GAME to CUSTOM. Choosing a level on GAME sets the others. MAP at SPOT shows where the address is in its room; at ROOM it shows only which room. The list now has eight lines and one page of the kit's text holds seven, so one line must go or the list takes two pages. Wake Diver put its menu on the title, one line at a time; a full list suits this game's larger number of settings.

### The town

As the look test, with these changes.

- **Words under the picture.** The kit keeps two lines of text below a kernel of the game's own. Proposed: the upper line names the job, `COLLECT 14 KILN LANE` or `DELIVER 3 TANNERY ROW`, and the lower shows money and the clock as numbers. Addresses with names make it a courier's job and give the map something to say.
- **A shorter room.** The kit gives a kernel of its own 128 TV lines, not the look test's 192. A room becomes 16 rows of 8 lines, not 24: the main road and six rows each side. Test ROM 1 below finds out whether that still feels like a town.
- **A compass**, when the option is on: an arrow at the end of the lower line of text, pointing one of eight ways to the address.

### The map

Held fire, as in the look test. The kit's picture is fine enough to draw each room's streets in miniature: with the town at 8 rooms by 8, a room is 12 dots by 8. The van's dot blinks, and the address blinks at another rate. The town stands still and the clock runs.

### End of shift

Text: parcels delivered, parcels lost, pay, the total, and one line saying what the total now buys. Fire goes back to the title.

## The rules

### The town

Proposed: 64 rooms, 8 by 8, in four districts of 16. Each district has its own colours and its own kind of block: the Docks (long sheds), Old Town (small crooked blocks), the Works (big blocks, few streets) and the Heights (houses in rows). The depot is in Old Town. Names are placeholders.

Rooms are text drawings, as in the look test, and the tool that checks roads meet at the edges stays. It also cuts the alleys and gaps.

Every room keeps the look test's rules: a road that leaves one room arrives on road in the next, the van cannot cross a room faster than the player can react, and traffic never starts at the edge the van comes in by.

Rooms stay mirrored for now (see "Mirrored rooms" below).

**City limits.** The town does not wrap round (settled 2026-12-12). At its edge the road runs off the screen and the van stops, as a road out of town would look. The rules refuse the move; the drawing loop does nothing extra. The look test does this now. The words under the picture can say CITY LIMITS.

### Mirrored rooms

The right half of a room is the left half turned over. The machine does this by itself.

| | Mirrored | Halves that differ |
| --- | --- | --- |
| Drawing time | None | Six timed changes on every TV line. The look test's loop has no time for them with five things moving |
| Room data and drawing work | Half | All of it |
| Learning the town | Easier: half as much to remember | Harder, and more like a real place |
| Landmarks | Always in pairs | One tower, one park, one river bank |
| Streets | Every side road has a twin, and a room open to the east is open to the west, so the town leans towards a regular grid | Any shape: T-junctions, one-way-out rooms, a coast |
| Addresses | Each has a twin across the room. The map's SPOT setting says which | No twins |

Proposed: mirrored, with three cheap ways to hide it. With 64 rooms or more, variety comes from the number of rooms.

1. **Copied rooms among the mirrored ones.** The machine can repeat the left half on the right without turning it over, at no cost, room by room. The room tool already checks that the roads still meet.
2. **Two colours across** (test ROM 3). The halves share shapes but not colours.
3. **One edge that differs.** Changing only the outermost four blocks on the right takes two timed changes a line, not six. That is enough for a room open on one side only: a T-junction, or a real edge of town. Untested; it joins test ROM 3.

### Jobs

- A job is two addresses in different rooms. Nearby at first, further as the shift goes on.
- Pay is a flat fee, plus a little for each room between the two addresses, plus a little for each second left on the clock.
- If the clock runs out the parcel is lost: no pay, and another job is offered.
- Each room has two or three addresses. An address is the dash, blinking, at the end of a side street or in a lane. In its room nobody crosses the road.

### People, traffic, weather

- **People.** Two dots on the pavements and a dash crossing, as now. Proposed: they come out of alleys and go into them, so they do not all walk from edge to edge. The van cannot move while it touches one. No one is ever hurt.
- **Traffic.** One car on the main road, or a convoy of two or three on BUSY. A bump costs time: the car backs off and the van sits still a moment. Proposed: no money lost and no damage, so a bad driver is slow, not ruined.
- **Rain.** Streaks made from the two missiles, so in rain only the dash is left to be a person. Proposed: in rain the van takes a few dots longer to stop.
- **Day and night.** Settled 2026-12-12: the Colour/B&W switch turns day to night and back, and the DAYLIGHT option sets CYCLE, DAY or NIGHT. On CYCLE a shift is four parts, morning, day, dusk and night, each with its own colours, and the change is seen: the colours step through dusk a line at a time, or a short scene in the title's picture shows the sun going down, which fire skips. Proposed: a shift lasts about eight minutes.

### Money and vehicles

All proposed.

| Vehicle | Speed | Size | Carries | Notes |
| --- | --- | --- | --- | --- |
| The van | Middling | As now | 1 parcel | Where you start |
| The scooter | Fast | Narrow enough for the alleys | 1 parcel | Short cuts through alleys |
| The lorry | Slow | Wide | 3 parcels | Three deliveries from one collection |

The scooter changes how the town is read, because the alleys become roads for it. The lorry changes the job. A vehicle is chosen at the depot at the start of a shift.

Money also opens districts: the firm starts with a permit for Old Town only, and buys the others. Jobs stay inside the districts it holds.

### How it ends

Proposed: it does not. The firm grows: one district to four, one vehicle to three, and a rank on the end-of-shift screen from TRAINEE to PARTNER. The last rank is the nearest thing to winning.

### Saving

A SaveKey or AtariVox in the second joystick port keeps money, vehicles, districts, rank and the options. Without one the game plays whole, for one sitting: everything is kept until the console is switched off.

### Sound

One channel for the van's engine, pitched by speed. The other for everything else: the bump, the shout, collected, delivered, lost, and the ping that says the address is in this room.

## The open world

Settled 2026-12-12: the town should feel big and worth exploring for its own sake. These are Michael's ideas from that day, with what each costs. None is agreed in detail. Most are rules and words, which is why the two lines of text matter.

| Idea | What it needs |
| --- | --- |
| Just exploring | A big town with things to notice. Rooms and ROM, which are cheap |
| A choice of parcels, some paying more | Words: two jobs offered at the depot, near and cheap or far and dear |
| Promotion, and carrying more than one parcel | A number and a rank. The van need not look bigger |
| A rival courier | A second van that takes the traffic car's place in the room it is in, or only a dot on the map and a line of words: RIVAL GOT THERE FIRST. Money totals compared at the end of the shift |
| Police | A count of bumps and of people crowded. Past a limit a police car stops you and the clock runs while the words explain |
| Something hidden: rumours of treasure, the sewers | Clues as words at a delivery. The sewers are more rooms in other colours, reached from a few places. The long quest over the shifts |
| A crime boss's parcels | Jobs that pay more and draw the police. A choice with a cost, told in words |

## Two games

Proposed 2026-12-12, for Michael to decide.

1. **Dot & Dash**, the arcade game. The look test tidied up: an 8K cartridge with no kit, bars and no words, a small town that wraps round (Michael, 2026-12-12: at four rooms a city limit looked like a street you could not take, and wrapping also keeps traffic simple), a score, and a clock that gets shorter with each delivery until a parcel is lost. Finished soon, and it runs on any cartridge board.
2. **The open world**, on the lab kit, with everything above. It could carry the town's name, as in Dot & Dash: Blinkertown.

The first is the second's opening milestone done properly: the same rooms tool, kernel, people and traffic. The risk is two things to finish. The arcade game is small enough to finish first.

## The machine

- **Cartridge.** Proposed: the lab kit's 3E cartridge, as Wake Diver uses. ROM in 2K slices, 1K banks of RAM, no processor. The kit brings the fine picture, the text, the menu, the build and the tests. Size is not a worry: Wake Diver grew to 256K.
- **Rooms.** Each room's tables hold the playfield and colour for every two-line step, as in the look test, so the kernel counts nothing. At 64 steps that is about 320 bytes a room with its four sets of colours shared where they can be. A slice holds its own copy of the kernel and four or five rooms. 64 rooms is about 16 slices, 32K.
- **RAM.** The look test uses about 70 of the console's 128 bytes. The game adds money, the shift, the vehicle, the districts and the job's two addresses: perhaps 20 more. The map and title live in the kit's cartridge RAM.
- **The limit that matters** is still the five moving objects: two players, two missiles and the ball.

I have read the kit's manual on its cartridge, picture, text and custom kernels. I have not read its code, so the fit is a plan to be tested, which is the first test ROM's job.

### What the sibling projects say

Found on 2026-12-12 by reading the lab kit's manual and the shared design notebook (`../atari-game-design`). Each changes something above, and none is yet worked into this draft.

- **Big 3E cartridges do not run on most flash carts.** The notebook's hardware table says one common flash cart refuses 3E over 64K and another is doubtful even at 32K, and that Long Haul is capped at 32K "for the most machines". So "size is not a worry" is true in an emulator and false on consoles. The arcade game's 8K F8 runs everywhere.
- **The kit clears a room's memory when you leave it.** A room gets 86 bytes, and opening the map or a text screen is leaving the room. Money and the job would have to be copied to a cartridge RAM bank and back, which the kit does not yet do for a game.
- **The kit's own kernel rules.** A kernel of the game's own gets exactly 128 lines, may not use the stack (the look test's loop borrows it to switch the people on), and must leave the players as it found them. The ball is the kit's cursor.
- **Work is cut into units** that must each fit a slice of the frame's spare time. Traffic, people and the job would each be a unit.
- **No SaveKey support in the kit.** Saving would be new work. Long Haul and Last Spur both use a password of 80 bits or fewer.
- **The kit's fine picture is 96 by 64**, with the two lines of text under it, not 96 by 80. It flickers at 30 Hz unless the cartridge asks for scanlines.
- **The open-world pattern** in the notebook's `PATTERN.md`: a seeded layer and 20 to 24 hand-written places, one signature rule and a story that breaks it, test ROMs, then a model in Python played by hundreds of simulated players, then the ROM.
- **Gridlock '84**, an earlier idea in the notebook's `IDEAS.md`: a top-down neon city with districts, police heat, a searchlight made from the ball or a missile, and sound as a police scanner. Dot & Dash's police idea could borrow the scanner.

The first of these may decide the cartridge. A 32K cartridge of a plain kind (F4, with or without its 128 bytes of RAM) holds about 60 rooms at 320 bytes each with room to spare for rules, runs on every flash cart, and keeps the look test's own frame, at the cost of the kit's text and fine picture.

## Three test ROMs first

1. **The town inside the kit.** The look test's kernel as a kit room: 128 lines of town, two lines of text under it. Does a 16-row room still feel like a town? Do the words earn their place? If not, the game keeps the look test's own frame, 192 lines and bars, and uses the kit only for the title, options and map.
2. **The title.** The street, the van with its name, the walk and the hop, in the kit's picture.
3. **Two colours across.** Change the playfield's colour once in mid-line, with the join hidden in a road. If it works, the two halves of a room can differ in colour and the mirror shows less.

## Milestones

1. The three test ROMs.
2. One district: 16 rooms, jobs with named addresses, the map, the clock, pay as a number.
3. Title, options and end of shift. The three levels and Custom.
4. Shift: the four times of day, rain, people in the alleys.
5. Money: vehicles and districts. The other three districts.
6. Saving. The manual, as the firm's handbook for new drivers.

## How it is tested

- Every build runs without a window and must keep 262 TV lines a frame.
- Scripted drives, as the look test used: hold a direction, watch the room, the job and the pay change.
- The room tool refuses a town whose roads do not meet. Proposed addition: it also proves every address can be reached from the depot in each vehicle.
- The kit's 6507 model for anything the scripted drives cannot reach.
- Michael plays each milestone in Stella. The look test showed that feel is found only by playing.

## Questions

1. **The kit, and a shorter room.** Is 128 lines of town with words under it better than 192 lines with bars? Test ROM 1 answers by playing.
2. **One game or two?** See "Two games".
3. **How big?** 64 rooms in four districts is proposed. The brief mentioned 256.
4. **What does a bump cost?** Proposed: time only.
5. **Vehicles.** Are the scooter and the lorry the right two? Is choosing at the depot right, or should the vehicle change when bought?
6. **Is there an end?** Proposed: no, only ranks.
7. **Names.** The town: Blinkertown and Flicker City are Michael's ideas of 2026-12-12, leaning into the machine. The districts, the streets, and whether Dot and Dash are people.
