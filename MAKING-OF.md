# How Dot & Dash was made

*Dot & Dash* is two games: an arcade game on an 8K cartridge and an open-world game on a 32K one. Both work. Neither is final. The numbers in them are first guesses, and I expect to change both games as I play them more.

Generative AI models wrote the design documents, the code, the tests and the pictures under my direction. [`AI-USE.md`](AI-USE.md) lists who did what. This page tells the order things happened in, what was turned down, and what I sent back after playing.

Neither game came from one request. They came from a conversation of 76 messages from me, about 3,100 words. About 30 of those are a word or two telling the models to carry on or to save the work. The rest say what I saw when I played, what confused me, and what I wanted next. Before the open-world game there were three small test cartridges and a whole smaller game.

The models made the build fast because I did not have to write 6507 assembly, the language the Atari 2600 runs. I still had to decide what the game was, and I still had to play it.

## Starting with a question

The first message did not ask for a game. I had a short list of features for an open-world city game: a city to explore, vehicles, courier jobs, traffic, weather, day and night. I asked whether the Atari 2600 could do any of it without an ARM chip, and what the limits were.

I did not understand the answer at first. My second message asks how *Space Invaders* shows so much when the console can only draw two sprites. The explanation is in [`BRIEF.md`](BRIEF.md) under "What the machine can draw", and the design follows from it: buildings are blocks of background, the van and one car are the two sprites, and people are the console's three smallest objects, a dot or a dash each.

That last fact gave the game its name. The first idea was a cyberpunk city at night. The console draws bright blocks and dots, so it became a cartoon town and a courier firm called Dot & Dash.

<!-- TODO Michael: a line on why a courier game, if there is a reason beyond the note. -->

## Decisions, and what was turned down

| Question | Turned down | Chosen | Why |
| --- | --- | --- | --- |
| The view | First person, as in *Wake Diver*; a town that scrolls | Seen from above, one screen at a time | The console scrolls sideways only in coarse steps, and *Wake Diver*'s view moves a square at a time, which suits a dive and not a drive |
| The setting | A cyberpunk city | A cartoon town | The machine cannot draw cyberpunk |
| The name | Stella City, among others | Dot & Dash | The people are dots and dashes, and a courier dashes |
| How many games | One | An arcade game and an open-world game | I wanted the town to feel big and worth exploring. The small game was already fun as it was |
| The open world's edges | A town that wraps round | City limits | A wrap would be used as a short cut |
| The arcade town's edges | City limits | A town that wraps round | With four rooms, the gap at the edge looked like a street you could not take |
| The open world's cartridge | A much larger cartridge with fine text and pictures | A plain 32K cartridge, sixty rooms | The larger kind does not run on most flash cartridges |
| Pay for a job | By distance in a straight line | By distance along the roads, with a bonus for speed | The way round the blocks is often much longer than the straight line |
| The map | Shown while the button is held | One press opens it, another closes it | The map gained a notebook behind it, and the stick turns its pages |
| A credit on the title screen | "AI HELPED" under the title | No line in the cartridge | A few words cannot credit the people whose work came before. The repo, the page and the manual say it in full |

*Doggone It!*, sold by AtariAge, was here first with a delivery driver on the 2600. I brought its pictures to the first session to make sure this game was a different one. It is credited in [`PRIOR-ART.md`](PRIOR-ART.md).

## The look test

The first cartridge was one room with a van in it and no game. I played it and sent back what I saw, five times:

- The van looked a different size going up than going across, because the console's dots are wider than they are tall. It is now drawn at double width when it goes sideways.
- The buildings were big slabs. They were cut into smaller buildings with alleys between, in more colours, so the room reads as a street.
- People were added, and the van gives way to them. I had not asked for that rule, and I kept it.
- With a parcel job it felt like wandering. That is where the map came from.
- About 42 seconds for each leg of a job felt right.

## The arcade game

The look test grew into the arcade game: a title, four rooms, jobs against a clock that speeds up, a score and three lives. Playing it in the browser gave two more changes. The town now wraps round, and the title screen chooses the level, because I went looking for an options menu and there was none.

## Two more test cartridges

The open-world game needed answers the arcade game could not give. Would a line of twelve letters fit under the town for the names of addresses? Would sixty rooms fit in 32K, with a map that fills in as you explore?

Both fitted, and both showed faults when I played them. In the text test I drove up a side lane, left the screen and came back inside a building. In the first build with jobs I could not reach the first pick-up at all. The Python tool that draws the town from text now refuses a town where a road leaves one room and meets a wall in the next.

## The open-world game, one piece at a time

The game was built in six steps, and I played after each: jobs and pay; the title, options and end of a shift; times of day, rain and people; the depot, vehicles and permits; saving. Some of what I sent back:

- The people were different heights, and the one crossing the road looked wrong. They are now all one size.
- I asked for more people and more rain. The console has two missiles to draw people with, so four people take turns, two each frame. That is the best it can do without an ARM chip.
- The walking figure on the title screen had broken along the way. It was fixed.
- I asked how pay was worked out, because I could not tell from playing. The answer changed the rule (see the table).

Then I asked whether the game was finished, and saw that it was not. It was a big arcade game. An open world needs things to find. So the next step was a document: the town's history and four quests, in [`docs/02-lore-and-quests.md`](docs/02-lore-and-quests.md). I read it, agreed it, and asked for a notebook in the game, because I write several games at once and could not remember what I owned or what I had been told.

The quests were then built one at a time: the police, a rival firm, a customer with plain parcels, and an old telegraph wire under the town. The last took five steps of its own. Some things changed from the agreed design as they were built, and the README says which.

## What the checks found

After every step a program ran the cartridge with no window, drove the van by script, and counted the TV lines in every frame. A frame must be 262 lines or the picture rolls. The checks found, among others:

- Frames one line too long when the van entered a room with a door in it. The door is now looked up on the next frame.
- People on the pavement sending the van down a tunnel, because the console reports a touch and not who was touched.
- A part of the cartridge that overflowed when the four doors went in. The doors and the tunnel moved to a part of their own.
- A message that came out as rubbish after a change to how messages are found.

One fault is still open: a frame at the start of each game is the wrong length, and the cause is not found.

## Playing it

I check the work by playing it. So far that is in Stella and in the browser. A Harmony cartridge on a real Atari 2600 is next. I do not review the code line by line. The checks above do that job.

<!-- TODO Michael: what you find on the real console. -->

## What is still open

- I have not yet played the old wire's quest from the first clue to an ending in one sitting. Each step was played or checked on its own.
- The prices, the clock, the police and the rival are first guesses. They need hours of play.
- Saving has been checked against a model of the SaveKey's chip that a model also wrote. A real SaveKey is next.
- Comics, a hints book, and a box for the open-world game are planned and not started.

Mistakes may remain. If you find one, please [open an issue](https://github.com/retroverse-studios/dot-and-dash/issues) or send a pull request.

The people who worked out how to make this console do these things are the experts here. I am a long-time watcher who makes things with AI. More of that work is at [2600.retroverse.studio](https://2600.retroverse.studio/), and the method is the subject of the book [*Design the Game, Direct the AI*](https://michael-borck.github.io/design-the-game-direct-ai/).
