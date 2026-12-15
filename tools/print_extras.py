#!/usr/bin/env python3
"""More things to print, for the open-world game: the town map, the firm's
paperwork, a paper van to cut and fold, and the driver's logbook.

    python3 tools/print_extras.py

Each is a page of HTML in build/print/, turned into a PDF by headless Chrome,
the way tools/print_art.py does it. The map is drawn from the same town the
cartridge holds: this imports open-world/tools/make_town.py and asks it for
the rooms and the addresses, so the paper cannot drift from the game.

Writes site/print/. Needs Google Chrome ($CHROME). The fonts come from
Google Fonts, so Chrome needs the network.

Pages, all for a home printer, light on ink:
  keywick-map.pdf        A3 landscape (prints on A4 with "fit to page"): the
                         town with its forty addresses, then a blank copy
  firm-paperwork.pdf     A4, three pages to cut up
  paper-van.pdf          A4 landscape, two pages: the van, then buildings
  drivers-logbook.pdf    A4, two pages
"""
import os, subprocess, sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "build", "print")
DOWN_TO = os.path.join(ROOT, "site", "print")
CHROME = os.environ.get("CHROME", "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome")
sys.path.insert(0, os.path.join(ROOT, "open-world", "tools"))
import make_town as T  # noqa: E402

SITE = "dot-and-dash.retroverse.studio"

HEAD = """<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>{title}</title>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Bungee&family=Nunito:wght@400;700;800&family=Special+Elite&display=swap">
<style>
:root {{ --van:#f2c500; --pink:#e0489b; --cyan:#1aa7d8; --green:#2f9e5b; --orange:#e07b1a; --red:#c8372d;
  --ink:#1b1d33; --soft:#5d6080; --line:#b9bbd0; --paper:#fffdf6; --buff:#f4ecd8;
  --disp:'Bungee', Impact, sans-serif; --body:'Nunito', system-ui, sans-serif; --type:'Special Elite', 'Courier New', monospace; }}
* {{ box-sizing:border-box; margin:0; padding:0; }}
html, body {{ background:#fff; color:var(--ink); font-family:var(--body);
  -webkit-print-color-adjust:exact; print-color-adjust:exact; }}
@page {{ size:{w}mm {h}mm; margin:0; }}
.page {{ width:{w}mm; height:{h}mm; position:relative; overflow:hidden; break-after:page; padding:{pad}mm; }}
.dd {{ display:inline-flex; align-items:center; gap:.45em; vertical-align:middle; }}
.dd b {{ width:.8em; height:.8em; border-radius:50%; background:var(--pink); display:block; }}
.dd u {{ width:2.4em; height:.8em; border-radius:.25em; background:var(--cyan); display:block; }}
.caps {{ font:800 1em/1.2 var(--body); letter-spacing:.16em; text-transform:uppercase; }}
.firm {{ font:400 1em/1 var(--disp); color:var(--ink); }}
.firm i {{ font-style:normal; color:var(--pink); }}
.foot {{ position:absolute; left:{pad}mm; right:{pad}mm; bottom:5mm; font:400 7.5pt/1.3 var(--body); color:var(--soft);
  display:flex; justify-content:space-between; }}
{css}
</style></head><body>
"""


def write(name, title, w, h, css, body, pad=10):
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, name + ".html")
    with open(path, "w") as f:
        f.write(HEAD.format(title=title, w=w, h=h, css=css, pad=pad) + body + "</body></html>\n")
    pdf = os.path.join(OUT, name + ".pdf")
    subprocess.run([CHROME, "--headless=new", "--hide-scrollbars", "--disable-gpu", "--virtual-time-budget=8000",
                    "--no-pdf-header-footer", f"--print-to-pdf={pdf}", "file://" + path],
                   timeout=120, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    assert os.path.getsize(pdf) > 2000, pdf
    os.makedirs(DOWN_TO, exist_ok=True)
    with open(pdf, "rb") as a, open(os.path.join(DOWN_TO, name + ".pdf"), "wb") as b:
        b.write(a.read())
    print("wrote", os.path.join("site", "print", name + ".pdf"))


def foot(what):
    return f'<div class="foot"><span>{what}</span><span>{SITE}</span></div>'


# ---------------------------------------------------------------- the map

# The districts' colours on paper: pale, so the sheet takes little ink and
# pencil shows on it. The key is the high digit of the 2600 colour.
PALE = {0x1: (236, 229, 150), 0x2: (245, 208, 150), 0x3: (245, 190, 160), 0x4: (242, 172, 172),
        0x5: (240, 176, 214), 0x6: (212, 184, 240), 0x7: (190, 186, 244), 0x8: (176, 194, 244),
        0x9: (170, 208, 244), 0xA: (168, 222, 236), 0xB: (166, 228, 214), 0xC: (178, 228, 184),
        0xD: (212, 230, 166), 0xF: (230, 212, 176)}
LETTERS = "ABCDEFGHIJ"
RW, RH = 240, 160                      # a room in the picture, in dots


def town_picture(path):
    rooms = T.build()
    cw, ch = RW // (2 * T.COLS), RH // T.ROWS
    im = Image.new("RGB", (T.ACROSS * RW, T.DOWN * RH), (255, 255, 255))
    px = im.load()
    for i, rows in enumerate(rooms):
        x0, y0 = (i % T.ACROSS) * RW, (i // T.ACROSS) * RH
        bands = T.DISTRICTS[T.district(i % T.ACROSS, i // T.ACROSS)][1]
        for r, row in enumerate(rows):
            b = max(k for k, (first, _) in enumerate(bands) if first <= r)
            col = PALE[bands[b][1]]
            for c, cell in enumerate(row + row[::-1]):
                if cell != "#":
                    continue
                for yy in range(ch):
                    for xx in range(cw):
                        px[x0 + c * cw + xx, y0 + r * ch + yy] = col
    im.save(path)
    return rooms


MAP_CSS = """
.top { display:flex; align-items:flex-end; justify-content:space-between; margin-bottom:4mm; }
.top h1 { font:400 30pt/1 var(--disp); }
.top h1 small { font:800 11pt/1 var(--body); letter-spacing:.18em; text-transform:uppercase; color:var(--soft); display:block; margin-bottom:2mm; }
.top p { font:400 9.5pt/1.4 var(--body); max-width:150mm; color:var(--soft); text-align:right; }
.wrapmap { position:relative; margin:6mm 0 0 7mm; width:390mm; height:168mm; }
.wrapmap img { width:100%; height:100%; display:block; image-rendering:pixelated; }
.grid { position:absolute; inset:0; display:grid; grid-template-columns:repeat(10,1fr); grid-template-rows:repeat(6,1fr);
  border:.5mm solid var(--ink); }
.grid div { border:.15mm dashed #8d90ad; }
.blank .grid div { border:.2mm solid #8d90ad; background:
  linear-gradient(#fff0 calc(50% - 1.6mm), #eceef6 calc(50% - 1.6mm), #eceef6 calc(50% + 1.6mm), #fff0 calc(50% + 1.6mm)); }
.col, .rowl { position:absolute; font:400 10pt/1 var(--disp); color:var(--soft); }
.col { top:-6mm; width:10%; text-align:center; } .rowl { left:-7mm; height:16.666%; display:flex; align-items:center; }
.dist { position:absolute; width:50%; height:50%; pointer-events:none; }
.dist span { position:absolute; right:2mm; bottom:1.2mm; z-index:2; font:400 9pt/1 var(--disp); letter-spacing:.06em; color:var(--ink);
  background:#fffc; padding:.6mm 1.4mm; border-radius:1mm; }
.dist.d1, .dist.d3 { border-left:.6mm solid var(--ink); } .dist.d2, .dist.d3 { border-top:.6mm solid var(--ink); }
.mark { position:absolute; width:5.2mm; height:5.2mm; margin:-2.6mm 0 0 -2.6mm; border-radius:50%; background:var(--ink); color:#fff;
  font:800 7.5pt/5.2mm var(--body); text-align:center; }
.depot { position:absolute; margin:-3.2mm 0 0 -8mm; width:16mm; text-align:center; background:var(--van); border:.3mm solid var(--ink);
  font:400 7pt/5.4mm var(--disp); border-radius:1mm; }
.index { display:grid; grid-template-columns:repeat(4,1fr) 1.25fr; gap:6mm; margin:7mm 0 0 7mm; width:390mm; }
.index h2 { font:400 10pt/1 var(--disp); margin-bottom:1.6mm; border-bottom:.3mm solid var(--ink); padding-bottom:1.2mm; }
.index ol { list-style:none; columns:2; column-gap:4mm; font:700 8.6pt/1.62 var(--body); }
.index li { display:flex; gap:1.6mm; break-inside:avoid; }
.index li b { width:5mm; text-align:right; color:var(--soft); font-weight:800; }
.index li i { font-style:normal; margin-left:auto; color:var(--soft); font-weight:800; min-width:8mm; text-align:right; }
.blank .index li i { border-bottom:.2mm solid var(--soft); height:4.2mm; }
.index .how p { font:400 8.6pt/1.45 var(--body); margin-bottom:1.6mm; }
"""


def map_page(rooms, addrs, blank):
    cols = "".join(f'<div class="col" style="left:{x * 10}%">{LETTERS[x]}</div>' for x in range(T.ACROSS))
    rws = "".join(f'<div class="rowl" style="top:{y * 100 / 6:.3f}%">{y + 1}</div>' for y in range(T.DOWN))
    cells = "<div></div>" * 60
    dists = "".join(f'<div class="dist d{d}" style="left:{50 * (d % 2)}%;top:{50 * (d // 2)}%"><span>{T.DISTRICTS[d][0]}</span></div>'
                    for d in range(4))
    marks = ""
    if not blank:
        for n, (_, i, x, y) in enumerate(addrs, 1):
            row = (85 - y) / 4
            fx = (i % T.ACROSS + (x + 4) / 160) / T.ACROSS * 100
            fy = (i // T.ACROSS + (row + 0.5) / T.ROWS) / T.DOWN * 100
            marks += f'<div class="mark" style="left:{fx:.2f}%;top:{fy:.2f}%">{n}</div>'
    dx, dy = T.START
    marks += f'<div class="depot" style="left:{(dx + .5) * 10}%;top:{(dy + .5) * 100 / 6:.2f}%">DEPOT</div>'
    lists = ""
    for d in range(4):
        items = ""
        for n, (name, i, _, _) in enumerate(addrs, 1):
            if (n - 1) // 10 != d:
                continue
            ref = "" if blank else f"{LETTERS[i % T.ACROSS]}{i // T.ACROSS + 1}"
            items += f"<li><b>{n}</b>{name.title() if name != 'PIER 3' else 'Pier 3'}<i>{ref}</i></li>"
        lists += f"<div><h2>{T.DISTRICTS[d][0]}</h2><ol>{items}</ol></div>"
    if blank:
        how = ("<p>This copy is for drivers who would sooner find the town themselves.</p>"
               "<p>Each square is one screen. The grey band is the main road, which runs through every room. "
               "Draw the side roads as you find them, and where a road leaves a room at the top or the bottom.</p>"
               "<p>When a job names an address, write its square beside the name.</p>")
        title, sub = "Keywick, as you find it", "A map to fill in"
        note = "The cartridge does not keep the rooms you have found when it is switched off. This sheet does."
        img = ""
    else:
        how = ("<p>Each square is one screen of the game. The van leaves a room by a road at its edge and arrives in the next square.</p>"
               "<p>The numbered marks are the forty addresses. A job names one; find its number here and its square on the map.</p>"
               "<p>The firm starts with a permit for Old Town. The depot sells the other three.</p>")
        title, sub = "Keywick", "The firm's map of the town"
        note = "Drawn from the town the cartridge holds. The roads are white and the buildings are coloured. North is at the top."
        img = '<img src="town.png" alt="">'
    return f"""<div class="page {'blank' if blank else ''}">
<div class="top"><h1><small>{sub}</small>{title}</h1><p>{note}</p></div>
<div class="wrapmap">{img}<div class="grid">{cells}</div>{dists}{cols}{rws}{marks}</div>
<div class="index">{lists}<div class="how"><h2>How to read it</h2>{how}</div></div>
{foot('<span class="firm">Dot <i>&amp;</i> Dash</span> &nbsp;couriers, Keywick. The open-world game for the Atari 2600.')}
</div>"""


def town_map():
    os.makedirs(OUT, exist_ok=True)
    rooms = town_picture(os.path.join(OUT, "town.png"))
    addrs = T.addresses(rooms)
    assert len(addrs) == 40
    write("keywick-map", "Keywick: the town map", 420, 297, MAP_CSS,
          map_page(rooms, addrs, False) + map_page(rooms, addrs, True), pad=11)


# ---------------------------------------------------------- the paperwork

MORSE = {"A": ".-", "B": "-...", "C": "-.-.", "D": "-..", "E": ".", "F": "..-.", "G": "--.", "H": "....", "I": "..",
         "J": ".---", "K": "-.-", "L": ".-..", "M": "--", "N": "-.", "O": "---", "P": ".--.", "Q": "--.-", "R": ".-.",
         "S": "...", "T": "-", "U": "..-", "V": "...-", "W": ".--", "X": "-..-", "Y": "-.--", "Z": "--.."}

PAPER_CSS = """
.cut { border:.25mm dashed #8d90ad; position:relative; background:var(--paper); }
.cut::before { content:"\\2702"; position:absolute; left:-1.5mm; top:-3.4mm; font-size:9pt; color:#8d90ad; }
.sheet { display:grid; gap:7mm; }
.hd { display:flex; justify-content:space-between; align-items:flex-end; border-bottom:.5mm solid var(--ink); padding-bottom:1.6mm; margin-bottom:2.4mm; }
.hd .firm { font-size:17pt; } .hd small { font:800 7pt/1.3 var(--body); letter-spacing:.14em; text-transform:uppercase; color:var(--soft); text-align:right; }
.f { display:flex; align-items:flex-end; gap:2mm; font:800 7.5pt/1 var(--body); letter-spacing:.12em; text-transform:uppercase; color:var(--soft); margin-top:5.2mm; }
.f u { flex:1; border-bottom:.25mm solid var(--ink); height:1mm; text-decoration:none; }
.f.two { display:grid; grid-template-columns:1fr 1fr; gap:5mm; } .f.two span { display:flex; align-items:flex-end; gap:2mm; }
.tick { display:grid; grid-template-columns:1fr 1fr; gap:1.4mm 5mm; margin-top:3mm; font:700 8.6pt/1.3 var(--body); }
.tick span::before { content:""; display:inline-block; width:3mm; height:3mm; border:.3mm solid var(--ink); margin-right:1.8mm; vertical-align:-.5mm; }
.small { font:400 7.4pt/1.4 var(--body); color:var(--soft); margin-top:3mm; }

.docket { padding:6mm 7mm; height:76mm; }
.docket .no { font:400 12pt/1 var(--type); color:var(--red); }
.missed { padding:6mm 7mm; height:76mm; background:var(--van); }
.missed h2 { font:400 21pt/1.02 var(--disp); margin:1mm 0 2mm; }
.missed p { font:700 9pt/1.4 var(--body); }
.missed .f, .missed .small { color:var(--ink); }

.flyer { padding:8mm; height:104mm; background:#fff; border:1.2mm solid var(--red); text-align:center; }
.flyer h2 { font:400 44pt/.95 var(--disp); color:var(--red); font-style:italic; letter-spacing:.02em; }
.flyer h3 { font:800 13pt/1.25 var(--body); letter-spacing:.16em; text-transform:uppercase; margin:2mm 0 4mm; }
.flyer p { font:700 10.5pt/1.45 var(--body); margin:0 auto 2.4mm; max-width:120mm; }
.flyer .big { font:400 17pt/1.15 var(--disp); color:var(--ink); margin:4mm auto; max-width:none; text-align:center; }
.flyer .strip { background:var(--red); color:#fff; font:800 9.5pt/1 var(--body); letter-spacing:.18em; text-transform:uppercase; padding:2.4mm; margin-top:4mm; }

.ticket { padding:6mm 7mm; height:88mm; background:#eef3f8; font-family:var(--type); }
.ticket h2 { font:400 15pt/1.1 var(--type); text-align:center; letter-spacing:.08em; }
.ticket h3 { font:400 9pt/1.3 var(--type); text-align:center; letter-spacing:.2em; margin:1mm 0 3mm; border-bottom:.3mm double var(--ink); padding-bottom:2mm; }
.ticket .tick, .ticket .f, .ticket .small { font-family:var(--type); letter-spacing:.04em; text-transform:none; color:var(--ink); }
.ticket .f { font-size:8.6pt; } .ticket .amount { font:400 13pt/1 var(--type); margin-top:4mm; }

.plain { padding:7mm; height:60mm; background:#d9c19a; font-family:var(--type); display:flex; flex-direction:column; justify-content:center; text-align:center; }
.plain h2 { font:400 25pt/1 var(--type); letter-spacing:.14em; }
.plain p { font:400 10pt/1.5 var(--type); margin-top:2.4mm; }
.plain .hole { position:absolute; left:5mm; top:50%; width:5mm; height:5mm; margin-top:-2.5mm; border-radius:50%; border:.3mm solid var(--ink); background:#fff; }

.code { padding:6mm 7mm; height:86mm; background:var(--buff); }
.code h2 { font:400 13pt/1.1 var(--type); letter-spacing:.06em; }
.code h3 { font:400 8pt/1.3 var(--type); letter-spacing:.16em; margin:1mm 0 3mm; border-bottom:.3mm solid var(--ink); padding-bottom:2mm; }
.code .abc { display:grid; grid-template-columns:repeat(4,1fr); gap:1.1mm 3mm; }
.code .abc div { display:flex; align-items:center; gap:2mm; font:400 10.5pt/1 var(--type); }
.code .abc i { display:inline-flex; gap:.9mm; align-items:center; }
.code .abc i b { width:1.7mm; height:1.7mm; border-radius:50%; background:var(--ink); display:block; }
.code .abc i u { width:4.6mm; height:1.7mm; border-radius:.6mm; background:var(--ink); display:block; }
.code p { font:400 8pt/1.45 var(--type); margin-top:3mm; }
.row2 { display:grid; grid-template-columns:1fr 1fr; gap:7mm; }
h1.pg { font:400 15pt/1 var(--disp); margin-bottom:1.5mm; } p.pg { font:400 9pt/1.4 var(--body); color:var(--soft); margin-bottom:6mm; }
"""


def morse(code):
    return "<i>" + "".join("<b></b>" if c == "." else "<u></u>" for c in code) + "</i>"


def docket(no):
    return f"""<div class="cut docket">
<div class="hd"><span class="firm">Dot <i>&amp;</i> Dash</span><small>Delivery docket<br><span class="no">No. {no}</span></small></div>
<div class="f">Collected from <u></u></div>
<div class="f">Deliver to <u></u></div>
<div class="f two"><span>District <u></u></span><span>Paid <u></u></span></div>
<div class="f two"><span>Driver <u></u></span><span>Received by <u></u></span></div>
<p class="small">Dot &amp; Dash, couriers, Market Row, Keywick. Begun in 1891 as the Dot &amp; Dash Telegraph Office.
What we carry, we keep safe.</p></div>"""


def missed():
    return """<div class="cut missed">
<div class="hd"><span class="firm">Dot <i>&amp;</i> Dash</span><small>Keywick</small></div>
<h2>Sorry,<br>we missed you</h2>
<p>We called with a parcel and the clock ran out before we found your door. It has gone back to the depot.</p>
<div class="f two"><span>Address <u></u></span><span>Time <u></u></span></div>
<p class="small">The driver was held up by: &nbsp;&#9744; traffic &nbsp;&#9744; a person crossing &nbsp;&#9744; rain &nbsp;&#9744; the wrong turning &nbsp;&#9744; Sergeant Hale</p>
</div>"""


def paperwork():
    abc = "".join(f"<div>{k} {morse(v)}</div>" for k, v in MORSE.items())
    p1 = f"""<div class="page"><h1 class="pg">The firm's paperwork</h1>
<p class="pg">Cut along the dashed lines. Dockets for the jobs you carry, and a card for the ones you lose.</p>
<div class="sheet"><div class="row2">{docket('0417')}{docket('0418')}</div><div class="row2">{docket('0419')}{missed()}</div>
<div class="row2">{missed()}{docket('0420')}</div></div>
{foot('Dot &amp; Dash: the firm&rsquo;s paperwork, sheet 1 of 3')}</div>"""
    p2 = f"""<div class="page"><h1 class="pg">Found in the town</h1>
<p class="pg">A flyer from the other firm, and a notice from the police station.</p>
<div class="sheet">
<div class="cut flyer"><h2>Pronto!</h2><h3>Parcels &middot; Keywick &middot; Fast</h3>
<p class="big">Still waiting for<br>the yellow van?</p>
<p>Our red vans are already in your street. If your courier is slow to collect, we collect. One low price, any district, no forms.</p>
<p>Ask at any address. Somebody there has used us.</p>
<div class="strip">First to the door gets the job</div></div>
<div class="cut ticket"><h2>KEYWICK CONSTABULARY</h2><h3>NOTICE TO A DRIVER</h3>
<div class="f">Vehicle <u></u> &nbsp; Firm <u></u></div>
<div class="f">Where stopped <u></u></div>
<p style="font:400 8.6pt/1.3 var(--type);margin-top:4mm">The driver was seen to:</p>
<div class="tick"><span>strike a motor car</span><span>crowd a person on foot</span><span>do so more than once</span><span>carry a parcel with no name on it</span></div>
<p class="amount">Fine: 5 &nbsp; (five), taken from the day's cash.</p>
<div class="f two"><span>Shift <u></u></span><span>Signed <u></u></span></div>
<p class="small">A clean drive is noticed too. I look away sooner than you think. &mdash; Sgt. Hale</p></div>
</div>{foot('Dot &amp; Dash: the firm&rsquo;s paperwork, sheet 2 of 3')}</div>"""
    p3 = f"""<div class="page"><h1 class="pg">From the docks, and from the old office</h1>
<p class="pg">Two labels of the kind tied to a plain parcel, and the telegraph office's code card.</p>
<div class="sheet">
<div class="row2"><div class="cut plain"><div class="hole"></div><h2>PIER 3</h2><p>No name. No docket.<br>Deliver, and be paid double.</p></div>
<div class="cut plain"><div class="hole"></div><h2>PIER 3</h2><p>Mr F. remembers a driver<br>who asks no questions.</p></div></div>
<div class="cut code"><h2>DOT &amp; DASH TELEGRAPH OFFICE</h2><h3>MARKET ROW, KEYWICK &middot; EST. 1891 &middot; THE OPERATOR'S CARD</h3>
<div class="abc">{abc}</div>
<p>A dot is one short press of the key. A dash is one long press. Leave a breath between letters.</p>
<p>Call signs. Market office: M. Customs house: C. Gasworks: G. Station: S. The private wire: P.</p></div>
</div>{foot('Dot &amp; Dash: the firm&rsquo;s paperwork, sheet 3 of 3')}</div>"""
    write("firm-paperwork", "Dot & Dash: the firm's paperwork", 210, 297, PAPER_CSS, p1 + p2 + p3, pad=12)


# ----------------------------------------------------------- the paper van

def net(x, y, L, W, H, sides, top, bottom=False, fill="#fff", tab=7):
    """A box to cut and fold, as SVG, in millimetres. Four sides in a strip:
    left (L wide), front (W), right (L), back (W). The roof hangs above the
    left side, and the floor below it when there is one. `sides` and `top`
    are functions that draw on a face given its width and height."""
    out = [f'<g transform="translate({x},{y + tab + W})">']
    def tabpoly(pts):
        out.append(f'<polygon points="{" ".join(f"{a:.2f},{b:.2f}" for a, b in pts)}" fill="#e9e9ef" stroke="#555" stroke-width=".2"/>')
    t = tab * .45
    # the glue tabs: round the roof, round the floor, and at the strip's end
    tabpoly([(0, -W), (t, -W - tab), (L - t, -W - tab), (L, -W)])
    tabpoly([(0, -W), (-tab, -W + t), (-tab, -t), (0, 0)])
    tabpoly([(L, -W), (L + tab, -W + t), (L + tab, -t), (L, 0)])
    if bottom:
        tabpoly([(0, H + W), (t, H + W + tab), (L - t, H + W + tab), (L, H + W)])
        tabpoly([(0, H), (-tab, H + t), (-tab, H + W - t), (0, H + W)])
        tabpoly([(L, H), (L + tab, H + t), (L + tab, H + W - t), (L, H + W)])
    end = 2 * L + 2 * W
    tabpoly([(end, 0), (end + tab, t), (end + tab, H - t), (end, H)])
    xs = [0, L, L + W, 2 * L + W]
    ws = [L, W, L, W]
    for k in range(4):
        out.append(f'<g transform="translate({xs[k]},0)"><rect width="{ws[k]}" height="{H}" fill="{fill}"/>{sides(k, ws[k], H)}</g>')
    out.append(f'<g transform="translate(0,{-W})"><rect width="{L}" height="{W}" fill="{fill}"/>{top(L, W)}</g>')
    if bottom:
        out.append(f'<g transform="translate(0,{H})"><rect width="{L}" height="{W}" fill="#d8d8de"/></g>')
    # cut round the outside (solid), fold on the inside lines (dashed)
    out.append(f'<rect x="0" y="0" width="{end}" height="{H}" fill="none" stroke="#222" stroke-width=".3"/>')
    out.append(f'<rect x="0" y="{-W}" width="{L}" height="{W}" fill="none" stroke="#222" stroke-width=".3"/>')
    if bottom:
        out.append(f'<rect x="0" y="{H}" width="{L}" height="{W}" fill="none" stroke="#222" stroke-width=".3"/>')
    folds = [(0, 0, L, 0)] + ([(0, H, L, H)] if bottom else [])
    for x1, y1, x2, y2 in folds:       # the roof and the floor fold too
        out.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{fill}" stroke-width=".5"/>')
        out.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="#222" stroke-width=".3" stroke-dasharray="1.4 1.2"/>')
    for fx in xs[1:]:
        out.append(f'<line x1="{fx}" y1="0" x2="{fx}" y2="{H}" stroke="#222" stroke-width=".3" stroke-dasharray="1.4 1.2"/>')
    out.append("</g>")
    return "".join(out)


def van_side(k, w, h):
    yel, ink, glass, pink, cyan = "#f7d117", "#1b1d33", "#bfe6f5", "#e0489b", "#1aa7d8"
    if k in (0, 2):                    # the long sides; the nose is towards the front face
        nose = w if k == 0 else 0
        s = -1 if k == 0 else 1        # which way the cab runs from the nose
        cab = f'<rect x="{min(nose, nose + s * 20)}" y="6" width="20" height="13" fill="{glass}" stroke="{ink}" stroke-width=".4" rx="1.5"/>'
        door = f'<line x1="{nose + s * 23}" y1="4" x2="{nose + s * 23}" y2="{h - 6}" stroke="{ink}" stroke-width=".3"/>'
        tx = (w - 23) / 2 if k == 0 else 23 + (w - 23) / 2
        name = (f'<text x="{tx}" y="{h / 2 + 1}" text-anchor="middle" font-family="Bungee, Impact, sans-serif" font-size="6.4" fill="{ink}">DOT '
                f'<tspan fill="{pink}">&amp;</tspan> DASH</text>'
                f'<circle cx="{tx - 8}" cy="{h / 2 + 6}" r="1.5" fill="{pink}"/><rect x="{tx - 4.5}" y="{h / 2 + 4.5}" width="12" height="3" rx="1" fill="{cyan}"/>')
        wheels = "".join(f'<circle cx="{cx}" cy="{h - 1}" r="6" fill="{ink}"/><circle cx="{cx}" cy="{h - 1}" r="2.4" fill="#c9c9d2"/>'
                         for cx in (14, w - 14))
        clip = f'<clipPath id="c{k}"><rect width="{w}" height="{h}"/></clipPath>'
        return f'{clip}<g clip-path="url(#c{k})"><rect width="{w}" height="{h}" fill="{yel}"/>{cab}{door}{name}{wheels}</g>'
    if k == 1:                         # the front
        return (f'<rect width="{w}" height="{h}" fill="{yel}"/><rect x="3" y="5" width="{w - 6}" height="14" rx="1.5" fill="{glass}" stroke="{ink}" stroke-width=".4"/>'
                f'<rect x="{w / 2 - 7}" y="23" width="14" height="5" rx="1" fill="{ink}"/>'
                f'<circle cx="5.5" cy="25.5" r="2.6" fill="#fff" stroke="{ink}" stroke-width=".4"/><circle cx="{w - 5.5}" cy="25.5" r="2.6" fill="#fff" stroke="{ink}" stroke-width=".4"/>'
                f'<rect x="1" y="{h - 4}" width="{w - 2}" height="2.6" fill="{ink}"/>')
    return (f'<rect width="{w}" height="{h}" fill="{yel}"/><rect x="3" y="4" width="{w - 6}" height="{h - 10}" fill="none" stroke="{ink}" stroke-width=".4"/>'
            f'<line x1="{w / 2}" y1="4" x2="{w / 2}" y2="{h - 6}" stroke="{ink}" stroke-width=".4"/>'
            f'<rect x="2" y="{h - 9}" width="4" height="3" fill="#c8372d"/><rect x="{w - 6}" y="{h - 9}" width="4" height="3" fill="#c8372d"/>'
            f'<rect x="1" y="{h - 4}" width="{w - 2}" height="2.6" fill="{ink}"/>')


def van_top(w, h):
    return (f'<rect width="{w}" height="{h}" fill="#f7d117"/><rect x="{w - 22}" y="3" width="1" height="{h - 6}" fill="#1b1d33" opacity=".5"/>'
            f'<rect x="14" y="{h / 2 - 7}" width="18" height="14" fill="#c9a777" stroke="#1b1d33" stroke-width=".4"/>'
            f'<line x1="23" y1="{h / 2 - 7}" x2="23" y2="{h / 2 + 7}" stroke="#1b1d33" stroke-width=".5"/>'
            f'<line x1="14" y1="{h / 2}" x2="32" y2="{h / 2}" stroke="#1b1d33" stroke-width=".5"/>')


def building(colour, trim, name, floors):
    def side(k, w, h):
        out = [f'<rect width="{w}" height="{h}" fill="{colour}"/><rect width="{w}" height="3" fill="{trim}"/>']
        fh = (h - 14) / floors
        n = max(2, int(w // 9))
        gap = w / n
        for f in range(floors):
            for i in range(n):
                out.append(f'<rect x="{i * gap + gap / 2 - 2.4:.2f}" y="{6 + f * fh:.2f}" width="4.8" height="{min(6, fh - 2.5):.2f}" fill="#fff7c9" stroke="#1b1d33" stroke-width=".25"/>')
        if k == 0:
            out.append(f'<rect x="{w / 2 - 3.5}" y="{h - 9}" width="7" height="9" fill="#1b1d33"/>')
            out.append(f'<text x="{w / 2}" y="{h - 10.5}" text-anchor="middle" font-family="Nunito, sans-serif" font-weight="800" font-size="2.9" letter-spacing=".3" fill="#1b1d33">{name}</text>')
        return "".join(out)
    def top(w, h):
        return f'<rect width="{w}" height="{h}" fill="{trim}"/><rect x="2" y="2" width="{w - 4}" height="{h - 4}" fill="none" stroke="#1b1d33" stroke-width=".3" opacity=".5"/>'
    return side, top


VAN_CSS = """
h1.pg { font:400 15pt/1 var(--disp); margin-bottom:1.5mm; } p.pg { font:400 9pt/1.4 var(--body); color:var(--soft); max-width:200mm; }
svg { position:absolute; left:0; top:0; width:297mm; height:210mm; }
.steps { position:absolute; right:10mm; bottom:12mm; width:92mm; font:400 8.6pt/1.45 var(--body); }
.steps b { font:400 9pt/1 var(--disp); display:block; margin-bottom:1.4mm; }
.steps ol { padding-left:4mm; }
"""


def paper_van():
    L, W, H = 78, 34, 36
    van = net(40, 30, L, W, H, van_side, van_top, bottom=True, fill="#f7d117")
    people = ""
    for i, col in enumerate(["#e0489b", "#1aa7d8", "#2f9e5b", "#e07b1a", "#7b5bd6", "#c8372d"]):
        x = 24 + i * 22
        shape = f'<circle cx="8" cy="9" r="5" fill="{col}"/>' if i % 2 == 0 else f'<rect x="2" y="6" width="12" height="6" rx="2" fill="{col}"/>'
        people += (f'<g transform="translate({x},160)"><rect width="16" height="18" fill="#fff" stroke="#222" stroke-width=".3"/>{shape}'
                   f'<rect y="18" width="16" height="8" fill="#e9e9ef" stroke="#222" stroke-width=".3" stroke-dasharray="1.4 1.2"/></g>')
    p1 = f"""<div class="page"><h1 class="pg">The firm's van, to cut and fold</h1>
<p class="pg">78 mm long. Print on card if you have it, or on paper and glue it to a cereal box before cutting.</p>
<svg viewBox="0 0 297 210" xmlns="http://www.w3.org/2000/svg">{van}{people}
<text x="24" y="156" font-family="Nunito, sans-serif" font-weight="800" font-size="3" fill="#5d6080">THE TOWNSPEOPLE: DOTS AND DASHES. FOLD THE GREY FOOT BACK SO THEY STAND.</text></svg>
<div class="steps"><b>How to make it</b><ol><li>Cut round the outside, along the solid lines. Keep the grey tabs on.</li>
<li>Fold every dashed line away from you, and fold each tab the same way.</li>
<li>Glue the end tab to close the four sides into a ring.</li>
<li>Fold the roof down and glue its three tabs inside. Do the same with the floor.</li></ol></div>
{foot('Dot &amp; Dash: the paper van, sheet 1 of 2')}</div>"""
    b = []
    s, t = building("#f0b0d6", "#e0489b", "BAKERY", 2)
    b.append(net(16, 22, 36, 28, 40, s, t))
    s, t = building("#b0c2f4", "#4d6fd8", "CUSTOMS", 3)
    b.append(net(156, 22, 34, 26, 52, s, t))
    s, t = building("#f5d096", "#e07b1a", "FORGE", 1)
    b.append(net(16, 112, 44, 30, 28, s, t))
    s, t = building("#d4b8f0", "#7b5bd6", "CINEMA", 2)
    b.append(net(176, 118, 30, 24, 44, s, t))
    p2 = f"""<div class="page"><h1 class="pg">Four buildings for the van to drive past</h1>
<p class="pg">One from each district. They have no floor: fold, glue the end tab and the roof, and stand them in a row with a road between.</p>
<svg viewBox="0 0 297 210" xmlns="http://www.w3.org/2000/svg">{''.join(b)}</svg>
{foot('Dot &amp; Dash: the paper van, sheet 2 of 2')}</div>"""
    write("paper-van", "Dot & Dash: a paper van", 297, 210, VAN_CSS, p1 + p2, pad=10)


# -------------------------------------------------------------- the logbook

LOG_CSS = """
.hd { display:flex; justify-content:space-between; align-items:flex-end; border-bottom:.6mm solid var(--ink); padding-bottom:2mm; margin-bottom:5mm; }
.hd .firm { font-size:24pt; } .hd small { font:800 8pt/1.4 var(--body); letter-spacing:.16em; text-transform:uppercase; color:var(--soft); text-align:right; }
h2 { font:400 11pt/1 var(--disp); margin:6mm 0 2.4mm; }
p { font:400 9pt/1.45 var(--body); color:var(--soft); }
.f { display:flex; align-items:flex-end; gap:2mm; font:800 7.8pt/1 var(--body); letter-spacing:.12em; text-transform:uppercase; color:var(--soft); margin-top:6mm; }
.f u { flex:1; border-bottom:.25mm solid var(--ink); height:1mm; }
.cols { display:grid; grid-template-columns:1fr 1fr; gap:0 9mm; }
.tick { display:grid; grid-template-columns:repeat(4,1fr); gap:2mm; margin-top:1mm; font:700 9pt/1.3 var(--body); }
.tick span::before { content:""; display:inline-block; width:3.4mm; height:3.4mm; border:.3mm solid var(--ink); margin-right:2mm; vertical-align:-.6mm; }
.lines div { border-bottom:.25mm solid var(--line); height:8.4mm; display:flex; align-items:flex-end; font:800 7.6pt/1.6 var(--body); color:var(--soft); }
table { border-collapse:collapse; width:100%; margin-top:2mm; }
th { font:800 6.8pt/1.2 var(--body); letter-spacing:.08em; text-transform:uppercase; color:var(--soft); padding:1.4mm 1mm; border-bottom:.5mm solid var(--ink); text-align:left; vertical-align:bottom; }
td { border-bottom:.25mm solid var(--line); border-right:.2mm solid var(--line); height:10.6mm; }
td:last-child { border-right:0; }
"""


def logbook():
    ticks = lambda names: '<div class="tick">' + "".join(f"<span>{n}</span>" for n in names) + "</div>"
    lines = lambda n, lab="": '<div class="lines">' + "".join(f"<div>{lab and lab + ' ' + str(i + 1)}</div>" for i in range(n)) + "</div>"
    p1 = f"""<div class="page">
<div class="hd"><span class="firm">Dot <i>&amp;</i> Dash</span><small>Driver's logbook<br>The firm's record</small></div>
<p>For drivers without a SaveKey, and for anyone who likes it on paper. The game's own notebook is behind the map: press the button, then push the stick right.</p>
<div class="cols"><div class="f">Driver <u></u></div><div class="f">Started <u></u></div>
<div class="f">Rank <u></u></div><div class="f">In the bank <u></u></div></div>
<h2>The firm owns</h2>{ticks(['The van', 'A scooter', 'A lorry'])}
<h2>Permits held</h2>{ticks(['Old Town', 'The Docks', 'The Works', 'The Heights'])}
<h2>The town</h2>
<div class="cols"><div class="f">Sergeant Hale, when last seen <u></u></div><div class="f">Shifts that beat Pronto <u></u></div></div>
<h2>Things the customers have said</h2>
<p>Some customers say more than "paid". Write it down as you hear it, and where.</p>
{lines(9)}
<h2>Notes</h2>{lines(4)}
{foot('Dot &amp; Dash: the driver&rsquo;s logbook, page 1')}</div>"""
    head = "".join(f"<th>{h}</th>" for h in ["Shift", "Level", "Vehicle", "Delivered", "Lost", "Pay", "Bumps", "Fines", "Beat Pronto?", "What happened"])
    widths = [8, 9, 11, 9, 7, 9, 8, 7, 10, 22]
    colg = "".join(f'<col style="width:{w}%">' for w in widths)
    rows = ("<tr>" + "<td></td>" * 10 + "</tr>") * 20
    p2 = f"""<div class="page">
<div class="hd"><span class="firm">Dot <i>&amp;</i> Dash</span><small>Driver's logbook<br>The shifts</small></div>
<p>One line a shift, copied from the card at the end of it. Print this page again when it is full.</p>
<table><colgroup>{colg}</colgroup><tr>{head}</tr>{rows}</table>
{foot('Dot &amp; Dash: the driver&rsquo;s logbook, page 2')}</div>"""
    write("drivers-logbook", "Dot & Dash: the driver's logbook", 210, 297, LOG_CSS, p1 + p2, pad=14)


if __name__ == "__main__":
    town_map()
    paperwork()
    paper_van()
    logbook()
