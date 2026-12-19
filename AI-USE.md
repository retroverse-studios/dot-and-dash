# How AI was used to make Dot & Dash

Some people in the Atari 2600 scene would rather not play or support games made with AI. This page is here so they can decide with the facts in front of them. It will be updated as the game is built.

## Where the project is

*Dot & Dash* is two games in the making. The arcade game is an 8K cartridge that plays: a title, a small town of four rooms, parcel jobs against a clock, a map, and a score. The open-world game is a 32K cartridge that plays from a title through shifts of jobs in a town of sixty rooms, with a depot where pay buys vehicles and permits, four quests, a notebook, and saving to a SaveKey. Both games work and neither is final: the numbers in them are first guesses, to be changed after more play. There is a web page, a handbook for each game, two paintings, a box and labels for the arcade game, a model of the van to print, and four sets of sheets to print for the open-world game. [`MAKING-OF.md`](MAKING-OF.md) tells the order it all happened in.

## What generative AI models did

- **Design.** Drafted the brief ([`BRIEF.md`](BRIEF.md)), the draft specification ([`docs/01-spec.md`](docs/01-spec.md)), the town's history and quests ([`docs/02-lore-and-quests.md`](docs/02-lore-and-quests.md)), the prior-art list, the README and the making-of page, and proposed many of the details in them.
- **Code.** Wrote all of the 6507 assembly for the look test ([`look-test/`](look-test/)), the arcade game ([`arcade/`](arcade/)), the text-line test ([`text-test/`](text-test/)), the town test ([`town-test/`](town-test/)) and the open-world game ([`open-world/`](open-world/)), and the Python tools that turn text drawings of rooms into tables for the cartridge.
- **Tests.** Ran each build in an emulator with no window, counted the TV lines of every frame, and drove the van by script to check rooms, walls, traffic, people, jobs, the clock, the end of a game, and each step of the four quests. Wrote a model of the SaveKey's memory chip so that saving could be checked the same way.
- **Pictures.** The rooms, the van, the car and the title's letters were drawn as text and numbers by a model. The painting at the top of the web page was made by a generative image model run on my own machine. [`art/README.md`](art/README.md) has the prompt.
- **Sound.** Chose the few sound effects' numbers. No one has judged them by ear except me in play.
- **Site and manual.** Built the web page in [`site/`](site/) and wrote the arcade game's manual, [`site/manual.html`](site/manual.html), and the open-world game's, [`site/handbook-2.html`](site/handbook-2.html).
- **The van model.** Wrote the 3D model of the van in [`model/`](model/) as an OpenSCAD file and built the STL from it. It has been looked at as pictures and has not been printed.
- **Box and labels.** A generative image model painted the box picture, [`art/box.png`](art/box.png), and a model wrote [`tools/print_art.py`](tools/print_art.py), which sets the type and makes the box and cartridge labels in [`site/print/`](site/print/). A model picked the painting from six candidates.
- **Things to print for the open-world game.** A model wrote [`tools/print_extras.py`](tools/print_extras.py), which draws the town map from the same data the cartridge is built from, and sets the firm's paperwork, the paper van and the driver's logbook. A model wrote their words and drew the van's net. They have been looked at as pictures of the pages and have not been printed or folded.

More than one model may be used as the work goes on.

## What I did

I brought the idea and chose what the game is: a courier's van seen from above, rooms that flip at the edges, no ARM chip, the name, the firm, the map on held fire, city limits in place of a town that wraps round, two games in place of one, a plain 32K cartridge, a notebook in the game. I played each build in Stella and said what should change: the van's size when it turns, smaller buildings, people who are given way to, the clock, how pay is worked out, a map that opens on a press. I read the town's history and quests and agreed them before they were built.

I am a long-time watcher of the 2600 scene who makes things with AI. I am not an expert on this machine. The people credited in [`PRIOR-ART.md`](PRIOR-ART.md) are.

I check the work by playing it: in Stella and in the browser, and on a real console once there is a cartridge to try. I do not review the code line by line. The automated checks below do that job.

## The songs

The songs on the games' pages, *Mind the Dots* for Dot & Dash and *Hale Watches* for Dot & Dash: The Open World, are not in the cartridges. Generative AI models wrote their words, each from its game's own documents, and made their music and singing. Michael Borck picked each one by ear from three takes. [How the songs were made](https://third-voice.retroverse.studio/making-of.html) is told in the Third Voice project, which keeps a song for each game.

## What AI did not make

The tools: the [dasm](https://dasm-assembler.github.io/) assembler, the [Stella](https://stella-emu.github.io/) emulator, and [6502.ts](https://github.com/6502ts/6502.ts) by Christian Speckner, which runs the game on the web page. The SaveKey and AtariVox, and the earlier notes on how a game talks to them. The games this one learns from, credited with their makers in [`PRIOR-ART.md`](PRIOR-ART.md). No code, text, names, maps or artwork is taken from any of them.

## How the work is checked

- I play the builds. I played each stage of the look test, the two later test cartridges and each step of the open-world game in Stella, and what I said after each one changed the next. I have played the arcade build in the browser, and the wrapping town and the level chooser on the title came from that. The old wire's quest has been played and checked a step at a time; playing it from the first clue to an ending in one sitting is next.
- The web page is opened in a browser with no window, each game is switched on, and a picture is taken. For the open-world game a script also pressed the keys and drove the van into the town.
- Every build is run in an emulator with no window, and every frame must be 262 TV lines. A frame at the start of each game is the wrong length; the cause is not yet found.
- Scripted drives check that the van reaches every room, stops at walls and at the town's edge, gives way to people, bumps the car, collects and delivers a parcel, and that three lost parcels end the game.
- The tool that makes the rooms refuses a town where a road leaves one room and meets a wall in the next.
- Saving in the open-world game is checked against a model of the SaveKey's memory chip that a generative AI model also wrote, so the two could share a mistake; a real SaveKey, and Stella's, are the next things to try it with.
- A Harmony cartridge on a real Atari 2600 is the next place I will play it.

## The project history

The commits carry a co-author line that names the model which helped. Treat the whole of *Dot & Dash* as made with AI help.

More of this kind of work is at [2600.retroverse.studio](https://2600.retroverse.studio/) and [worlds.retroverse.studio](https://worlds.retroverse.studio/), and the way of working is the subject of the book [*Design the Game, Direct the AI*](https://michael-borck.github.io/design-the-game-direct-ai/).
