# Dot & Dash: spec

**Draft 2, 2026-12-12.** This is the open-world game. The arcade game is built and lives in `../arcade/`. `../BRIEF.md` holds what is settled. Where this draft goes further than the brief it says "proposed", and nothing proposed is agreed until Michael says so.

Draft 2 follows three decisions Michael made on 2026-12-12: the view stays top-down; the cartridge is a plain 32K one that runs on every flash cart, not the lab kit's; and about 60 rooms is enough. The map fills in as the town is explored.

## The game in a paragraph

You drive for Dot & Dash, a courier firm in a small town. A job gives you an address to collect from and an address to deliver to, and a clock. You find the way with a map, give way to people, keep clear of traffic, and get paid. Pay buys better vehicles and opens more of the town. A shift runs from morning to night, the weather changes, and your progress is saved between shifts.

## Screens

Every screen is drawn by the game's own code. The lab kit's text and fine picture are not used (see "The machine").

| Screen | Drawn with | What it is for |
| --- | --- | --- |
| Title | Playfield letters and sprites, as the arcade game | The name, the van, and the courier walking to it |
| Options | The text line, eight times down the screen | Easy, Normal, Hard or Custom |
| The town | The arcade game's drawing loop | Driving |
| The map | Playfield blocks | Held fire. The rooms you have found, the van and the address |
| End of shift | The text line, several times | Parcels, pay, what you can now buy |

### The text line

The one new piece of drawing, and the first test ROM. The 2600 can show 48 fine dots in a row by placing its two players three times each, the trick behind six-digit scores. With letters 3 dots wide and a gap, that is 12 characters: `TO KILN LANE`, `PAY 40  1:25`, `CITY LIMITS`.

The line sits under the town, where the van and the car are not being drawn, so it costs them nothing. A screen of text, such as the options, is the same line drawn again and again down the screen.

Twelve characters is short. Proposed: one line under the town that changes with what is happening, and no second line. Names are kept to eight letters or so.

### Title

Proposed: the arcade game's title grown up. The name in big playfield letters. Below it a street in side view, made of playfield blocks: the depot's door on the left, the van parked on the right.

Fire starts the shift. The courier, a small sprite of two walking pictures, comes out of the door with a parcel, walks to the van and hops in, and the van pulls away off the right of the screen. About five seconds. Fire again skips it. The game then opens in the depot's room, top-down, with the van leaving the yard.

The van here is a sprite at four times its width, so it is large but blocky. The firm's name cannot be read on its side at this size; the big letters above carry the name.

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

Changing any line but SOUND turns GAME to CUSTOM. Choosing a level on GAME sets the others. MAP at SPOT shows where the address is in its room; at ROOM it shows only which room. Each line fits 12 characters: `CLOCK     45`, `WEATHER  WET`.

### The town

As the arcade game, with these changes.

- **The text line** under the picture, in place of the score and lives. It names the job. The clock stays a bar along the top, as now, because a bar is read at a glance.
- **A slightly shorter room.** The line and the gap above it take about 16 TV lines. Proposed: the town is 80 steps tall, not the arcade game's 88.
- **A compass**, when the option is on: an arrow as the line's last character, pointing one of eight ways to the address.

### The map

Held fire. The clock runs.

The map shows only the rooms the van has been in. A room found is a lit block; a room not yet found is dark. The van's room blinks, and the address's room blinks at another rate, found or not: the firm knows where the address is, even if you have never driven there.

Proposed: the town is 10 rooms across and 6 down. The playfield is 40 blocks wide, so each room is 3 blocks with a gap of 1. A district's rooms take its colour, so the map shows the districts as they are found. This costs 8 bytes of memory, one bit a room.

Proposed for later: the block shows which sides have a road out, once there is room in the cartridge to hold that.

### End of shift

Lines of text: parcels delivered, parcels lost, pay, the total, and one line saying what the total now buys. Fire goes back to the title.

## The rules

### The town

Proposed: 60 rooms, 10 across by 6 down, in four districts of 15. Each district has its own colours and its own kind of block: the Docks (long sheds), Old Town (small crooked blocks), the Works (big blocks, few streets) and the Heights (houses in rows). The depot is in Old Town. Names are placeholders.

Rooms are text drawings, as in the look test, and the tool that checks roads meet at the edges stays. It also cuts the alleys and gaps.

Every room keeps the look test's rules: a road that leaves one room arrives on road in the next, the van cannot cross a room faster than the player can react, and traffic never starts at the edge the van comes in by.

Rooms stay mirrored for now (see "Mirrored rooms" below).

**City limits.** The town does not wrap round (settled 2026-12-12). At its edge the road runs off the screen and the van stops, as a road out of town would look. The rules refuse the move; the drawing loop does nothing extra. The look test does this now. The text line can say CITY LIMITS.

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

Proposed: mirrored, with three cheap ways to hide it. With 60 rooms, variety comes from the number of rooms.

1. **Copied rooms among the mirrored ones.** The machine can repeat the left half on the right without turning it over, at no cost, room by room. The room tool already checks that the roads still meet.
2. **Two colours across** (test ROM 3). The halves share shapes but not colours.
3. **One edge that differs.** Changing only the outermost four blocks on the right takes two timed changes a line, not six. That is enough for a room open on one side only: a T-junction, or a real edge of town. Untested; it joins test ROM 3.

### Jobs

- A job is two addresses in different rooms. Nearby at first, further as the shift goes on.
- Pay is a flat fee, plus a little for each room between the two addresses, plus a little for each second left on the clock.
- If the clock runs out the parcel is lost: no pay, and another job is offered.
- Each address has a name of about eight letters, shown on the text line. Proposed: about 40 named addresses across the town.
- Each room has one or two addresses. An address is the dash, blinking, at the end of a side street or in a lane. In its room nobody crosses the road.

### People, traffic, weather

- **People.** Two dots on the pavements and a dash crossing, as now. Proposed: they come out of alleys and go into them, so they do not all walk from edge to edge. The van cannot move while it touches one. No one is ever hurt.
- **Traffic.** One car on the main road, or a convoy of two or three on BUSY. A bump costs time: the car backs off and the van sits still a moment. Proposed: no money lost and no damage, so a bad driver is slow, not ruined.
- **Rain.** Streaks made from the two missiles, so in rain only the dash is left to be a person. Proposed: in rain the van takes a few dots longer to stop.
- **Day and night.** Settled 2026-12-12: the Colour/B&W switch turns day to night and back, and the DAYLIGHT option sets CYCLE, DAY or NIGHT. On CYCLE a shift is four parts, morning, day, dusk and night, each with its own colours, and the change is seen: the colours step through dusk a line at a time, or a short scene in the title's street shows the sky's colours going down, which fire skips. Proposed: a shift lasts about eight minutes.

### Money and vehicles

All proposed.

| Vehicle | Speed | Size | Carries | Notes |
| --- | --- | --- | --- | --- |
| The van | Middling | As now | 1 parcel | Where you start |
| The scooter | Fast | Narrow enough for the alleys | 1 parcel | Short cuts through alleys. Dropped 2026-12-15: being small and fast is enough |
| The lorry | Slow | Wide | 3 parcels | Three deliveries from one collection |

The scooter changes how the town is read, because the alleys become roads for it. The lorry changes the job. A vehicle is chosen at the depot at the start of a shift.

Money also opens districts: the firm starts with a permit for Old Town only, and buys the others. Jobs stay inside the districts it holds.

### How it ends

Proposed: it does not. The firm grows: one district to four, one vehicle to three, and a rank on the end-of-shift screen from TRAINEE to PARTNER. The last rank is the nearest thing to winning.

### Saving

Proposed: a SaveKey or AtariVox in the second joystick port keeps money, vehicles, districts, rank, the rooms found and the options. It works with any cartridge. Without one the game plays whole, for one sitting: everything is kept until the console is switched off.

A password is the other way, as Long Haul and Last Spur use. The rooms found alone are 60 bits, which makes a password long. Proposed: SaveKey only.

### Sound

One channel for the van's engine, pitched by speed. The other for everything else: the bump, the shout, collected, delivered, lost, and the ping that says the address is in this room.

## The open world

Settled 2026-12-12: the town should feel big and worth exploring for its own sake. These are Michael's ideas from that day, with what each costs. None is agreed in detail. Most are rules and words, which is why the text line matters.

| Idea | What it needs |
| --- | --- |
| Just exploring | A town with things to notice, and a map that fills in as you find them. Michael, 2026-12-12 |
| A choice of parcels, some paying more | Words: two jobs offered at the depot, near and cheap or far and dear |
| Promotion, and carrying more than one parcel | A number and a rank. The van need not look bigger |
| A rival courier | A second van that takes the traffic car's place in the room it is in, or only a dot on the map and a line of words: RIVAL GOT THERE FIRST. Money totals compared at the end of the shift |
| Police | A count of bumps and of people crowded. Past a limit a police car stops you and the clock runs while the words explain |
| Something hidden: rumours of treasure, the sewers | Clues as words at a delivery. The sewers are more rooms in other colours, reached from a few places. The long quest over the shifts |
| A crime boss's parcels | Jobs that pay more and draw the police. A choice with a cost, told in words |

## Two games

Agreed 2026-12-12: two games, the arcade one first. It is built.

1. **Dot & Dash**, the arcade game. The look test tidied up: an 8K cartridge with no kit, bars and no words, a small town that wraps round (Michael, 2026-12-12: at four rooms a city limit looked like a street you could not take, and wrapping also keeps traffic simple), a score, and a clock that gets shorter with each delivery until a parcel is lost. Finished soon, and it runs on any cartridge board.
2. **The open world**, this document. It could carry the town's name, as in Dot & Dash: Blinkertown.

The first is the second's opening milestone done properly: the same rooms tool, drawing loop, people and traffic.

## The machine

Decided 2026-12-12: a plain 32K cartridge, top-down, with the arcade game's own drawing code. No ARM chip.

- **Cartridge.** Proposed: the kind called F4SC. Eight banks of 4K, switched by the game, and 128 bytes of extra memory in the cartridge. It is an old Atari format that every flash cart and emulator runs. The arcade game is its 8K cousin.
- **Why not the lab kit.** The kit needs the 3E kind of cartridge, which most flash carts refuse at the sizes the kit uses. The kit's ready-made text screens (24 letters a line) and fine picture (96 dots across, one colour) go with it. This game draws its own words, 12 letters a line, and its own pictures in playfield blocks and sprites. The kit's test tools can still be used.
- **Memory.** In the town test the console's 128 bytes hold the game and the text line, and the cartridge's 128 hold the room being shown (60), the map (36) and the line's letters (12). That leaves 20 in the cartridge and about 30 in the console for money, rank, vehicle, districts, the shift's clock and the job. It is enough, but not roomy.
- **Banks.** The town test uses three of the eight: the drawing loop and colours, the rules, and the town. Because rooms are read from memory, the loop is not copied into each bank. Five banks are free for the title, options, jobs, names, sound and more rules.
- **The limit that matters** is still the five moving objects: two players, two missiles and the ball.

### Will 60 rooms fit?

Not as the arcade game stores them. It keeps four tables of 96 entries for each room, 384 bytes, so that the drawing loop does no sums. Five banks would hold about 45 rooms that way.

A room is really 20 rows of 3 bytes: 60 bytes, with colours shared across a district. Stored that way, 60 rooms take 3,600 bytes, and 200 would fit. On entering a room the game copies its 60 bytes into the cartridge's extra memory, and the drawing loop looks each row up there. Test ROM 2 proved this on 2026-12-12: the lookup costs one cycle a step, and the loop had four to spare. So 60 rooms fit, and the number of rooms is now a question of how many are worth drawing.

### What the sibling projects say

Found on 2026-12-12 by reading the lab kit's manual and the shared design notebook (`../atari-game-design`).

- **Big 3E cartridges do not run on most flash carts.** The notebook's hardware table says one common flash cart refuses 3E over 64K and another is doubtful even at 32K, and that Long Haul is capped at 32K "for the most machines". This decided the cartridge.
- **The open-world pattern** in the notebook's `PATTERN.md`: a seeded layer and 20 to 24 hand-written places, one signature rule and a story that breaks it, test ROMs, then a model in Python played by hundreds of simulated players, then the ROM. Proposed: follow it. The model would prove that every address can be reached and that pay and prices make a game of sensible length.
- **Gridlock '84**, an earlier idea in the notebook's `IDEAS.md`: a top-down neon city with districts, police heat, a searchlight made from the ball or a missile, and sound as a police scanner. Dot & Dash's police idea could borrow the scanner.
- The kit's limits (its 128-line picture, its memory cleared between rooms, no SaveKey support) no longer apply.

## Three test ROMs first

1. **The text line.** Twelve characters under the arcade game's town, changing as the van collects and delivers. **Built 2026-12-12, in `../text-test/`.** It holds 262 lines and the words change with the job. It takes 34 bytes of memory and 16 TV lines of town. Whether it can be read on a television and whether 12 characters is enough are for Michael to judge by playing.
2. **Sixty rooms.** The room tool makes a town of 10 by 6 from a handful of drawings, stored by row. The van drives all of it, with city limits, and the map fills in. **Built 2026-12-12, in `../town-test/`.** Sixty rooms take 3,600 bytes, and one drawing loop serves them all by reading the room from the cartridge's extra memory. Every frame holds 262 lines. Whether it feels like a town is for Michael to judge by playing.
3. **Two colours across.** Change the playfield's colour once in mid-line, with the join hidden in a road. If it works, the two halves of a room can differ in colour and the mirror shows less.

## Milestones

1. The three test ROMs.
2. Jobs in the town: named addresses, the map, the clock, pay as a number. **Built 2026-12-12, in `../open-world/`**, across all four districts, not one. Michael chose to skip test ROM 3 for now. Checked by program; the clocks and the pay are first guesses for him to judge by playing.
3. Title, options and end of shift. The three levels and Custom. **Built 2026-12-12.** The options have five lines, not eight: COMPASS, TRAFFIC and WEATHER wait until they do something. CLOCK is LONG, NORMAL, SHORT or OFF and scales the distance-based clock Michael called fair. MAP is ON or OFF for the address's mark. A shift is eight minutes; Select ends it early. See `../open-world/README.md`.
4. Shift: the four times of day, rain, people in the alleys. **Built 2026-12-12.** Four parts of two minutes with a one-second fade; rain as two drops with a slide of five dots; the pavement people use the lanes. WEATHER and LIGHT CYCLE are on the options. See `../open-world/README.md`.
5. Money: vehicles and districts. The other three districts. **Built 2026-12-13.** A depot screen after the options: the bank, the vehicle to take, and the scooter, the lorry and three permits to buy. The firm starts with the van and Old Town. The scooter is small and fast but has no alleys to use yet; the lorry is big and slow and carries three. Rank goes by what the firm has bought. Prices are first guesses. See `../open-world/README.md`.
6. Saving. The manual, as the firm's second handbook. **Built 2026-12-13.** A SaveKey or AtariVox keeps the options, the bank, what the firm owns and the vehicle last taken: twelve bytes. Not the rooms found, which start blank each shift. Fire held at switch-on starts afresh. The handbook is `../site/handbook-2.html`. Saving is checked against a model of the chip, not yet a real one.

## How it is tested

- Every build runs without a window and must keep 262 TV lines a frame.
- Scripted drives, as the look test used: hold a direction, watch the room, the job and the pay change.
- The room tool refuses a town whose roads do not meet. Proposed addition: it also proves every address can be reached from the depot in each vehicle.
- A model of the game in Python, played by many simulated drivers, before the rules go into the ROM.
- Michael plays each milestone in Stella. The look test showed that feel is found only by playing.

## Questions

1. **How long a line?** Is 12 characters enough, or should the line flicker between two halves to show 24? Test ROM 1 answers by reading it.
2. **How big?** 60 rooms in four districts is proposed, if test ROM 2 shows they fit.
3. **What does a bump cost?** Proposed: time only.
4. **Vehicles.** Are the scooter and the lorry the right two? Is choosing at the depot right, or should the vehicle change when bought?
5. **Is there an end?** Proposed: no, only ranks.
6. **Saving.** SaveKey only, or a password as well?
7. **Which open-world ideas first?** The rival, the police, the sewers and the crime boss are each a milestone's work.
8. **Names.** The town: Blinkertown and Flicker City are Michael's ideas of 2026-12-12, leaning into the machine. The districts, the streets, and whether Dot and Dash are people.
