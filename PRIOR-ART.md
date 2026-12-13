# Prior art and inspiration

Dot & Dash stands on other people's games. This file names them, says what it learned from each, and says what it does differently.

**How it borrows.** Ideas and lessons, credited here. No code, text, names, maps, levels or artwork from any other game.

## On the Atari 2600

| Game | Who and when | What Dot & Dash learned | What it does differently |
| --- | --- | --- | --- |
| **Adventure** | Warren Robinett, Atari, 1980 | A world made of rooms, each one screen, that change when you cross the edge. Walls made from the playfield | A town of streets and buildings, a van, traffic and people, and jobs against a clock |
| **Doggone It!** | Code and design by Andrew Pauley; label, manual and box by Herbie Hollar; illustrations by Charles Akins. Sold by AtariAge | It was here first with a delivery driver on the 2600. Its truck shows the parcels left to deliver, and each of its screens has its own colours and shapes | Doggone It! is on foot, on three single screens, carrying parcels past dogs. Dot & Dash is driving, across a town, finding addresses |

## From the arcades

| Game | Who and when | What Dot & Dash learned |
| --- | --- | --- |
| **Rally-X** | Namco, 1980 | A car in a maze of coloured blocks, seen from above, with a map of where things are |

## The idea

The game began from a short list of features for an open-world city game that Michael brought to the first session: a city to explore, vehicles, courier jobs and money, people and traffic, weather, day and night, and saved progress. Its name and setting were not used. The note itself is not kept in this repo.

## Saving

| What | Who and when | What Dot & Dash learned |
| --- | --- | --- |
| **AtariVox** and **SaveKey** | Richard Hutchinson | A small memory chip in the second joystick port that any cartridge can save to |
| **AtariVox EEPROM driver** (`i2c.inc`) | Alex Herbert, 2004 | Which two of the port's lines are the chip's clock and data, and how to drive them from a 2600. Dot & Dash's routines are written afresh from that and from how the chip's two-wire bus works |

## The tools

People wrote the tools this is built and run with: the [dasm](https://dasm-assembler.github.io/) assembler, the [Stella](https://stella-emu.github.io/) emulator, and [6502.ts](https://github.com/6502ts/6502.ts) by Christian Speckner, which runs the game on the web page.

If something here is wrong or someone is missing, please [open an issue](https://github.com/retroverse-studios/dot-and-dash/issues).
