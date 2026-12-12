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

`site/assets/hero.jpg` is the same picture saved as a JPEG.

Under CC BY-NC-SA 4.0 with the docs: `LICENSE-DOCS`.
