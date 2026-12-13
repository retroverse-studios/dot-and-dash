# Art: Dot & Dash

The painting at the top of the web page. Made with a generative image model
run on the author's own machine: limn, through SwarmUI, with the SDXL model
`juggernautXL_v9`. The model cannot spell, so the prompt asks for no
lettering and all type is set afterwards. The method is Wake Diver's, with a
cartoon style line in place of its airbrush one.

    STYLE="1980s saturday morning cartoon background painting, bold flat colours, thick clean outlines, cheerful, vintage video game box art, no text"
    NEG="text, letters, numbers, words, typography, logo, watermark, signature, frame, border, photo, 3d render, realistic, blurry, people faces close up"
    limn -m juggernautXL_v9 -s 1344x768 --seed SEED --negative "$NEG" -o hero-SEED.png "$STYLE, a small bright yellow courier delivery van driving along a rain-wet street at night through a little town of blocky colourful buildings lit with neon signs in pink, blue, green and orange, seen from high above at an angle, glowing windows, reflections on the road, a few tiny pedestrians on the pavement, a parcel on the van's roof rack, starry sky"


| File | Size | Seed | Notes |
| --- | --- | --- | --- |
| `hero.png` | 1344x768 | 47 | The van came out side-on at street level, not seen from above, and has no parcel on its roof |

| `box.png` | 832x1216 | 47 | The box and label painting. Same style and negative lines, with this scene: "a small bright yellow courier delivery van with a parcel tied on its roof rack speeding towards the viewer down a rain-wet street at night, a little town of blocky colourful buildings lit with neon signs in pink, blue, green and orange rising on both sides, glowing yellow windows, reflections on the road, a few tiny pedestrians on the pavement, starry sky above". Picked from seeds 47, 48, 49, 147, 247 and 347. The shop signs carry scribbles where the model tried to write |

`site/assets/hero.jpg` is the first picture saved as a JPEG.

`tools/print_art.py` sets the type over `box.png` and writes the box and
the two cartridge labels to `site/print/`.

## The colours

Michael liked the painting's colours on 2026-12-12, so they are the firm's
colours from here on: for the box, the label, the manual and the van model.
The web page takes them from the painting, and its style sheet in
`site/index.html` is where they are set.

| Name | Colour | Where it is used |
| --- | --- | --- |
| Van yellow | `#fcdc3c` | The van, the title, buttons |
| Neon pink | `#ff5fb7` | The ampersand, the dot and dash beside headings |
| Sign cyan | `#4fd6ff` | Links, the dot and dash under the title |
| Awning green | `#62e08a` | "Playable" labels |
| Lamp orange | `#ff9a3c` | "Coming" labels |
| Night | `#10122a` | The page's background, never pure black |
| Road | `#1f2347` | Cards and panels |
| Kerb | `#343a72` | Lines and borders |

Keep the same style line and seed family when painting more, so new
pictures sit beside this one: a rain-wet street at night, buildings in
flat pink, blue, green and purple with yellow windows, thick outlines.

Under CC BY-NC-SA 4.0 with the docs: `LICENSE-DOCS`.
