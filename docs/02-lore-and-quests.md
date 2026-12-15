# The town, its history and its quests

Agreed by Michael on 2026-12-13, after he read it: the story, the four
quests, the order to build them in, and the names. Nothing here is built.
It turns the four ideas in [`01-spec.md`](01-spec.md) (the police, a rival,
a crime boss, something hidden) into one story, so the open-world game has
something to find.

**The quests are there to find, not to follow** (Michael, 2026-12-13). A
player who only wants to deliver parcels and buy everything can do that and
never go below the street. No clue is forced on the player, no job needs a
quest, and the options screen can switch the police and the rival off.

Names that go on screen fit the text line: 12 letters at most.

## The idea in one paragraph

The firm is called Dot & Dash because it began as a telegraph office: dots
and dashes are Morse code. The two founders laid a private wire under the
town, and when the telegraph died they sealed the tunnels with something
left inside. Sixty years on you run the firm as a courier business. The
customers remember bits of the story, a rival wants your trade, a man at the
docks wants the tunnels, and the police watch anyone who drives like you do.
The long quest is to find the old wire office under the town and decide who
gets what is in it.

## The town

**Name: Keywick.** (A telegraph key, and a wick for the lamps. Other
choices: Tapley, Sounder's Reach.)

| When | What happened |
| --- | --- |
| 1880s | A fishing harbour and a market town. Old Town and the Docks are all there is |
| 1891 | Dorothy "Dot" Tapper and Ambrose Dash, two telegraph clerks, open the Dot & Dash Telegraph Office beside the market. They carry the messages to the door themselves, on foot |
| 1890s | The Works are built: tannery, forge, foundry, gasworks. The factory owners pay for a private wire so their prices reach the Docks before anyone else's. Dot and Dash lay it through the storm drains |
| 1900s | The owners build their houses on the hill: the Heights. The wire reaches every district. The firm knows everybody's business and tells nobody |
| 1920s | Telephones arrive. The wire falls quiet. The firm buys a van and carries parcels |
| 1931 | The founders close the wire office under the town and brick up the ways in. Dot's last entry in the ledger reads: "What we carried, we kept. Four doors, one key." |
| Now | You take over the firm with one van and a permit for Old Town |

What they kept is the question. The answer I suggest: the **copy book**. A
telegraph office kept a copy of every message it sent. Forty years of the
town's secrets are in a strongbox under the street: who cheated whom, who
owns what, and where the factory owners' missing payroll of 1899 went.

## The people

| Who | On screen | What they want |
| --- | --- | --- |
| **Sergeant Hale** | `SGT HALE` | A quiet town. Counts your bumps and the people you crowd |
| **Pronto**, the rival firm | `PRONTO` | Your customers. Its red van takes jobs you are slow to collect |
| **Mr Finch**, at the Docks | `MR FINCH` | The copy book, to own the town with. Pays well for plain parcels and asks no questions |
| **Miss Tapper**, the librarian | `MISS TAPPER` | Dot's great-niece. Wants the book in the library where anyone can read it |
| **The customers** | the forty addresses | Each of ten has one line of the old story |

## The quests

Each is one milestone of work. The numbers are the order they are
**built** in, smallest first, and each adds to the game by itself, so we
can stop after any of them. The player does not meet them in that order.

### How the player finds them

Nothing announces a quest. Each one starts from something the player was
going to do anyway.

| Quest | How it starts | When |
| --- | --- | --- |
| The police | Drive badly. The line says `HALE WATCHES` | From the first shift |
| Pronto | A red van is seen in the street, then a job is lost to it | From the second shift |
| Mr Finch | A pickup at `PIER 3` reads `PLAIN PARCEL` | Once the Docks are bought |
| The old wire | A customer says a line of the old story in place of `PAID` | From rank DRIVER, anywhere |

So a player in Old Town meets the police and Pronto first because they are
in every street, Finch when they buy the Docks, and the old wire's clues
wherever they happen to deliver. The clues can be heard in any order. Only
two things depend on another: Finch's parcels need the police, because the
risk is the point of them, and the last door needs clues from all four
districts.

### The ledger

One screen that says where the firm stands, so a player coming back after
a week can pick the game up again. It opens from the depot, and from the
map by pushing the stick down. It has three pages, turned with left and
right.

| Page | Lines |
| --- | --- |
| **The shift** | The job in hand and its address. Jobs done and lost this shift. Pay this shift. Bumps. Fines paid |
| **The firm** | The bank. Rank. Vehicles owned. Districts open. Shifts worked. (Best shift's pay was built, then dropped for the old wire's memory.) Parcels delivered in all |
| **The notebook** | A line for each quest found, and nothing for those not yet found: `HALE: WARNED`, `PRONTO: 3-1`, `FINCH: TRUSTS`, `OLD WIRE 4/10`. Fire on the old wire shows the clues heard, word for word |

The end of a shift shows the first page as its report card, then the rank.
An ending of the old wire shows the second and third pages, then which of
the three endings it was.

**Built 2026-12-13, in part:** the first two pages, opened from the map by
pushing the stick right, and the bumps on the end-of-shift screen. The
button now opens the map with one press and closes it with another, so
nothing has to be held while reading. The notebook page and the fines came with the police. Still to come:
parcels delivered in all, and the ledger at the depot.

**Cost:** one screen in the front bank's style, and about eight more saved
bytes for the counts. Built with quest 1, since the police give it its
first numbers. The first two pages are worth having even with no quests.

### 1. The police: heat

A hidden number, **heat**, rises with each bump into a car and each person
crowded off the road. It falls slowly as you drive clean.

- At half, the text line says `HALE WATCHES` and a police car replaces the
  traffic car in some rooms.
- At full, the police car stops you: `PULL OVER`. The clock runs while you
  wait, and a fine comes out of the bank.
- Rain makes clean driving harder, so wet shifts carry more risk.

**Built 2026-12-13**, with these differences. The line says `HALE WATCHES`,
because `HALE IS ABOUT` is thirteen letters. Notice shows as the colour of
a new bar under the clock, which is also the shift's time. While Hale
watches, his car is in every room, not some. The fine is 5. Rain has no rule
of its own: the van already slides. EASY switches the police off.

**Added 2026-12-15:** the options screen has a TOWN line: BOTH, PRONTO (no
police), POLICE (no Pronto) or QUIET (neither). EASY sets PRONTO. The screen
lost its heading to make room.

### 2. The rival: Pronto

Some jobs are marked as wanted by Pronto. If you do not collect in time,
the text line says `PRONTO GOT IT` and the job is gone.

- A red van takes the traffic car's place in the room it is in. It cannot
  be bumped off the road, and bumping it raises heat.
- At the end of the shift, your pay is set beside Pronto's.
- Beat Pronto on enough shifts and it sells you its permit for a district
  at half price.

**Built 2026-12-14**, with these differences. Every job is wanted by Pronto:
the clock to collect is Pronto's clock, so there is no second one. The line
says `PRONTO FIRST`, which fits. The red van shows only in the address's
room when that clock is nearly out. Pronto's pay grows through the shift and
by 12 for each job it takes. Wins are counted in the notebook.

**Added 2026-12-15:** the half-price permit. It is the Heights, the dearest:
90 in place of 180 once three shifts have beaten Pronto. With TOWN set to
POLICE or QUIET there is no Pronto at all.

### 3. Mr Finch: plain parcels

Once the Docks are open, some pickups at `PIER 3` are Finch's: the job line
reads `PLAIN PARCEL`.

- It pays double.
- It raises heat when you collect it, and again if the police car is in the
  room when you deliver.
- Each one you carry moves a hidden number, **Finch's trust**. Each one you
  refuse, by driving off without it, moves it back.
- The choice has a cost either way: Finch's trust opens one of the four
  doors below, and closes Miss Tapper's.

**Built 2026-12-14**, with these differences. Every collection from Pier 3
is a plain parcel, and with the Docks open one collection in four is sent
there. The line says `PLAIN PARCEL` once it is aboard, not before. Refusing
is leaving it until the clock runs out. Trust is a number from 0 to 15,
shown in the notebook, and nothing uses it yet.

### 4. The old wire: the long quest

The founders left **four doors**, one in each district, and **one key**.

**Clues.** Ten of the forty addresses each hold one line of the story. The
first time you deliver there with enough rank, the text line shows it in
place of `PAID`, in two or three parts. Examples:

| Where | The line |
| --- | --- |
| `LIBRARY` | `DOT KEPT A` / `COPY OF ALL` |
| `CHAPEL` | `THE WIRE RAN` / `UNDER US` |
| `CUSTOMS` | `FOUR DOORS` / `ONE KEY` |
| `GASWORKS` | `A DOOR BY` / `THE OLD KILN` |
| `STATION` | `THE KEY IS` / `A RHYTHM` |

Clues heard are saved, one bit each, and a notebook screen at the depot
shows them again.

**The doors.** Each district has one room with a manhole, drawn as a dark
square in a side street. It opens when you have heard that district's clue.
Drive onto it and you are in the tunnels.

**The tunnels.** Eight to twelve rooms in dark colours, with the old wire
as a thin line along the road to follow. No traffic and no people. The
clock still runs, so a trip below costs you jobs above. The tunnels join
the four districts, which makes them the short cut the scooter was always
meant to have.

**The key.** The key is a rhythm, because the founders were telegraph
clerks. At the office door the game sounds a short pattern of dots and
dashes, and you answer it on the button: tap for a dot, hold for a dash.
The pattern is the firm's own name in Morse. The game never says so. The
comics and the handbook do (see below).

**The office.** One room: the desk, the strongbox. The text line reads
`THE COPY BOOK`. You carry it out as a parcel, and the last job of the game
has three addresses that will take it:

| Deliver to | What happens | Ending |
| --- | --- | --- |
| `MISS TAPPER` at the library | The town reads its own history. Little money. New rank: `RANK FOUNDER` | The honest one |
| `MR FINCH` at Pier 3 | A fortune in the bank. Heat never falls again | The rich one |
| `SGT HALE` at the station | Finch is arrested, Pronto closes, the roads are yours | The quiet one |

After any ending the game goes on. The shifts never stop; the town is just
different.

**Step one built 2026-12-14: the clues.** Eight addresses, not ten, two in
each district, each line in two halves:

| Where | The line |
| --- | --- |
| `LIBRARY` | `DOT KEPT A` / `COPY OF ALL` |
| `MARKET` | `A DOOR UNDER` / `THE CHAPEL` |
| `CUSTOMS` | `FOUR DOORS` / `ONE KEY` |
| `ROPEWALK` | `A DOOR BY` / `THE ICEHOUSE` |
| `GASWORKS` | `A DOOR IN` / `KILN ROW` |
| `PRINTERS` | `THE PAYROLL` / `WENT BELOW` |
| `STATION` | `THE KEY IS` / `A RHYTHM` |
| `MANOR` | `A DOOR IN` / `THE ORCHARD` |

"Enough rank" is owning anything beyond the first van and Old Town. The
notebook is in the ledger, not at the depot. The doors will be at the four
places the lines name: `CHAPEL`, `ICEHOUSE`, `KILN ROW`, `ORCHARD`.

**Step two built 2026-12-14: one door and a passage.** The chapel's door
opens on the market's clue. It is a block at the chapel's address, not a
manhole in a side street. Below is a passage of four rooms running east,
caved in at both ends, with the wire on its roof and a ladder back up.
There is no car and there are no people below.

**Step three built 2026-12-14: four doors.** The icehouse, the orchard and
Kiln Row have doors too, each opened by its own district's clue, and the
passage is seven rooms with a ladder under each. So the passage is the
short cut between districts, for a firm that has heard all four. Its two
ends are still caved in.

**Step four built 2026-12-14: the key and the office.** The office is
beyond the passage's east end. The door sounds nothing: the van against it
makes the button a telegraph key. The key is not the firm's name spelled in
Morse but the name itself and its mirror image: dot, dash, dash, dot. The
wire on the roof of every room below is drawn as exactly that, so the game
does show the key, to anyone who has read `THE KEY IS` / `A RHYTHM` and
looks up. The comics and the hints book can still say it outright. The
book is carried as a saved bit, not as a parcel, so jobs go on.

**Step five built 2026-12-14: the three endings.** Any job that stops at
the library, Pier 3 or the station hands the book over. Differences from
the table above: each ending shows one line (`RANK FOUNDER`, `FINCH PAYS`,
`PRONTO SHUTS`); Mr Finch pays 500 and takes the book only at trust 4 or
more; Miss Tapper refuses a firm he trusts that much, which is how his
trust closes her door; Sergeant Hale's ending stops plain parcels and
stops Pronto taking jobs, and the police carry on as before. Mr Finch's
trust does not open a door of the passage. With this the four quests are
all in the cartridge.

**Cost:** the largest piece. Tunnel rooms and the notebook screen fit in
the two empty banks. Saving grows by three or four bytes. Several
milestones of work if done in full, so I would build it in steps: clues
first, then one door and a short tunnel, then the rest.

## What the comics could carry

Short comics, one to a quest, sold or given with the game. Each tells a
piece of the history the cartridge has no room for, and each hides one
thing the game never says.

| Issue | Story | The clue hidden in it |
| --- | --- | --- |
| 1. *Two Clerks* | 1891. Dot and Dash open the office and run their first message across town in the rain | The page borders are dots and dashes. Read as Morse they spell the firm's name: the key |
| 2. *Under the Works* | 1890s. Laying the wire through the drains by lamp light | A map on the foreman's wall shows which room in the Works has the door |
| 3. *The Payroll* | 1899. The owners' payroll goes missing and one telegram explains it | The telegram's address is the customer who holds the best clue |
| 4. *Pronto!* | Now. The rival's driver, and why she left Dot & Dash | Her route in one panel is the quickest way through the tunnels |
| 5. *A Plain Parcel* | Now. A night's work for Mr Finch, and what is in the parcel | What Finch does with the copy book, so the reader knows the cost of the rich ending |
| 6. *Four Doors* | 1931. The founders seal the office | The last panel shows three people at the door: the three endings |

## The hints book

A small sealed booklet, *What the Firm Does Not Tell New Drivers*.

- **Page 1:** "You do not need this book. Close it and go for a drive."
- **Page 2:** "Still here? The town is more fun found than told."
- **Page 3:** a stern notice from the firm about the reading of other
  people's messages.
- **Page 4:** Sergeant Hale has been informed.
- **Page 5:** blank except "Last chance."
- **Then the hints**, in three strengths for each quest: a nudge, a
  pointer, the answer. The answers are printed in Morse, so even the last
  page takes a little work.

## Settled

Michael, 2026-12-13: the story suits; build in the order police, rival,
Finch, the old wire; the names stand (Keywick, Tapper, Dash, Hale, Finch,
Pronto); and the game needs a report card, which is the ledger above.
