# Dot & Dash, the open-world game

Milestone 2 of the spec (`../docs/01-spec.md`): jobs in the town. This is the first build that plays like the open-world game. It is the town test with the firm's work added: named addresses, a clock, and pay. A 32K cartridge of the kind called F4SC, with no ARM chip.

![A job, a payment, and the map with the cash](job-paid-map.png)

## Play

```
make run     play it in Stella
make check   run it without a window and count the TV lines
```

| Control | In Stella | Does |
| --- | --- | --- |
| Stick | Arrow keys | Drive |
| Fire, held | Space | The map, and the cash so far |
| Colour/B&W switch | F3 colour, F4 B&W | Night, day |
| Reset | F2 (Fn+F2 on a Mac laptop) | Start again |

## The game so far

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

## Known gaps

- Money buys nothing yet. Vehicles, districts to unlock and ranks are milestone 5.
- No title, no options, no end of shift. Those are milestone 3.
- The count of rooms found is kept but no longer shown.
- Choosing the next address is done after the picture is drawn, because it takes too long to do before. It is capped at sixteen tries.

## Fixed on the way

A line meant to keep the text loop inside one page of memory put its padding in the middle of running code once the code grew, and the game restarted itself every frame. The padding now goes before the routine. The text test and the town test had the same line and are fixed too; neither had shown the fault.
