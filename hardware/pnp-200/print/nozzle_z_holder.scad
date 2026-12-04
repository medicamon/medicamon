// PnP-200: printed holder for the nozzle head on the Z stage
//
// Holds the OUKEDA OK28ZK34-084B-HM5 hollow-shaft NEMA 11 (nozzle down, hose fitting up)
// on the carriage of the mini NEMA 11 linear stage used as the nozzle Z axis.
// The stage's drawing gives a 30 x 32 mm slide table with 4 x M3, and the photo gives
// a 20 x 20 mm hole pattern; check both with calipers before printing (part = "fit_test").
//
// Frame: origin at the centre of the carriage's top face.
//   X across the carriage, Y out of the carriage face, Z along the travel
//   (+Z toward the stage motor, which goes at the top).
//
// Print: part = "holder", shelf flat on the bed, no supports.
//   PETG or ASA, 0.2 mm layers, 4 walls, 5 top and bottom layers, 40 % infill.
//
// Assembly:
//   1. Bolt the holder to the carriage: 4 x M3 x 6 socket head (heads sit in the counterbores).
//   2. Set the motor on the shelf, boss in the round hole, then fix it from below:
//      4 x M2.5 x 6 into the motor's front face. Turn the motor in 90 degree steps
//      so its wires leave on the open side (+Y) or toward a free side.
//
// OpenSCAD 2021.01 or newer.

/* [Part] */
part = "assembly"; // [holder, fit_test, assembly]

/* [Stage carriage (check with calipers)] */
CAR_W = 30;           // slide table across the travel (seller drawing)
CAR_L = 32;           // slide table along the travel (seller drawing)
CAR_HOLE_DX = 20;     // M3 holes across, centre to centre (photo: 19.8)
CAR_HOLE_DZ = 20;     // M3 holes along the travel (photo: 20.4)
CAR_SCREW_L = 6;      // M3 screw length; it reaches CAR_SCREW_L - (PLATE_T - CB_DEPTH) into the carriage

/* [Nozzle motor (check with calipers)] */
MOT_SIZE = 28.2;      // body width, NEMA 11 = 28 mm, plus 0.2 mm
MOT_LEN = 34;         // body length without the front boss
MOT_HOLE = 23;        // front-face screw holes, centre to centre (NEMA 11: 23 mm, M2.5)
MOT_PILOT = 22;       // front boss diameter (NEMA 11: 22 mm)
MOT_SCREW_L = 6;      // M2.5 screw length; it reaches MOT_SCREW_L - SHELF_T into the motor

/* [Printer fit] */
HOLE_GROW = 0.3;      // added to hole diameters; printed holes come out small

/* [Hidden] */
$fn = 64;
E = 0.01;

PLATE_T = 6;                              // back plate on the carriage
STAGE_MOTOR_PROUD = 6;                    // stage motor top above the carriage face (drawing: 34 - 28)
CB_D = 6.5;                               // counterbore for an M3 socket head (5.5 mm head)
CB_DEPTH = 3.2;                           // head is 3.0 mm tall
M3_D = 3.2 + HOLE_GROW;
M25_D = 2.6 + HOLE_GROW;
PILOT_D = MOT_PILOT + 0.3 + HOLE_GROW;
SHELF_T = 4;
GUSSET_T = 4;
SIDE_GAP = 0.5;                           // motor body to gusset
MOT_GAP = 2;                              // motor body to plate; also clears the stage motor, 6 mm proud of the carriage
RELIEF = 1;                               // back face stands off the stage outside the carriage

MOT_Y = PLATE_T + MOT_GAP + MOT_SIZE/2;   // nozzle axis, 22.1 mm out from the carriage face
SHELF_TOP = -(CAR_HOLE_DZ/2 + CB_D/2 + 0.6);   // motor front face, just below the lower counterbores
SHELF_BOT = SHELF_TOP - SHELF_T;
SHELF_FRONT = MOT_Y + MOT_SIZE/2 + 1;
PLATE_TOP = CAR_L/2;                      // flush with the carriage end
HALF_W = MOT_SIZE/2 + SIDE_GAP + GUSSET_T;

// Nozzle stack below the motor face (README, "C-axis motor and nozzle"): boss 1.6 mm, then 37 mm to the tip
BOSS_H = 1.6;
TIP_Z = SHELF_TOP - BOSS_H - 37;

assert(CAR_SCREW_L - (PLATE_T - CB_DEPTH) >= 2.5, "M3 screw too short for the carriage thread");
assert(MOT_SCREW_L - SHELF_T >= 1.5 && MOT_SCREW_L - SHELF_T <= 2.5, "M2.5 screw would bottom out or barely engage: NEMA 11 holes are about 2.5 mm deep");
assert(CAR_HOLE_DX/2 + CB_D/2 < MOT_SIZE/2 + SIDE_GAP, "counterbores run into the gussets");
assert(MOT_HOLE*sqrt(2)/2 - 2.3 > PILOT_D/2, "motor screw heads overlap the pilot hole");
assert(MOT_Y - MOT_SIZE/2 >= STAGE_MOTOR_PROUD + 1.5, "nozzle motor would rub the stage motor at the top of travel");

echo(str("Nozzle axis ", MOT_Y, " mm out from the carriage face; motor face ", SHELF_TOP,
         " mm and nozzle tip about ", TIP_Z, " mm from the carriage centre (", -CAR_L/2 - TIP_Z, " mm below its lower edge)"));
echo(str("Holder ", 2*HALF_W, " x ", SHELF_FRONT, " x ", PLATE_TOP - SHELF_BOT, " mm (X x Y x Z)"));
echo(str("M3 thread in the carriage ", CAR_SCREW_L - (PLATE_T - CB_DEPTH), " mm; M2.5 thread in the motor ", MOT_SCREW_L - SHELF_T, " mm"));

module box(p0, p1) translate(p0) cube([p1[0]-p0[0], p1[1]-p0[1], p1[2]-p0[2]]);

// Hole along Y from y0 to y1, teardrop point up (+Z) so it prints without support
module tear_y(x, z, d, y0, y1) translate([x, y1, z]) rotate([90, 0, 0]) linear_extrude(y1 - y0)
  hull() { circle(d=d); translate([0, d/2*sqrt(2) - 0.01]) square(0.02, center=true); }

module holder() {
  difference() {
    union() {
      box([-HALF_W, 0, SHELF_BOT], [HALF_W, PLATE_T, PLATE_TOP]);                 // back plate
      box([-HALF_W, PLATE_T - E, SHELF_BOT], [HALF_W, SHELF_FRONT, SHELF_TOP]);   // shelf
      for (s=[-1,1]) translate([s*(HALF_W - GUSSET_T/2), 0, 0]) rotate([90, 0, 90])   // gussets
        linear_extrude(GUSSET_T, center=true)
          polygon([[PLATE_T - E, SHELF_TOP - E], [SHELF_FRONT, SHELF_TOP - E],
                   [SHELF_FRONT, SHELF_TOP + 4], [PLATE_T - E, PLATE_TOP - 1]]);
    }
    // carriage screws: clearance holes and counterbores from the front
    for (sx=[-1,1], sz=[-1,1]) {
      tear_y(sx*CAR_HOLE_DX/2, sz*CAR_HOLE_DZ/2, M3_D, -1, PLATE_T + 1);
      tear_y(sx*CAR_HOLE_DX/2, sz*CAR_HOLE_DZ/2, CB_D + HOLE_GROW, PLATE_T - CB_DEPTH, PLATE_T + MOT_GAP + 1);
    }
    // motor: pilot hole with a small chamfer against elephant foot, and 4 screw holes
    translate([0, MOT_Y, SHELF_BOT - 1]) cylinder(d=PILOT_D, h=SHELF_T + 2);
    translate([0, MOT_Y, SHELF_BOT - E]) cylinder(d1=PILOT_D + 1.2, d2=PILOT_D, h=0.6);
    for (sx=[-1,1], sy=[-1,1]) translate([sx*MOT_HOLE/2, MOT_Y + sy*MOT_HOLE/2, SHELF_BOT - 1]) {
      cylinder(d=M25_D, h=SHELF_T + 2, $fn=24);
      cylinder(d1=M25_D + 1.2, d2=M25_D, h=1.6, $fn=24);
    }
    // back relief: only the carriage footprint touches the stage
    for (s=[-1,1]) box([s > 0 ? CAR_W/2 - 0.5 : -HALF_W - 1, -1, SHELF_BOT - 1],
                       [s > 0 ? HALF_W + 1 : -CAR_W/2 + 0.5, RELIEF, PLATE_TOP + 1]);
    rotate([90, 0, 90]) linear_extrude(2*HALF_W + 2, center=true)   // below the carriage, 45 degree step
      polygon([[-1, SHELF_BOT - 1], [RELIEF, SHELF_BOT - 1], [RELIEF, -CAR_L/2 - RELIEF], [0, -CAR_L/2], [-1, -CAR_L/2]]);
  }
}

// Flat 2 mm plates: check the carriage pattern and the motor face before printing the holder
module fit_test() {
  difference() {
    translate([-(CAR_W/2), -(CAR_L/2), 0]) cube([CAR_W, CAR_L, 2]);
    for (sx=[-1,1], sz=[-1,1]) translate([sx*CAR_HOLE_DX/2, sz*CAR_HOLE_DZ/2, -1]) cylinder(d=M3_D, h=4, $fn=24);
    translate([0, 0, 1.4]) linear_extrude(1) polygon([[-3, 4], [3, 4], [0, 10]]);   // arrow toward the stage motor
  }
  translate([CAR_W/2 + 4 + MOT_SIZE/2, 0, 0]) difference() {
    translate([-MOT_SIZE/2, -MOT_SIZE/2, 0]) cube([MOT_SIZE, MOT_SIZE, 2]);
    translate([0, 0, -1]) cylinder(d=PILOT_D, h=4);
    for (sx=[-1,1], sy=[-1,1]) translate([sx*MOT_HOLE/2, sy*MOT_HOLE/2, -1]) cylinder(d=M25_D, h=4, $fn=24);
  }
}

// ------------------------------------------------------------------ preview only
C_STAGE = [0.13, 0.13, 0.14]; C_PRINT = [0.93, 0.45, 0.12]; C_STEEL = [0.78, 0.79, 0.80];
C_BRASS = [0.80, 0.63, 0.30]; C_JUKI = [0.15, 0.55, 0.32]; C_WHITE = [0.94, 0.94, 0.92]; C_BLUE = [0.20, 0.45, 0.85];

// Stage from the seller drawing: 30 mm wide, 28 mm tall, total length = stroke + 75 (100 mm stroke here).
// Carriage shown 20 mm above its lowest position.
module stage() {
  zb = -CAR_L/2 - 20;                 // inner face of the bearing end plate
  zt = CAR_L/2 + 80;                  // inner face of the motor end plate
  color(C_STAGE) {
    box([-CAR_W/2, -28, zb - 5], [CAR_W/2, -20, zt + 5]);                 // base
    for (s=[-1,1]) box([s*CAR_W/2 - (s > 0 ? 3 : 0), -28, zb], [s*CAR_W/2 + (s < 0 ? 3 : 0), -3, zt]);   // walls
    box([-CAR_W/2, -28, zb - 5], [CAR_W/2, 0, zb]);                          // bearing end plate
    box([-CAR_W/2, -28, zt], [CAR_W/2, 0, zt + 5]);                          // motor end plate
    box([-CAR_W/2, -14, -CAR_L/2], [CAR_W/2, 0, CAR_L/2]);                   // carriage
    translate([0, -14, zt + 5]) box([-14, -14, 0], [14, 20, 30]);            // NEMA 11 on the stage
  }
  color(C_STEEL) translate([0, -14, zb]) cylinder(d=6, h=zt - zb, $fn=24);  // T6 screw
  color(C_STEEL) for (sx=[-1,1], sz=[-1,1]) translate([sx*CAR_HOLE_DX/2, PLATE_T - CB_DEPTH, sz*CAR_HOLE_DZ/2])
    rotate([-90, 0, 0]) cylinder(d=5.5, h=3, $fn=24);                        // M3 heads
}

// Nozzle head, sizes from the README (scaled from the photos, +/- 2 mm)
module nozzle_head() translate([0, MOT_Y, SHELF_TOP]) {
  color(C_STAGE) translate([-14, -14, 0]) cube([28, 28, MOT_LEN]);
  color(C_STEEL) translate([0, 0, -BOSS_H]) cylinder(d=MOT_PILOT, h=BOSS_H);
  zt = MOT_LEN;                       // rear stack
  color(C_STEEL) { translate([0, 0, zt]) cylinder(d=6, h=2); translate([0, 0, zt + 2]) cylinder(d=9.2, h=5.7, $fn=6); translate([0, 0, zt + 7.7]) cylinder(d=11, h=4); }
  color(C_WHITE) { translate([0, 0, zt + 11.7]) cylinder(d=11, h=13.8); translate([0, 0, zt + 25.5]) cylinder(d=9.8, h=9.8); }
  color(C_BLUE) translate([0, 0, zt + 35.3]) cylinder(d=10.3, h=4.6);
  z0 = -BOSS_H;                       // front stack, down to the tip
  color(C_BRASS) translate([0, 0, z0 - 9.5]) cylinder(d=9, h=9.5);
  color(C_JUKI) translate([0, 0, z0 - 11.5]) cylinder(d=12, h=2);
  color(C_BRASS) translate([0, 0, z0 - 18.5]) cylinder(d=8, h=7);
  color(C_JUKI) translate([0, 0, z0 - 25]) cylinder(d=15, h=6.5);
  color(C_STEEL) translate([0, 0, z0 - 30.5]) cylinder(d=4.5, h=5.5);
  color(C_STAGE) translate([0, 0, z0 - 37]) cylinder(d1=0.7, d2=3.5, h=6.5, $fn=16);
}

if (part == "holder") holder();
else if (part == "fit_test") fit_test();
else { stage(); color(C_PRINT) holder(); nozzle_head(); }
