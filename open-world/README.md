# Dot & Dash, the open-world game

Milestones 2 and 3 of the spec (`../docs/01-spec.md`): jobs in the town, with a title, options and an end to the shift. Named addresses, a clock, pay, a map that shows the roads. A 32K cartridge of the kind called F4SC, with no ARM chip.

![The title, the options, the courier walking to the van, and the end of the shift](front-screens.png)

![A job, a payment, and the map with the cash](job-paid-map.png)

## Play

```
make run     play it in Stella
make check   run it without a window and count the TV lines
```

| Control | In Stella | Does |
| --- | --- | --- |
| Stick | Arrow keys | Drive. On the options, up and down choose a line, left and right change it |
| Fire | Space | On the title and the options: go on. Driving, held: the map, and the cash so far |
| Colour/B&W switch | F3 colour, F4 B&W | Turns the LIGHT option over: night to day, or day to night |
| Select | F1 (Fn+F1 on a Mac laptop) | Knock off early: straight to the end of the shift |
| Reset | F2 (Fn+F2 on a Mac laptop) | Back to the title |

## The game so far

- **Title.** The name, the depot and the van. Fire goes to the options.
- **Options.** Five lines. GAME is EASY, NORMAL or HARD, and sets the lines below it; changing CLOCK or MAP MARK by hand turns it to CUSTOM.

| Line | Choices | Easy | Normal | Hard |
| --- | --- | --- | --- | --- |
| CLOCK | LONG (a third longer), NORMAL, SHORT (a quarter shorter), OFF | LONG | NORMAL | SHORT |
| MAP MARK | ON: the map blinks the address's room and shows its roads. OFF: it does not | ON | ON | OFF |
| LIGHT | NIGHT, DAY | | | |
| SOUND | ON, OFF | | | |

- **Leaving.** Fire on the options, and the courier walks from the depot to the van and it drives off. About three seconds. Fire skips it.
- **The shift** is eight minutes. When the time is up with a parcel aboard, the line says `LAST JOB` and the shift ends when that parcel is delivered or lost. Otherwise it ends at once.
- **End of shift.** Parcels delivered and lost, the shift's pay, the total over every shift since the console was switched on, and a rank by the total: TRAINEE, DRIVER from 100, SENIOR from 300, PARTNER from 600. Fire goes back to the title. The options and the total are kept; nothing is saved when the console is switched off.

The spec's COMPASS, TRAFFIC and WEATHER lines are left off the options until they do something, in milestone 4. The spec's CLOCK was a number of seconds a leg; here the clock still depends on the distance, and the option stretches or shrinks it.

- The line under the picture gives the job: `GET BUTCHER`, then, with the parcel aboard, ` TO CHAPEL`.
- There are 40 addresses, ten in each district. `addresses.txt` lists them and `town.png` shows each as a white mark. An address is a blinking dash on a side street, and a soft ping sounds while you are in its room.
- The bar along the top is the clock: yellow to collect, green to deliver, red when short. A longer trip gets a longer clock, from about 23 seconds for the room next door to 79 for the far side of town.
- A delivery pays 2, and 2 for each room of the trip by road, and 1 for each fifth of the clock left. The line says `PAID 11`. The trip is the shortest drive from where the parcel was collected, so a delivery that has to go round pays for the detour. The clock is still set by the straight distance, so those jobs are tight.
- If the clock runs out the line says `TOO LATE` and the firm offers another job. Nothing else is lost. There are no lives and no end.
- Jobs start near, within two rooms, and reach one room further for every two deliveries.
- Hold fire for the map. The van's room blinks slowly and the address's room blinks fast, whether or not you have found it yet. The line shows the cash. The clock keeps running.
- The map shows the roads. A thin line joins a room to each room it has a road to: across along the main road, and up or down where a side street goes through. Not every room has a road to the room above or below, so the way to an address may go round. The address's room shows its roads even before you have found it.

![The map at the start, and with every room found](map-roads.png)

The first job shows why. The butcher is in the room below the depot, but no road joins them: the way is left, down, and right again.
- Entering a district names it on the line for a moment.

Questions for the player: are the clocks fair? Is the address easy enough to find once you are in its room? Does the pay feel like anything yet, with nothing to spend it on?

## What was checked, 2026-12-12

These are the program checks. Michael plays each build in Stella; his notes go in the spec.

- Every frame is 262 TV lines, in play, with the map up, and on the frames where a job changes.
- A test build (`make build/testjob.bin`) stands the address on the main road in every room. A scripted drive in it collected and delivered five times: the job changed each time, pay was 9, then 11, and the cash rose.
- The town tool places each address where three rows of road meet, four blocks wide, so a van driving along the street runs onto it. No scripted drive has yet reached an address in the real build; that is for a person to try.

- A program drove the van's exact shape everywhere it can go: it reaches all 60 rooms and can touch all 40 addresses.
- The map keeps 262 lines with three rooms found and with all sixty found (`make build/testfull.bin`). Its road lines were compared with the town's rooms for the first two rows.

- Pay by road: in the test build three deliveries were compared with the road table. They paid 9, 11 and 13, which is what the table gives for trips of 1, 2 and 3 rooms with a full clock.

- Title, options and end of shift: every frame is 262 lines on each screen. Scripted runs chose options and saw them work in the game: SHORT made the first clock a quarter shorter, LONG a third longer, OFF stopped it, DAY changed the sky, and HARD set SHORT and MAP MARK OFF.
- A test build with a shift of seven seconds (`make build/testshift.bin`) reached the end screen. With the address on the main road as well, it showed 7 delivered, pay 85 and total 85.
- Handing over between the screens and the game gives one frame a few lines long, by the checker's count: one line going to the title or the end screen, and a dark frame on the way into the game.
- Not tested by program: the Select switch (the checker cannot press it), LAST JOB, SOUND OFF, and what the map looks like with MAP MARK OFF.

## Known gaps

- Money buys nothing yet. Vehicles, districts to unlock and ranks are milestone 5.
- The title's street is plain: a block for the depot, a blocky van, a small courier.
- Nothing shows how much of the shift is left.
- The count of rooms found is kept but no longer shown.
- Choosing the next address is done after the picture is drawn, because it takes too long to do before. It is capped at sixteen tries.

## Fixed on the way

A line meant to keep the text loop inside one page of memory put its padding in the middle of running code once the code grew, and the game restarted itself every frame. The padding now goes before the routine. The text test and the town test had the same line and are fixed too; neither had shown the fault.
