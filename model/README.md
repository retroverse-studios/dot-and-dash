# The van, to print in 3D

A model of the firm's van: 80 mm long, 38 mm wide and 47 mm tall with the
parcel on its roof. DOT & DASH and the dot and dash are cut 0.8 mm into each
side.

| File | What it is |
| --- | --- |
| `van.scad` | The model, written for [OpenSCAD](https://openscad.org/). Change `scale_to` for another size |
| `van.stl` | The model built from it, ready for a slicer |
| `van.png` | A picture of it |

Build it again with `openscad -o van.stl van.scad`.

The underside slopes in at 45 degrees and the wheels are part of the body, so
it is shaped to print on its underside without supports. It has not been
printed yet. The lettering is small: a 0.4 mm nozzle and 0.2 mm layers or
finer should show it, and a filament change at the last layers of the parcel
would give the string its own colour.

The model was written by generative AI models and checked only as pictures.
See [`AI-USE.md`](../AI-USE.md). Under CC BY-NC-SA 4.0 with the other
pictures: [`LICENSE-DOCS`](../LICENSE-DOCS).
