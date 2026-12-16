// PnP-200: case and side bracket for the Nextion NX4827P043-011C (4.3", capacitive)
//
// Display (Nextion datasheet): board 120 x 74 mm, 6.6 mm thick, visual area 105.5 x 67.2 mm,
// active area 95.04 x 53.86 mm. The case clamps the board by its edges and corners, so it
// does not depend on the mounting-hole positions.
//   - bezel: window over the visual area, holds the board's front
//   - back cover: four corner posts press the board forward (stick 1 mm foam pads on them),
//     26 mm beside the board's left edge for the 4-pin XH plug, space behind the board,
//     and a slot in the back that the plug fits through
//   - bracket: bolts to the outer face of the right post through a 2020 straight connector
//     (100 mm strip in the slot, 4 x M5 threaded holes at 10, 40, 60 and 90 mm);
//     a C-channel arm holds the case beside the post with the screen facing the front;
//     a matching slot in the arm lets the cable run inside the channel to the post
//
// Frame (machine directions): X to the right, Y toward the back, Z up.
// Bracket: X = 0 on the post's outer face, Y = 0 on the arm's front face, Z = 0 at its centre.
// Case: front face at Y = 0, X = 0 at its centre (seen from the front, +X is right).
// The cable side (extra space, back slot) is on the -X side, toward the post.
//
// Print without supports, PETG or PLA (no mains here):
//   bezel: front face on the bed; back: back face on the bed; bracket: arm's front face on the bed.
//
// Screws: 4 x M5 x 10 into the straight connector (post), 2 x M4 x 14 + nut (case to arm),
//         4 x M3 x 25 (back cover to bezel, from behind, into the printed bosses).
//
// OpenSCAD 2021.01 or newer.

/* [Part] */
part = "assembly"; // [assembly, open, bezel, back, bracket]

/* [Display (check with calipers)] */
PCB_L = 120;
PCB_W = 74;
STACK_T = 6.6;        // front of the glass to the back of the board
VIS_L = 105.5;        // window = visual area, centred on the board
VIS_W = 67.2;
FIT = 0.3;
FOAM = 1;             // foam pad thickness on the corner posts

/* [Case] */
WALL = 2.5;
FRONT_T = 2.5;
BACK_T = 3;
CONN_SPACE = 26;      // room beside the board's left edge for the 4-pin XH plug and its bend (-X side)
SIDE_SPACE = 6;       // other side
BACK_SPACE = 18;      // room behind the board
CABLE_SLOT = [9, 15]; // back slot, X x Z: an XH 4-pin plug (about 12.4 x 5.8 mm) passes through

/* [Bracket] */
DISP_X = 80;          // case centre, from the post's outer face (the case clears the post)
ARM_L = 108;
ARM_H = 50;
ARM_T = 5;
FOOT_D = 30;          // foot across the post face (fits a 20 or a 40 face)
CONN_LEN = 100;       // 2020 straight connector in the post's slot
CONN_HOLES = [-40, -10, 10, 40];   // its M5 holes at 10, 40, 60, 90 mm, from its centre
GUSSET = 25;          // webs from the arm to the foot's ends

/* [Hidden] */
$fn = 48;
E = 0.01;
IN_L = PCB_L + 2*FIT + CONN_SPACE + SIDE_SPACE;
IN_W = PCB_W + 2*FIT;
OUT_L = IN_L + 2*WALL;
OUT_W = IN_W + 2*WALL;
X_PCB = (CONN_SPACE - SIDE_SPACE)/2;          // board centre in the case
PCB_X0 = X_PCB - PCB_L/2 - FIT;               // board edges with clearance
PCB_X1 = X_PCB + PCB_L/2 + FIT;
PCB_BACK = FRONT_T + STACK_T + 0.2;
SPLIT = PCB_BACK + FOAM;                      // bezel / back cover joint
DEPTH = SPLIT + BACK_SPACE + BACK_T - FOAM;
SCREWS = [for (sx=[-1,1], sz=[-1,1]) [sx*(IN_L/2 - 2.5), sz*(IN_W/2 - 2.5)]];
M3_LEN = 25;
M3_CB = 3.2;
ENGAGE = M3_LEN - (DEPTH - M3_CB - SPLIT);
ARM_HOLES = [-22, 22];                        // M4, along X in the case
X_CABLE = -IN_L/2 + CONN_SPACE/2;             // back slot, centre of the cable space

assert(PCB_X1 + 0.5 <= IN_L/2 - 2.5 - 3, "right bosses overlap the board");
assert(ENGAGE >= 6 && ENGAGE <= SPLIT - 1.5, str("M3 engages ", ENGAGE, " mm in the bezel"));
assert(DISP_X + ARM_HOLES[1] < ARM_L - 4 && DISP_X + ARM_HOLES[0] > ARM_T + 4, "M4 holes off the arm");
for (z=CONN_HOLES) assert(abs(z) + 4.25 < ARM_H/2 - ARM_T || abs(z) - 4.25 > ARM_H/2, "an M5 head lands on an arm flange");
assert(DISP_X + X_CABLE - CABLE_SLOT[0]/2 > ARM_T + 2, "cable slot runs into the bracket foot");
assert(DISP_X + X_CABLE + CABLE_SLOT[0]/2 < DISP_X + ARM_HOLES[0] - 8, "cable slot runs into an M4 boss");
assert(CABLE_SLOT[1]/2 < ARM_H/2 - ARM_T - 1, "cable slot runs into the arm flanges");

echo(str("Case ", OUT_L, " x ", OUT_W, " x ", DEPTH, " mm; window ", VIS_L, " x ", VIS_W,
         " mm; M3 x ", M3_LEN, " engages ", ENGAGE, " mm"));
echo(str("Screen spans ", DISP_X - OUT_L/2, " to ", DISP_X + OUT_L/2, " mm from the post's outer face, ",
         DEPTH + 0, " mm in front of the arm; cable slot at ", DISP_X + X_CABLE, " mm"));

module box(p0, p1) translate(p0) cube([p1[0]-p0[0], p1[1]-p0[1], p1[2]-p0[2]]);
module ycyl(x, z, d, y0, y1) translate([x, y1, z]) rotate([90, 0, 0]) cylinder(d=d, h=y1 - y0);
// Rounded slot through a plate along Y, long side vertical (Z)
module cable_slot(x, y0, y1) hull() for (sz=[-1,1]) ycyl(x, sz*(CABLE_SLOT[1] - CABLE_SLOT[0])/2, CABLE_SLOT[0], y0, y1);

// =================================================================== bezel
module bezel() {
  difference() {
    union() {
      difference() {
        box([-OUT_L/2, 0, -OUT_W/2], [OUT_L/2, SPLIT, OUT_W/2]);
        box([-IN_L/2, FRONT_T, -IN_W/2], [IN_L/2, SPLIT + 1, IN_W/2]);
      }
      for (s=SCREWS) ycyl(s[0], s[1], 6, FRONT_T - E, SPLIT);
      // stops at the board's cable-side edge, near the corners (the plug sits mid-edge)
      for (sz=[-1,1]) box([PCB_X0 - 2, FRONT_T - E, sz > 0 ? IN_W/2 - 8 : -IN_W/2],
                          [PCB_X0, PCB_BACK, sz > 0 ? IN_W/2 : -IN_W/2 + 8]);
    }
    box([X_PCB - VIS_L/2, -1, -VIS_W/2], [X_PCB + VIS_L/2, FRONT_T + 1, VIS_W/2]);   // window
    for (s=SCREWS) ycyl(s[0], s[1], 2.6, SPLIT - ENGAGE - 0.5, SPLIT + 1, $fn=16);
  }
}

// =================================================================== back cover
module back() {
  yb = DEPTH - BACK_T;                        // inner face of the back plate
  difference() {
    union() {
      difference() {
        box([-OUT_L/2, SPLIT, -OUT_W/2], [OUT_L/2, DEPTH, OUT_W/2]);
        box([-IN_L/2, SPLIT - 1, -IN_W/2], [IN_L/2, yb, IN_W/2]);
      }
      // corner posts: press the board forward through 1 mm foam pads
      for (x=[[PCB_X0, PCB_X0 + 5], [PCB_X1 - 5, PCB_X1]], sz=[-1,1])
        box([x[0], SPLIT, sz > 0 ? IN_W/2 - 5 : -IN_W/2], [x[1], yb + E, sz > 0 ? IN_W/2 + E : -IN_W/2 + 5]);
      for (s=SCREWS) ycyl(s[0], s[1], 8, SPLIT, yb + E);                       // screw tubes
      for (x=ARM_HOLES) ycyl(x, 0, 12, yb - 5, yb + E);                       // bosses for the arm screws
    }
    for (s=SCREWS) {
      ycyl(s[0], s[1], 3.4, SPLIT - 1, DEPTH + 1, $fn=16);
      ycyl(s[0], s[1], 6.2, DEPTH - M3_CB, DEPTH + 1);                       // head counterbore
    }
    for (x=ARM_HOLES) {
      ycyl(x, 0, 4.4, yb - 6, DEPTH + 1, $fn=20);
      translate([x, yb - 5 - 1, 0]) rotate([-90, 0, 0]) cylinder(d=7.4/cos(30), h=3.4 + 1, $fn=6);   // M4 nut pocket
    }
    cable_slot(X_CABLE, yb - 1, DEPTH + 1);   // the cable leaves through the back, into the arm
  }
}

// =================================================================== bracket
module bracket() {
  difference() {
    union() {
      box([0, 0, -ARM_H/2], [ARM_L, ARM_T, ARM_H/2]);                        // arm front plate
      for (sz=[-1,1]) box([0, 0, sz > 0 ? ARM_H/2 - ARM_T : -ARM_H/2], [ARM_L, FOOT_D, sz > 0 ? ARM_H/2 : -ARM_H/2 + ARM_T]);   // flanges
      box([0, 0, -CONN_LEN/2], [ARM_T, FOOT_D, CONN_LEN/2]);                  // foot on the post, as long as the connector
      // webs in the plane of the arm's front plate, tying the foot's ends to the arm
      for (sz=[-1,1]) mirror([0, 0, sz < 0 ? 1 : 0]) translate([0, ARM_T, 0]) rotate([90, 0, 0])
        linear_extrude(ARM_T) polygon([[0, ARM_H/2 - E], [0, CONN_LEN/2], [ARM_T, CONN_LEN/2], [GUSSET, ARM_H/2 - E]]);
    }
    // M5 into the straight connector; no key, as the connector's rib fills the slot opening
    for (z=CONN_HOLES) translate([-1, FOOT_D/2, z]) rotate([0, 90, 0])
      linear_extrude(ARM_T + 2) hull() { circle(d=5.5); translate([0, 2.75*sqrt(2) - 0.01]) square(0.02, center=true); }   // point up as printed
    for (x=ARM_HOLES) translate([DISP_X + x, -1, 0]) rotate([-90, 0, 0]) cylinder(d=4.4, h=ARM_T + 2, $fn=20);
    cable_slot(DISP_X + X_CABLE, -1, ARM_T + 1);   // lines up with the case's back slot
  }
}

// =================================================================== preview only
module display() {
  translate([X_PCB, 0, 0]) {
    color([0.80, 0.15, 0.12]) box([-PCB_L/2, PCB_BACK - 1.6, -PCB_W/2], [PCB_L/2, PCB_BACK, PCB_W/2]);
    color([0.08, 0.08, 0.10]) box([-PCB_L/2 + 3, FRONT_T + 0.01, -PCB_W/2 + 1.5], [PCB_L/2 - 3, PCB_BACK - 1.6, PCB_W/2 - 1.5]);
    color([0.15, 0.35, 0.55]) box([-95.04/2, FRONT_T - 0.05, -53.86/2], [95.04/2, FRONT_T + 0.1, 53.86/2]);
  }
}
module post2040(len) color([0.12, 0.12, 0.13]) translate([-20, FOOT_D/2 - 10, -len/2]) difference() {
  cube([20, 40, len]);
  for (y=[10, 30]) translate([17.8, y - 3, -1]) cube([3, 6, len + 2]);
}
// 2020 straight connector in the slot: 6 mm rib in the opening, 10 mm wide under the lips, 5 mm thick
module connector() color([0.06, 0.06, 0.07]) translate([0, FOOT_D/2, 0]) {
  box([-1.8 - 4, -5, -CONN_LEN/2], [-1.8, 5, CONN_LEN/2]);
  box([-1.8, -3, -CONN_LEN/2], [-0.8, 3, CONN_LEN/2]);
}
module case_at_arm(gap=0) translate([DISP_X, -DEPTH - gap, 0]) {
  color([0.20, 0.22, 0.25]) back();
  display();
  color([0.28, 0.30, 0.34]) translate([0, -gap, 0]) bezel();
}
module assembly(open=false) {
  post2040(160);
  connector();
  color([0.93, 0.45, 0.12]) bracket();
  case_at_arm(open ? 25 : 0);
}

if (part == "bezel") rotate([90, 0, 0]) bezel();
else if (part == "back") translate([0, 0, DEPTH]) rotate([-90, 0, 0]) back();
else if (part == "bracket") rotate([90, 0, 0]) bracket();
else if (part == "open") assembly(open=true);
else assembly();
