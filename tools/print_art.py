#!/usr/bin/env python3
"""The things to print for the arcade game: the box and the cartridge labels.

    python3 tools/print_art.py

Each is a page of HTML in build/print/, set in the landing page's type and
colours, and turned into a PDF to print and a PNG to look at by headless
Chrome. The method is Please Go On's. The paintings are art/box.png and
the landing page's (art/README.md), and the screens are the landing page's.

Writes site/print/. Needs Google Chrome ($CHROME). The fonts come from
Google Fonts, so Chrome needs the network.

Sizes, in inches:
  box         5 5/8 by 7 1/2, front and back, as two pages
  label       3.4 by 2.75, with an eighth to bleed on every side
  end label   3.0 by 0.65
"""
import os, shutil, subprocess, sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "build", "print")
DOWN = os.path.join(ROOT, "site", "print")
CHROME = os.environ.get("CHROME", "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome")

HEAD = """<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>{title}</title>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Bungee&family=Nunito:wght@400;700;800&display=swap">
<style>
:root {{ --van:#fcdc3c; --pink:#ff5fb7; --cyan:#4fd6ff; --green:#62e08a; --orange:#ff9a3c;
  --night:#10122a; --road:#1f2347; --kerb:#343a72; --ink:#f4f1e6; --soft:#b9bbd6;
  --disp:'Bungee', Impact, sans-serif; --body:'Nunito', system-ui, sans-serif; }}
* {{ box-sizing:border-box; margin:0; padding:0; }}
html, body {{ background:var(--night); color:var(--ink); font-family:var(--body);
  -webkit-print-color-adjust:exact; print-color-adjust:exact; }}
@page {{ size:{w}in {h}in; margin:0; }}
.page {{ width:{w}in; height:{h}in; position:relative; overflow:hidden; break-after:page; background:var(--night); }}
h1 {{ font:400 1em/.92 var(--disp); color:var(--van); letter-spacing:.01em; }}
h1 i {{ font-style:normal; color:var(--pink); }}
.dd {{ display:inline-flex; align-items:center; gap:.5em; }}
.dd b {{ width:1em; height:1em; border-radius:50%; background:var(--pink); display:block; }}
.dd u {{ width:3em; height:1em; border-radius:.3em; background:var(--cyan); display:block; }}
.caps {{ font:800 1em/1.2 var(--body); letter-spacing:.2em; text-transform:uppercase; }}
{css}
</style></head><body>
"""

BOX_CSS = """
.front .art { position:absolute; inset:0; background:url(box.png) center 62% / cover no-repeat; }
.front .shade { position:absolute; left:0; right:0; top:0; height:3.3in;
  background:linear-gradient(#10122a 0, #10122af0 46%, #10122a00 100%); }
.front .foot { position:absolute; left:0; right:0; bottom:0; height:1.1in;
  background:linear-gradient(#10122a00 0, #10122af5 60%); }
.front .brand { position:absolute; left:.4in; right:.4in; top:.34in; display:flex; justify-content:space-between;
  font-size:8.5px; color:var(--soft); }
.front h1 { position:absolute; left:.36in; top:.62in; font-size:74px; text-shadow:0 .04in 0 #0b0d1f; }
.front .tag { position:absolute; left:.4in; top:2.28in; font:800 15px/1.25 var(--body); color:var(--ink); }
.front .dd { position:absolute; left:.4in; top:2.02in; font-size:9px; }
.front .foot div { position:absolute; left:.4in; right:.4in; bottom:.3in; display:flex; justify-content:space-between;
  font-size:8px; }
.front .foot span:last-child { color:var(--soft); }

.back { padding:.42in .4in; }
.back h1 { font-size:30px; }
.back .lead { font:800 16px/1.35 var(--body); color:var(--van); margin:.16in 0 .1in; }
.back p { font:400 11.5px/1.5 var(--body); margin-bottom:.09in; }
.back .shots { display:grid; grid-template-columns:repeat(3,1fr); gap:.12in; margin:.16in 0 .05in; }
.back .shots img { width:100%; display:block; border:2px solid var(--kerb); border-radius:.05in; image-rendering:pixelated; }
.back .shots span { display:block; font:700 8px/1.3 var(--body); color:var(--soft); margin-top:.04in; }
.back ul { list-style:none; margin:.14in 0; display:grid; grid-template-columns:1fr 1fr; gap:.05in .2in; }
.back li { font:700 10.5px/1.35 var(--body); padding-left:.2in; position:relative; }
.back li::before { content:""; position:absolute; left:0; top:.045in; width:.09in; height:.09in; border-radius:50%; background:var(--pink); }
.back li:nth-child(even)::before { border-radius:.02in; width:.14in; height:.06in; top:.06in; background:var(--cyan); }
.back .spec { position:absolute; left:.4in; right:.4in; bottom:1.02in; border-top:2px solid var(--kerb); border-bottom:2px solid var(--kerb);
  padding:.09in 0; display:flex; justify-content:space-between; font-size:7.5px; color:var(--van); }
.back .strip { position:absolute; left:.4in; right:.4in; bottom:1.62in; height:1.3in; border-radius:.06in;
  border:2px solid var(--kerb); background:url(hero.jpg) center 55% / cover no-repeat; }
.back .small { position:absolute; left:.4in; right:.4in; bottom:.34in; font:400 7.6px/1.5 var(--body); color:var(--soft); }
.back .small b { color:var(--ink); }
"""

LABEL_CSS = """
.front .art { position:absolute; left:0; right:0; top:.86in; bottom:0; background:url(box.png) center 66% / cover no-repeat; }
.front .fade { position:absolute; left:0; right:0; bottom:0; height:.7in; background:linear-gradient(#10122a00, #10122af2 70%); }
.front h1 { position:absolute; left:.28in; top:.24in; font-size:33px; }
.front .brand { position:absolute; right:.28in; top:.3in; font-size:5.5px; color:var(--soft); text-align:right; line-height:1.7; }
.front .rule { position:absolute; left:0; right:0; top:.8in; height:.06in; background:linear-gradient(90deg, var(--pink) 0 33.3%, var(--van) 0 66.6%, var(--cyan) 0); }
.front .foot { position:absolute; left:.28in; right:.28in; bottom:.24in; display:flex; justify-content:space-between; font-size:6.5px; }
.end h1 { position:absolute; left:.2in; top:.19in; font-size:20px; }
.end .dd { position:absolute; right:.2in; top:.17in; font-size:7px; }
.end .brand { position:absolute; right:.2in; top:.38in; font-size:5px; color:var(--soft); }
.end .rule { position:absolute; left:0; right:0; top:0; height:.05in; background:linear-gradient(90deg, var(--pink) 0 33.3%, var(--van) 0 66.6%, var(--cyan) 0); }
"""


def page(name, title, w, h, css, body):
    with open(os.path.join(OUT, name + ".html"), "w") as f:
        f.write(HEAD.format(title=title, w=w, h=h, css=css) + body + "\n</body></html>\n")


def box():
    body = """<div class="page front" id="a">
  <div class="art"></div><div class="shade"></div>
  <div class="brand caps"><span>RetroVerse Studios</span><span>For the Atari 2600</span></div>
  <h1>Dot <i>&amp;</i><br>Dash</h1>
  <span class="dd"><b></b><u></u></span>
  <p class="tag">Collect it. Deliver it.<br>Do it again, faster.</p>
  <div class="foot"><div class="caps"><span>Video game cartridge · 8K · one driver</span><span>Not made or endorsed by Atari</span></div></div>
</div>
<div class="page back" id="b">
  <h1>Dot <i>&amp;</i> Dash</h1>
  <p class="lead">You are the new driver. The van is yellow, the town is small, and the clock has already started.</p>
  <p>A blinking dash marks an address. Drive onto it to collect the parcel, find where it goes, and deliver it before the clock runs out. Every delivery makes the next clock shorter. Lose three parcels and your shift is over.</p>
  <p>The streets are not empty. Keep clear of the traffic, and give way to the people: the van cannot move while it touches one.</p>
  <div class="shots">
    <div><img src="title.png" alt=""><span>Choose your level on the title.</span></div>
    <div><img src="town.png" alt=""><span>The main road, the clock and your score.</span></div>
    <div><img src="map.png" alt=""><span>Hold the button for the map.</span></div>
  </div>
  <ul>
    <li>A town of four rooms that wraps round</li>
    <li>Three levels: Easy, Normal and Hard</li>
    <li>Night or day, on the Colour/B&amp;W switch</li>
    <li>Your last score and your best, on the title</li>
  </ul>
  <div class="strip"></div>
  <div class="spec caps"><span>One driver</span><span>Joystick</span><span>8K cartridge</span><span>No extra chips</span></div>
  <p class="small"><b>dot-and-dash.retroverse.studio</b> has the game to play in a browser and the driver's handbook.
  Made by RetroVerse Studios with the help of generative AI models, under the direction of Michael Borck. The repository's AI-USE.md says how.
  This is a test build and may change. Atari and Atari 2600 are trademarks of their owner, which has no part in this.</p>
</div>"""
    page("box", "Dot & Dash: the box", 5.625, 7.5, BOX_CSS, body)


def label():
    body = """<div class="page front">
  <div class="art"></div><div class="fade"></div>
  <h1>Dot <i>&amp;</i> Dash</h1>
  <div class="brand caps">RetroVerse<br>Studios</div>
  <div class="rule"></div>
  <div class="foot caps"><span>A courier game for one driver</span><span>8K</span></div>
</div>"""
    page("label", "Dot & Dash: the label", 3.65, 3.0, LABEL_CSS, body)
    body = """<div class="page end">
  <div class="rule"></div>
  <h1>Dot <i>&amp;</i> Dash</h1>
  <span class="dd"><b></b><u></u></span>
  <span class="brand caps">RetroVerse Studios</span>
</div>"""
    page("label-end", "Dot & Dash: the end label", 3.0, 0.65, LABEL_CSS, body)


def chrome(*args):
    subprocess.run([CHROME, "--headless=new", "--hide-scrollbars", "--disable-gpu",
                    "--virtual-time-budget=10000", *args], check=True, capture_output=True)


def render(name, w, h, dpi, pages=1):
    """build/print/name.html to site/print/dot-and-dash-name.pdf, and a PNG of each page."""
    html = "file://" + os.path.join(OUT, name + ".html")
    pdf = os.path.join(DOWN, f"dot-and-dash-{name}.pdf")
    chrome("--no-pdf-header-footer", f"--print-to-pdf={pdf}", html)
    made = [pdf]
    if pages == 1:
        png = os.path.join(DOWN, f"dot-and-dash-{name}.png")
        chrome(f"--window-size={round(w * 96)},{round(h * 96)}",
               f"--force-device-scale-factor={dpi / 96}", f"--screenshot={png}", html)
        made.append(png)
    else:                                   # one tall shot, cut into its pages
        tall = os.path.join(OUT, name + "-all.png")
        chrome(f"--window-size={round(w * 96)},{round(h * 96) * pages}",
               f"--force-device-scale-factor={dpi / 96}", f"--screenshot={tall}", html)
        im = Image.open(tall)
        step = im.height // pages
        for n, side in zip(range(pages), ("front", "back")):
            png = os.path.join(DOWN, f"dot-and-dash-{name}-{side}.png")
            im.crop((0, n * step, im.width, (n + 1) * step)).save(png, optimize=True)
            made.append(png)
    for f in made:
        print(f"print_art: {os.path.relpath(f, ROOT)}, {os.path.getsize(f) // 1024}K")


def main():
    if not os.path.exists(CHROME):
        sys.exit(f"Chrome not found at {CHROME}. Set $CHROME.")
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(DOWN, exist_ok=True)
    shutil.copy(os.path.join(ROOT, "art", "box.png"), OUT)
    shutil.copy(os.path.join(ROOT, "site", "assets", "hero.jpg"), OUT)
    for name in ("title", "town", "map"):
        im = Image.open(os.path.join(ROOT, "site", "assets", name + ".png"))
        im.resize((im.width * 2, im.height * 2), Image.NEAREST).save(os.path.join(OUT, name + ".png"))
    box()
    label()
    render("box", 5.625, 7.5, 300, pages=2)
    render("label", 3.65, 3.0, 300)
    render("label-end", 3.0, 0.65, 300)


if __name__ == "__main__":
    main()
