# Dot & Dash, the open-world game

Milestones 2 to 4 of the spec (`../docs/01-spec.md`): jobs in the town, with a title, options, a shift that runs from morning to night, rain, and an end to the shift. Named addresses, a clock, pay, a map that shows the roads. A 32K cartridge of the kind called F4SC, with no ARM chip.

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
| Fire | Space | On the title and the options: go on. At the depot: buy the line, or on TAKE drive off. Driving: press for the map and the cash so far, press again to close it. With the map up, stick right and left turn the ledger's pages |
| Colour/B&W switch | F3 colour, F4 B&W | B&W turns the light to its opposite: day to night, morning to dusk |
| Select | F1 (Fn+F1 on a Mac laptop) | Knock off early: straight to the end of the shift |
| Reset | F2 (Fn+F2 on a Mac laptop) | Back to the title |

## The game so far

- **Title.** The name, the depot and the van. Fire goes to the options.
- **Options.** Seven lines, with no heading. GAME is EASY, NORMAL or HARD, and sets the four lines below it; changing CLOCK, MAP MARK, WEATHER or TOWN by hand turns it to CUSTOM.

| Line | Choices | Easy | Normal | Hard |
| --- | --- | --- | --- | --- |
| CLOCK | LONG (a third longer), NORMAL, SHORT (a quarter shorter), OFF | LONG | NORMAL | SHORT |
| MAP MARK | ON: the map blinks the address's room and shows its roads. OFF: it does not | ON | ON | OFF |
| WEATHER | DRY, VARY (it may turn every half minute or so), WET | DRY | VARY | VARY |
| TOWN | Who else is about. BOTH: the police and Pronto. PRONTO: no police. POLICE: no Pronto. QUIET: neither | PRONTO | BOTH | BOTH |
| LIGHT | CYCLE (morning, day, dusk, night), DAY, NIGHT | | | |
| SOUND | ON, OFF | | | |

- **Leaving.** Fire on the options, and the courier walks from the depot to the van and it drives off. About three seconds. Fire skips it.
- **The day.** On LIGHT CYCLE the shift is four parts of two minutes: morning, day, dusk and night. Each has its own colours. A change fades in over a second and the line names it: `MIDDAY`, `DUSK`, `NIGHT`.

![The options, and the town at three parts of the day, each caught part way through its fade](day-parts.png)

- **Rain.** The people on the pavements go indoors and rain falls in their place, with a hiss: two dashed columns each frame, in new places every time, so it reads as rain all over the screen.

![Rain](rain.png)

  Still on rain: On a wet road the van slides on five dots after you let go of the stick. The line says `RAIN` and `RAIN STOPS`.
- **People.** Four walk the pavements, two each way. The console has only two missiles to draw them with, so two are shown one frame and the other two the next; they flicker a little. Now and then one turns up a lane and is gone, and later comes out of a lane somewhere along the road. Every person is the same size, 2 dots wide and two steps tall, the one crossing the road included; the address keeps its wide dash.
- **The shift** is eight minutes. When the time is up with a parcel aboard, the line says `LAST JOB` and the shift ends when that parcel is delivered or lost. Otherwise it ends at once.
- **End of shift.** Parcels delivered and lost, the shift's pay, the firm's bank, and a rank by how many of the five things at the depot the firm has bought: TRAINEE with none, DRIVER with one or two, SENIOR with three or four, PARTNER with all five. Fire goes back to the title. The options, the bank and what was bought are kept.
- **Saving** (milestone 6). A SaveKey or an AtariVox in the right-hand port keeps the options, the bank, what the firm owns, the vehicle last taken, the shifts worked, the shifts that beat Pronto, Mr Finch's trust and the old wire's clues. It is written when the van drives off from the depot and at the end of a shift, and read when the console is switched on. Hold the button while switching on to start afresh. Without one, everything is kept until the console is switched off. The rooms found are not saved.

  The save is seventeen bytes at address $3000 of the SaveKey (`SAVEAT` in the source). That address is a placeholder. AtariAge keeps a list of which game uses which part of a SaveKey, and Dot & Dash needs its own entry on it before anyone else is asked to save with it.

  To try it in Stella: `stella -rc SAVEKEY build/openworld.bin`. The manual is [`../site/handbook-2.html`](../site/handbook-2.html).
- **The depot** (milestone 5). After the options comes the depot: the bank, the vehicle to take out, and five things to buy. Up and down choose a line. On TAKE, left or right changes the vehicle and fire drives off. On any other line fire buys it; the line is green if the bank can pay and red if not.

  | Line | Price | What it gives |
  | --- | --- | --- |
  | SCOOTER | 100 | Small and half as fast again as the van |
  | LORRY | 150 | Big, three quarters of the van's speed, and it collects three parcels at once: three deliveries, each paid, from one collection |
  | DOCKS | 60 | A permit: jobs in the Docks |
  | WORKS | 120 | A permit: jobs in the Works |
  | HEIGHTS | 180, or 90 once three shifts have beaten Pronto | A permit: jobs in the Heights |

  ![The depot](depot.png)

  The firm starts with the van and Old Town's permit. Jobs stay inside the districts it holds; the van may drive anywhere. The prices are first guesses.

The spec's COMPASS and TRAFFIC lines are left off the options until they do something. The spec's CLOCK was a number of seconds a leg; here the clock still depends on the distance, and the option stretches or shrinks it.

- The line under the picture gives the job: `GET BUTCHER`, then, with the parcel aboard, ` TO CHAPEL`.
- There are 40 addresses, ten in each district. `addresses.txt` lists them and `town.png` shows each as a white mark. An address is a blinking dash on a side street, and a soft ping sounds while you are in its room.
- The bar along the top is the clock: yellow to collect, green to deliver, red when short. A longer trip gets a longer clock, from about 23 seconds for the room next door to 79 for the far side of town.
- A delivery pays 2, and 2 for each room of the trip by road, and 1 for each fifth of the clock left. The line says `PAID 11`. The trip is the shortest drive from where the parcel was collected, so a delivery that has to go round pays for the detour. The clock is still set by the straight distance, so those jobs are tight.
- If the clock runs out the line says `TOO LATE` and the firm offers another job. Nothing else is lost. There are no lives and no end.
- Jobs start near, within two rooms, and reach one room further for every two deliveries.
- Press fire for the map and press it again to close it. The van's room blinks slowly and the address's room blinks fast, whether or not you have found it yet. The line shows the cash. The clock keeps running.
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
- **The ledger** (2026-12-13). With the map up, the stick pushed right turns to the firm's report card, and left turns back. Page one is the shift: delivered, lost, pay, bumps, fines, minutes left. Page two is the firm: bank, rank, shifts worked, vehicles, districts (the best shift's pay was dropped on 2026-12-14 to make room for the old wire). Page three is the notebook, with a line for each quest found in [`docs/02-lore-and-quests.md`](../docs/02-lore-and-quests.md); so far it has one. The clock keeps running. A bump is counted each time the van hits a car or first touches a person, and the end of the shift shows the count.

  ![The ledger's two pages](ledger.png)

  The ledger, the map's roads and the people on the pavements are in bank 6, which was empty. The six bytes the ledger's counts need were found in the cartridge's extra memory, where the map kept roads leading down from the bottom row of the town: there are none.
- **The shift's bar and the police** (2026-12-13, the first quest). A thin bar under the clock shrinks over the eight minutes. Its colour is how closely Sergeant Hale is watching: grey, orange, red. Each bump is three steps of notice. At six the line says `HALE WATCHES` and the traffic car becomes his, blue and white. At fifteen it is `PULL OVER`: the van waits four seconds with the clock running, 5 comes out of the shift's cash, and the notice drops back to six. Notice falls a step every 256 frames. With TOWN set to PRONTO or QUIET the police take no notice; EASY sets it so. The numbers are first guesses.

  ![Hale watches, pulled over, and the notebook](police.png)
- **Pronto, the rival firm** (2026-12-14, the second quest). When the clock to collect runs out, the line says `PRONTO FIRST` and Pronto is paid for the job; a parcel aboard when the clock runs out is still `TOO LATE` and lost. In the address's room with less than eight steps of the collecting clock left, the car on the road is Pronto's, in red. Pronto's pay for a shift is one for each 256 frames worked, 112 for a whole shift, and 12 for each job it took. The end of the shift is headed `BEAT PRONTO` or `PRONTO WON`, shows Pronto's pay under yours, and no longer shows the rank. Shifts that beat Pronto are counted, saved, and shown in the notebook. Once three shifts have beaten Pronto, the depot sells the Heights permit at half price, 90 (2026-12-15). With TOWN set to POLICE or QUIET there is no Pronto: a parcel not collected in time waits, the red van does not come, the end of the shift is headed `SHIFT OVER` with no line for Pronto's pay, and no win is counted. The same holds once Sergeant Hale has shut Pronto. The numbers are first guesses.

  ![PRONTO FIRST, and the end of a shift won and lost](pronto.png)

  How far away a job may be now grows with the parcels delivered, read as the two digits they are kept in, so it jumps at the tenth delivery. The save was sixteen bytes then; the TOWN option made it seventeen on 2026-12-15, and saves from before that start afresh.
- **Mr Finch** (2026-12-14, the third quest). With the Docks' permit, one collection in four is from `PIER 3`. A parcel collected there is a plain parcel: the line says so, and the police take three steps of notice, as for a bump. Delivered, it pays double, Mr Finch's trust rises by one, and the police take three more steps if Hale is watching. A collection from Pier 3 left until the clock runs out costs one of trust. Trust runs from 0 to 15, is saved, and shows in the notebook as nothing, `FINCH NODS`, or from four `FINCH TRUSTS`. Nothing uses the trust yet: it is for the old wire's doors.

  ![PLAIN PARCEL, its double pay, and the notebook](finch.png)

  The frame on which a parcel is collected or delivered now does no driving and leaves the people where they are, to make time for this.
- **The old wire, step one: clues** (2026-12-14, the fourth quest). Eight customers, two in each district, each hold a line of the story: `LIBRARY`, `MARKET`, `CUSTOMS`, `ROPEWALK`, `GASWORKS`, `PRINTERS`, `STATION`, `MANOR`. Once the firm owns anything beyond what it starts with, the first delivery to one of them shows its line in two halves, two seconds each, in place of `PAID`. A police line that arrives at the same moment takes the text line. Each clue is one bit of a saved byte. The notebook counts them (`OLD WIRE 2/8`), and three more ledger pages show the lines heard, three customers to a page; they open once one clue is heard. The lines name four places, one in each district: the chapel, the icehouse, Kiln Row and the orchard. Nothing is there yet: the doors, tunnels, key and endings are later steps.

  ![A clue on the road, the notebook's count, and the page of lines](wire.png)

  To make room, the routine that makes the text line's letters moved to bank 6 and uses the ledger's copy of the letters, which freed about 150 bytes in bank 1, and the best shift's pay gave up its two bytes of memory.
- **The old wire, step two: one door and a passage** (2026-12-14). Once the market has said `A DOOR UNDER` / `THE CHAPEL`, a block stands at the chapel's address in its room (4 across, 1 down). Drive onto it and the van is below: `THE OLD WIRE`. The passage is four rooms running east, with rock above and below, the wire as copper dots and dashes along the roof, and a white ladder in the first room. Both ends stop the van with `CAVED IN`. Drive onto the ladder to come up by the chapel; the door stays shut until the van has left the room. Below there are no people and no car to bump, the clock and the shift run on, the map still opens, and if it rains above it drips below. Rooms below are numbered from 64, and bank 6 makes them from a few lines of code, so they cost no room data.

  ![The door by the chapel, the first room below with its ladder, and the caved-in end](tunnel.png)

  A new test build, `build/testwire.bin`, starts with every clue heard and does not feel cars or people, so a script can drive an exact route.
- **The old wire, step three: four doors, one passage** (2026-12-14). Each district has a door where one of its addresses stands, opened by that district's clue: the chapel (the market's clue), the icehouse (the ropewalk's), the orchard (the manor's) and Kiln Row (the gasworks'). The passage below is now seven rooms, with a ladder under each door in rooms 1, 3, 5 and 7, in that order. A ladder shows only if its door's clue has been heard. Ladders stand low in the passage, so a van that keeps high drives past. The map below shows the room the van went down in. Both ends are still `CAVED IN`. The doors and the rooms below now live in bank 7, which was empty, behind a new stub, `Far7`.

  ![The chapel's door, the ladder under Kiln Row, and the van come up in the Works](tunnel.png)
- **The old wire, step four: the key and the office** (2026-12-14). The passage's east end is a shut door: `A SHUT DOOR`. With the van against it the button is a telegraph key and does not open the map: a press of under 12 frames is a dot, a longer one a dash, and a tone sounds while it is down. The key is dot, dash, dash, dot. A wrong mark buzzes and starts the key again. The wire on the passage's roof is drawn as that key, a dot and a dash and their mirror image, so it can be read off the screen. With the door open (`THE OFFICE`) the van drives on into one more room with a higher roof and a desk, and a white block on the floor: drive onto it for `THE COPYBOOK`. The open door and the book aboard are two bits of the saved byte beside the clues. Nothing takes the book yet: the three endings are the next step.

  ![The shut door, the office opened by the key, and the copy book taken](office.png)
- **The old wire, step five: three endings** (2026-12-14). With the copy book aboard, a job that collects from or delivers to one of three addresses hands it over. The job goes on as usual, and the line under the road says what happened.

  | Where | Who | Needs | What changes |
  | --- | --- | --- | --- |
  | `LIBRARY` | Miss Tapper | Mr Finch's trust under 4 | `RANK FOUNDER`, on the road and on the firm's page |
  | `PIER 3` | Mr Finch | his trust at 4 or more | `FINCH PAYS`: 500 in the bank, and Sergeant Hale's notice never falls again |
  | `STATION` | Sergeant Hale | nothing | `PRONTO SHUTS`: no job is lost to Pronto, no more plain parcels, and Mr Finch's trust is gone |

  The ending is kept in the saved byte beside the clues (Mr Finch's is his trust at 15, which ordinary deliveries now stop short of). Once the book is given, the office is empty. After Sergeant Hale's ending the end-of-shift card still compares the firm with Pronto's pay for the shift; Pronto simply takes no jobs.

  ![The three endings' lines, and the firm's page with the new rank](endings.png)

  To make room in bank 1, a message's place is now worked out (twelve times its number) where two tables of 44 bytes held it, and the rule for a clock that runs out moved to bank 7.

  `make build/testend.bin E=3 T=0` builds a test with the book aboard, every address counted as address E (3 the library, 17 Pier 3, 39 the station) and Mr Finch's trust at T.
- Not tested by program: the Select switch (the checker cannot press it), LAST JOB, SOUND OFF, and what the map looks like with MAP MARK OFF.

- Milestone 4: a test build whose day turns every few seconds (`make build/testcycle.bin`) went through morning, day, dusk and night with the three messages. WEATHER WET set rain from the start, and the van slid five dots after the stick was let go. A person was seen to come out of a lane and rejoin the pavement.
- Three builds were driven at random for two and a half minutes each, with the map opened now and then: every frame 262 lines apart from the handover into the game.
- Not tested by program: rain starting and stopping on VARY, and the B&W switch.

- Milestone 5, 2026-12-13: a test build with a full bank (`make build/testrich.bin`) bought the scooter and the Docks at the depot, and the bank fell by 100 and by 60. The scooter moved three dots in two frames and the lorry three in four. Scripted drives of two and a half minutes each with the scooter and with the lorry, and the earlier drives with the van, held 262 lines but for the known handover. The lorry's three drops were paid one after another. A model of the town in Python found every room and address reachable by the scooter's and the lorry's shapes.
- Not tested by program: jobs landing in a newly bought district, the red line for a price the bank cannot pay, and the ranks above TRAINEE.

- Milestone 6, 2026-12-13: saving was run against a model of the SaveKey's memory chip (`tools/savekey_model.cjs`, which adds one to the checker's emulator). A scooter and the Docks were bought and the van driven off; the twelve bytes were written; a second run of the game read them back with the same bank and belongings. With the button held at switch-on the save was ignored, and with one byte of it changed the game started afresh. With no SaveKey the game runs as before. The frames around a save keep the timing they had.
- The model was written from the same understanding as the game's routines, so the two could share a mistake. A real SaveKey or AtariVox, and Stella's own, are still to try.

## Known gaps

- The rain takes the van's colour and the car's, because a missile has its player's colour. The four people flicker for the same kind of reason: two missiles.
- Dusk's road is a dark amber and morning's a dark grey. These are first guesses.
- The scooter does not take short cuts through alleys, and will not (Michael, 2026-12-15): it is smaller and faster, and that is bonus enough.
- The title's street shows the van whichever vehicle is taken, and nothing on the screen counts the lorry's parcels.
- The clock is the same for every vehicle.
- The title's street is plain: a block for the depot, a blocky van, a small courier.
- Nothing shows how much of the shift is left.
- The count of rooms found is kept but no longer shown.
- Choosing the next address is done after the picture is drawn, because it takes too long to do before. It is capped at six throws, then takes the next address in the district.

## Fixed on the way

A line meant to keep the text loop inside one page of memory put its padding in the middle of running code once the code grew, and the game restarted itself every frame. The padding now goes before the routine. The text test and the town test had the same line and are fixed too; neither had shown the fault.
- The ledger, 2026-12-13: a scripted run opened the map with one press, turned to both pages and back, and closed it with another press; every frame was 262 lines, on the plain build and on the one with every room found. A 9,100-frame drive counted 27 bumps and still delivered 21 parcels in the test build. With the SaveKey model, a first run saved one shift worked and a second run read it back and saved two.
- The police, 2026-12-13: on a scripted drive in the test build, notice rose by three at each bump and fell by one every 256 frames; `HALE WATCHES` showed at six with the car white, and the fourth bump in a row gave `PULL OVER`, one fine, and less cash. Every frame was 262 lines over 9,100 frames on three builds. Not tested: EASY, a fine with less than 5 in hand, and more than nine fines.
- Pronto, 2026-12-14: a scripted drive that never collected in time lost four jobs to Pronto, each with `PRONTO FIRST`, and the count of lost parcels stayed at nought. A seven-second test shift with three deliveries ended `BEAT PRONTO`, 36 to 1, and the win was saved and read back on the next run; one with none ended `PRONTO WON` and added no win. Every frame was 262 lines over 9,100 frames on three builds. Not tested by program: the red van in the address's room, which no script reached at the right moment.
- Mr Finch, 2026-12-14: in the test build with a full bank the Docks were bought and a 9,100-frame drive collected four plain parcels. Each showed `PLAIN PARCEL`, the first raised the police's notice from 3 to 6, a delivery paid 24 where the road pay was 12, and trust rose to 5 with `FINCH NODS` in the notebook. Every frame was 262 lines on four builds. Not tested by program: trust falling, `FINCH TRUSTS`, and a lorry carrying plain parcels.
- The agreed things left over, 2026-12-15. The options: a scripted run moved to TOWN and set each of its four values, and GAME turned to CUSTOM. One route was driven four times for 9,100 frames, once with each value: with the police off, 71 bumps raised no notice and `HALE WATCHES` never showed, where the same build with them on showed it five times; with Pronto off, the drive that lost one job to `PRONTO FIRST` lost none. The end of a seven-second shift read `PRONTO WON` with Pronto's pay, and with Pronto off `SHIFT OVER` with that line blank and no win counted. The depot: in `make build/testwins.bin` the Heights read 90 and the bank fell by 90; in the full-bank build they read 180. The notebook: with the book aboard and after each of the three endings its last line read `BOOK  ABOARD`, `BOOK LIBRARY`, `BOOK   FINCH` and `BOOK    HALE`. Saving: against the chip's model, seventeen bytes were written with TOWN at QUIET and the lorry bought, a second run read them back, and a save with one byte changed was ignored. Every frame was 262 lines on five builds over 9,100 frames, apart from the pair at the start.
  A text row is now given sixteen TV lines to make its picture, two more than before: finding a line's words by arithmetic, which made room for the new ones, takes longer, and the busiest row (Pronto's pay) ran out of time until it was. With the wider slot it has more than sixty machine cycles to spare, by test. The rows of every text screen sit two lines further apart.
- The old wire's clues, 2026-12-14: in the full-bank test build with the Docks bought, a drive heard two clues (frames 787 and 1555). `A DOOR UNDER` then `THE CHAPEL` showed 119 frames apart; the first clue's second half gave way to `HALE WATCHES`. The notebook read `OLD WIRE 2/8` and the fourth ledger page showed both lines; with no clue heard, the stick stopped at the notebook. Every frame was 262 lines on the road and on every ledger page, on five builds, over 9,100 frames. The save model still passed with the new signature. Not tested by program: a clue surviving a save (the byte sits beside ones that do), clues in the Works and the Heights, and all eight heard.
- The door and passage, 2026-12-14: in `testwire.bin` a scripted drive went from the depot to the chapel, down the door (frame 498), east through all four rooms to `CAVED IN`, opened and closed the map below, came back, climbed the ladder (the door stayed shut), left the room, returned and went down again. Every frame was 262 lines, there and on 9,100-frame drives of five builds; the save model still passed. Where the van comes up was worked out from a model of the room's walls for the lorry and the scooter, and tried in the game with the van only. Not tested by program: the door staying hidden before the market's clue (the script's drive was stopped by traffic), a job's address in the chapel's room while the door is open, and rain below.
- Four doors, 2026-12-14: in `testwire.bin` scripted drives went down at the chapel and came up at the icehouse, the orchard and Kiln Row, each time in a clear place from which the van drove on, and each time the new district was named. Ladders were passed by keeping high. The map was opened and closed below. Every frame was 262 lines, there and on 9,100-frame drives of five builds; the save model still passed. Not tested by program: going down at the other three doors, a ladder hidden for want of its clue, and the lorry or scooter coming up (their places were worked out from the rooms' walls).
- The key and the office, 2026-12-14: in `testwire.bin` a scripted drive reached the door, tapped dot, dash, dash, dot (presses of 4, 25, 25 and 4 frames), saw `THE OFFICE`, drove in and took the book (`THE COPYBOOK`). A second drive tapped dot, dot: the key started again and the door stayed shut; away from the door the button opened and closed the map as before. Every frame was 262 lines, there and on 9,100-frame drives of five builds; the save model still passed. Not tested by program: the open door and the book coming back after a save, and how the key's timing feels in the hand.
- The endings, 2026-12-14: three `testend` builds each handed the book over at the first job (frame 439) and showed its line. After Miss Tapper's, the firm's page read `RANK FOUNDER`. After Mr Finch's, the bank rose by 500 and over 9,100 frames the police's notice rose and never fell. After Sergeant Hale's, 9,100 frames showed no `PRONTO FIRST`, where the same drive without the ending showed two. Two more builds checked the refusals: Miss Tapper with trust at 5, and Mr Finch with trust at 1, kept nothing and changed nothing. Every frame was 262 lines on those and on 9,100-frame drives of five builds; the key, office and book drive and the save model still passed. Not tested by program: the whole quest played in one go from the first clue, an ending coming back after a save, and the office empty afterwards.
