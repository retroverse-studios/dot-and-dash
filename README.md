# Dot & Dash

A courier game for the **Atari 2600**. You drive the firm's van round a town of coloured blocks, seen from above, one screen at a time. Find the blinking address, collect the parcel, and deliver it before the clock runs out. No ARM chip in the cartridge.

**Play it:** https://dot-and-dash.retroverse.studio/

**Status, 2026-12-14:** two games, both playable on the page above. Neither is final.

| | Where it is |
| --- | --- |
| **The arcade game**, an 8K cartridge | Plays as a test build: a title, four rooms that wrap round, traffic, people, parcel jobs against a clock that speeds up, a map on held fire, a score and three lives. Not yet run on a real console. [`arcade/`](arcade/) |
| **The open-world game**, a 32K cartridge | Plays, and still changing: a title, options, a town of sixty rooms in four districts, jobs with named addresses, a clock, pay, a map that shows the roads, weather and times of day, an end to the shift, a depot where pay buys a scooter, a lorry and permits for more districts, four quests, a notebook, and saving to a SaveKey or AtariVox. [`open-world/`](open-world/), [`docs/01-spec.md`](docs/01-spec.md) |

## Read

| File | What |
| --- | --- |
| [`BRIEF.md`](BRIEF.md) | The idea, what is settled and why, and what the 2600 can draw |
| [`docs/01-spec.md`](docs/01-spec.md) | Draft specification for the open-world game. Not agreed |
| [`docs/02-lore-and-quests.md`](docs/02-lore-and-quests.md) | The town's history and the four quests of the open-world game, with what was built and what changed |
| [`model/README.md`](model/README.md) | The van as a model to print in 3D: an STL file and its OpenSCAD source |
| [`arcade/README.md`](arcade/README.md) | The arcade game: how to build, play and check it |
| [`look-test/README.md`](look-test/README.md) | The first test ROM, kept as it was when the look was judged |
| [`text-test/README.md`](text-test/README.md) | Test ROM 1 for the open-world game: twelve letters under the town |
| [`town-test/README.md`](town-test/README.md) | Test ROM 2: sixty rooms in a 32K cartridge, with city limits and a map that fills in |
| [`open-world/README.md`](open-world/README.md) | The open-world game so far: title, options, jobs with named addresses, a clock and pay in the town of sixty rooms, the end of the shift, the depot, and saving |
| [`site/handbook-2.html`](site/handbook-2.html) | The open-world game's manual, written as the firm's second handbook |
| [`PRIOR-ART.md`](PRIOR-ART.md) | The games this one learns from, and their makers |
| [`MAKING-OF.md`](MAKING-OF.md) | The order things happened in: the test cartridges, the options turned down, and what changed after playing each step |
| [`AI-USE.md`](AI-USE.md) | Which parts generative AI models made, what Michael did, and how the work is checked |
| [`site/manual.html`](site/manual.html) | The arcade game's manual, as the firm's handbook for drivers. [Read it on the site](https://dot-and-dash.retroverse.studio/manual.html) |
| [`site/print/`](site/print/) | Things to print: the arcade game's box and labels (`tools/print_art.py`), and for the open-world game the town map, the firm's paperwork, a paper van and the driver's logbook (`tools/print_extras.py`) |
| [`docs/ideas.md`](docs/ideas.md) | Ideas put aside for later, among them a board game |
| [`TODO.md`](TODO.md) | Box, label, maps, a van to print |
| [`art/README.md`](art/README.md) | The painting and how it was made |
| [`site/`](site/) | The web page, published to GitHub Pages |

## Build

Needs `dasm`, Python 3 and, to play, Stella. The scripted checks use a Node script kept outside this repo.

```
cd arcade
make          build build/dotdash.bin
make run      play it in Stella
make publish  copy the ROM to the web page's folder
```

The same three commands work in `open-world/`. The page's player takes either ROM: `?game=open` in the address chooses the open-world game.

`python3 tools/check_page.py` opens the web page in headless Chrome, switches the player on and saves a screenshot.

## Related

- [Wake Diver](https://github.com/retroverse-studios/wake-diver), [Long Haul](https://github.com/retroverse-studios/long-haul) and [Last Spur](https://github.com/retroverse-studios/last-spur): sibling cartridges.
- [Atari Lab Kit](https://github.com/retroverse-studios/atari-lab-kit): the picture, text and test tools the open-world game may be built on.

## Who made this, and how

I have followed the Atari 2600 scene for years, mostly from the edges, and I am not an expert on this machine. The people credited in [`PRIOR-ART.md`](PRIOR-ART.md) are.

Working with generative AI models lets me make things I could not make on my own. The design documents, the code, the tests, the pictures and the web page here were made by generative AI models under my direction. I chose what the game is, and I check the work by playing it. I do not review the code line by line; automated checks do that job. [`AI-USE.md`](AI-USE.md) says which parts the models made and how the work is checked.

## Licence

Code under the MIT licence ([`LICENSE`](LICENSE)). Documents and pictures under CC BY-NC-SA 4.0 ([`LICENSE-DOCS`](LICENSE-DOCS)).
