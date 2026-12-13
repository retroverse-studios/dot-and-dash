# The town, its history and its quests

The story was agreed by Michael on 2026-12-13: a telegraph firm, a wire
under the town, and a book of secrets. The details are still a draft, and
nothing here is built. It turns the four ideas in
[`01-spec.md`](01-spec.md) (the police, a rival, a crime boss, something
hidden) into one story, so the open-world game has something to find.

**The quests are there to find, not to follow** (Michael, 2026-12-13). A
player who only wants to deliver parcels and buy everything can do that and
never go below the street. No clue is forced on the player, no job needs a
quest, and the options screen can switch the police and the rival off.

Every name below is a suggestion. Names that go on screen fit the text
line: 12 letters at most.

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

Each is one milestone of work, in the order I would build them. Each adds
to the game by itself, so we can stop after any of them.

### 1. The police: heat

A hidden number, **heat**, rises with each bump into a car and each person
crowded off the road. It falls slowly as you drive clean.

- At half, the text line says `HALE IS ABOUT` and a police car replaces the
  traffic car in some rooms.
- At full, the police car stops you: `PULL OVER`. The clock runs while you
  wait, and a fine comes out of the bank.
- Rain makes clean driving harder, so wet shifts carry more risk.

**Cost:** one byte, a colour for the car, a few lines of words. Small.

### 2. The rival: Pronto

Some jobs are marked as wanted by Pronto. If you do not collect in time,
the text line says `PRONTO GOT IT` and the job is gone.

- A red van takes the traffic car's place in the room it is in. It cannot
  be bumped off the road, and bumping it raises heat.
- At the end of the shift, your pay is set beside Pronto's.
- Beat Pronto on enough shifts and it sells you its permit for a district
  at half price.

**Cost:** a second clock, a few bytes, an end-of-shift line. Small to
medium.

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

**Cost:** one byte, a few lines of words. Small. It needs quest 1 first.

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

## What I need from you

1. ~~Does the story suit you?~~ Yes, 2026-12-13.
2. **Which quests, and in what order?** My order is police, rival, Finch,
   the old wire.
3. **The names:** Keywick, Tapper, Dash, Hale, Finch, Pronto.
