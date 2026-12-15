// PnP-200: printed mount for the 24 V supply on the 20-series frame
//
// Supply: RS PRO 262-9111, 24 V 6.5 A 156 W enclosed, 159 x 97 x 30 mm
// (RS lists it as LRS-150-24; same case size as the Mean Well LRS-150-24).
// The clips grip the case, so they do not depend on the supply's M3 hole pattern.
//
// Two clips bolt to one slot of a 20-series extrusion (M5 screw + drop-in or hammer T-nut each).
// A key on the back sits in the slot and keeps the clip square to the extrusion.
// The supply snaps in from the front: the side walls flex and the lips catch the front edges.
// The "stop" clip goes at the lower end and carries the weight on two corner tabs that
// touch only the base edge of the case, clear of the terminal block.
//
// Frame: X across the supply (97 mm), Y out from the extrusion face, Z along the extrusion.
// Print each clip standing on an end face (part = "clip" or "clip_stop" as exported), no supports.
// PETG or ASA (not PLA: the case runs warm), 4 walls, 40 % infill.
//
// OpenSCAD 2021.01 or newer.

/* [Part] */
part = "assembly"; // [assembly, clip, clip_stop]

/* [Supply (check with calipers)] */
PSU_W = 97;           // width
PSU_H = 30;           // thickness, base to mesh
PSU_L = 159;          // length, terminal end to the far end
FIT = 0.3;            // clearance per side

/* [Clip] */
CLIP_L = 20;          // along the extrusion
WALL = 4;             // side walls; they flex to let the supply snap in
LIP = 2.0;            // how far each lip reaches over the front edge
LIP_T = 3;            // lip thickness
BACK_T = 10.5;        // back plate; the M5 head sits in a counterbore in it
STOP_H = 4;           // stop tabs reach this far up the end face from the base
STOP_W = 8;           // stop tab width at each corner
STOP_T = 3;           // stop tab thickness

/* [Extrusion and screw] */
KEY_W = 5.6;          // fits the 6 mm opening of 20-series slots (V-slot or B-type)
KEY_H = 1.5;
M5_D = 5.5;
HEAD_D = 10.2;        // M5 socket head 8.5 mm
HEAD_H = 5.4;         // M5 socket head 5 mm, sits 0.4 mm below the face
SCREW_L = 10;         // M5 x 10
CLIP_SPACING = 110;   // preview only: stop clip at the bottom end, second clip this far above it

/* [Hidden] */
$fn = 48;
E = 0.01;
IN = PSU_W/2 + FIT;                 // inner face of the side walls
OUT = IN + WALL;
Y_LIP = BACK_T + PSU_H + 2*FIT;     // underside of the lips
Y_TOP = Y_LIP + LIP_T;
UNDER_HEAD = BACK_T - HEAD_H;
PROTRUDE = SCREW_L - UNDER_HEAD;    // screw length past the clip's back face

assert(PROTRUDE >= 3.5 && PROTRUDE <= 6, str("M5 reaches ", PROTRUDE, " mm into the slot: aim for 3.5 to 6 mm"));
assert(STOP_W < 15, "stop tabs reach toward the terminals");

echo(str("Clip ", 2*OUT, " x ", Y_TOP, " x ", CLIP_L, " mm; supply front face ", BACK_T + PSU_H,
         " mm out from the extrusion; M5 x ", SCREW_L, " reaches ", PROTRUDE, " mm into the slot"));
echo(str("Each wall flexes ", LIP, " mm as the supply snaps in"));

module box(p0, p1) translate(p0) cube([p1[0]-p0[0], p1[1]-p0[1], p1[2]-p0[2]]);

// Hole along Y at x = 0, height z, from y0 to y1; teardrop point toward dir*Z
module tear_y(z, d, y0, y1, dir=1) translate([0, y1, z]) rotate([90, 0, 0]) linear_extrude(y1 - y0)
  hull() { circle(d=d); translate([0, dir*(d/2*sqrt(2) - 0.01)]) square(0.02, center=true); }

// Clip cross-section (XY): back plate, side walls, lips with a 45 degree lead-in
module profile() {
  translate([-OUT, 0]) square([2*OUT, BACK_T]);
  for (s=[-1,1]) mirror([s < 0 ? 1 : 0, 0])
    polygon([[IN, BACK_T - E], [OUT, BACK_T - E], [OUT, Y_TOP], [IN, Y_TOP],
             [IN - LIP, Y_TOP - LIP], [IN - LIP, Y_LIP], [IN, Y_LIP]]);
}

module clip(stop=false) {
  difference() {
    union() {
      linear_extrude(CLIP_L) profile();
      translate([-KEY_W/2, -KEY_H, 0]) cube([KEY_W, KEY_H + E, CLIP_L]);
      if (stop) for (s=[-1,1]) mirror([s < 0 ? 1 : 0, 0, 0])
        box([IN - STOP_W, 0, -STOP_T], [OUT, BACK_T + STOP_H, E]);   // corner tabs under the case
    }
    // M5 through the back plate and key, socket head counterbored from the front;
    // teardrops point up as printed (the stop clip prints upside down)
    tear_y(CLIP_L/2, M5_D, -KEY_H - 1, BACK_T + 1, stop ? -1 : 1);
    tear_y(CLIP_L/2, HEAD_D, BACK_T - HEAD_H, BACK_T + 1, stop ? -1 : 1);
  }
}

// ------------------------------------------------------------------ preview only
module ext2040(len) color([0.12, 0.12, 0.13]) difference() {
  translate([-10, -40, 0]) cube([20, 40, len]);
  for (y=[-10, -30]) translate([-11, y - 3, -1]) cube([2.5, 6, len + 2]);
  for (y=[-10, -30]) translate([8.5, y - 3, -1]) cube([2.5, 6, len + 2]);
  translate([-3, -1.8, -1]) cube([6, 2, len + 2]);
}
module psu() {
  color([0.75, 0.76, 0.78]) translate([-PSU_W/2, BACK_T, 0]) cube([PSU_W, PSU_H, PSU_L]);
  color([0.2, 0.2, 0.22]) translate([-PSU_W/2 + 8, BACK_T + PSU_H - 12, -0.5]) cube([PSU_W - 22, 12.6, 12]);   // terminals at the lower end
}
module assembly() {
  translate([0, 0, -30]) ext2040(PSU_L + 60);
  psu();
  color([0.93, 0.45, 0.12]) clip(stop=true);
  color([0.93, 0.45, 0.12]) translate([0, 0, CLIP_SPACING]) clip();
}

if (part == "clip") clip();
else if (part == "clip_stop") translate([0, 0, CLIP_L]) rotate([180, 0, 0]) clip(stop=true);   // tabs up for printing
else assembly();
