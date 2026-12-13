// Dot & Dash: the courier's van, to print in 3D.
// Shaped to print flat on its underside without supports. Not yet printed.
// Sizes are millimetres. Change `scale_to` for a bigger or smaller van.
scale_to = 1;        // 1 = 80 mm long
L = 80; W = 36; H = 34;      // body length, width, height
CAB = 24;                    // length of the cab at the front (x = 0 is the back)
CLEAR = 4;                   // floor above the table
WR = 8; WT = 7;              // wheel radius and thickness
CUT = 0.8;                   // depth of the lettering and window lines
$fn = 48;

module body() {
  hull() {                                   // the box behind the cab
    translate([2, 0, CLEAR]) cube([L - CAB - 2, W, H - 2]);
    translate([0, 2, CLEAR]) cube([L - CAB, W - 4, H]);
  }
  hull() {                                   // the cab, with a sloped screen
    translate([L - CAB, 0, CLEAR]) cube([CAB - 3, W, 16]);
    translate([L - CAB, 2, CLEAR]) cube([CAB, W - 4, 14]);
    translate([L - CAB, 2, CLEAR + H - 5]) cube([CAB - 12, W - 4, 3]);
  }
}

module wheel(x) {
  for (y = [-1, W - WT + 1])
    translate([x, y, WR]) rotate([-90, 0, 0]) cylinder(r = WR, h = WT);
}

module side_text(flip) {
  // the firm's name on the box, cut into each side
  y = flip ? W - CUT : CUT;
  translate([(L - CAB) / 2 + 1, y, CLEAR + H * 0.58])
    rotate([90, 0, flip ? 180 : 0])
      linear_extrude(CUT + 1)
        text("DOT & DASH", size = 4.4, font = "Arial Black:style=Regular",
             halign = "center", valign = "center");
  // a dot and a dash under the name
  translate([(L - CAB) / 2 + 10, y, CLEAR + H * 0.30])
    rotate([90, 0, flip ? 180 : 0])
      linear_extrude(CUT + 1) {
        translate([-8, 0]) circle(r = 2.2);
        translate([-3, -2.2]) square([13, 4.4]);
      }
}

module windows() {
  for (y = [-1, W - CUT])                    // side windows of the cab
    translate([L - CAB + 3, y, CLEAR + 17]) cube([10, CUT + 1, 9]);
  translate([L - 2.4, 5, CLEAR + 17.5])      // the screen, cut into the slope
    rotate([0, -32, 0]) translate([-CUT, 0, 0]) cube([CUT + 4, W - 10, 12]);
  translate([-1, 6, CLEAR + 6])              // back doors: an outline and a split
    difference() {
      cube([CUT + 1, W - 12, H - 12]);
      translate([-1, 1, 1]) cube([CUT + 3, W - 14, H - 14]);
    }
  translate([-1, W / 2 - 0.5, CLEAR + 6]) cube([CUT + 1, 1, H - 12]);
}

module parcel() {                            // a parcel on the roof, tied with string
  translate([14, W / 2 - 8, CLEAR + H - 0.01]) {
    cube([20, 16, 9]);
    translate([9, -0.6, 0]) cube([2, 17.2, 9.6]);
    translate([-0.6, 7, 0]) cube([21.2, 2, 9.6]);
  }
}

scale(scale_to) {
  difference() {
    body();
    side_text(false); side_text(true);
    windows();
  }
  hull() {                                   // the underside, sloped so it prints without supports
    translate([CLEAR, CLEAR, 0]) cube([L - 2 * CLEAR - 3, W - 2 * CLEAR, 0.1]);
    translate([1, 1, CLEAR]) cube([L - 5, W - 2, 0.1]);
  }
  wheel(16); wheel(L - 17);
  parcel();
}
