// PnP-200: printed holders for both tool heads, each on its own mini Z stage
//
// Nozzle head: OUKEDA OK28ZK34-084B-HM5 hollow-shaft NEMA 11, nozzle down, hose fitting up.
// Paste head:  NEMA 17 non-captive linear stepper (Tr8x2 lead screw through the motor,
//              34 mm body, 31 mm M3 pattern, 22 mm boss) pushing the plunger of a 10 cc barrel.
// Z stages:    mini NEMA 11 linear stages, 30 x 32 mm slide table with 4 x M3 on 20 x 20 mm.
//
// The two stages mount side by side and level: same height, carriage faces in one plane.
// Both tool axes sit TOOL_Y out from the carriage face, so the tips lie on one line along X,
// and the paste head sits high enough on its column that the needle tip is level with the
// nozzle tip whenever both stages are at the same position.
//
// Frame for every part: origin at the centre of that head's carriage face.
//   X across the carriage, Y out of the carriage face, Z along the travel (+Z toward the stage motor).
//
// Parts, each printed without supports:
//   nozzle_holder        shelf flat on the bed
//   paste_column         on its back: the face that meets the carriage on the bed (about 220 mm long)
//   paste_barrel_holder  upside down: the face that meets the shelf on the bed
//   paste_key            flat; clamps the top of the lead screw and stops it turning
//   paste_pusher         closed end on the bed; twists onto the bottom of the lead screw
//   fit_test             2 mm plates: carriage pattern and nozzle-motor face
// PETG or ASA, 0.2 mm layers, 4 walls, 5 top and bottom layers, 40 % infill.
//
// OpenSCAD 2021.01 or newer.

/* [Part] */
part = "assembly"; // [assembly, nozzle_holder, paste_column, paste_barrel_holder, paste_key, paste_pusher, fit_test]

/* [Shared] */
TOOL_Y = 30;          // tool axes out from the carriage face (paste motor needs >= 29.2)
X_SEP = 60;           // preview only: distance between the two stages

/* [Stage carriage (check with calipers)] */
CAR_W = 30;           // slide table across the travel (seller drawing)
CAR_L = 32;           // slide table along the travel (seller drawing)
CAR_HOLE_DX = 20;     // M3 holes across, centre to centre (photo: 19.8)
CAR_HOLE_DZ = 20;     // M3 holes along the travel (photo: 20.4)
CAR_SCREW_L = 6;      // M3 into the carriage
STAGE_W = 30;         // stage body and end plates
STAGE_MOTOR_PROUD = 6;   // stage motor top above the carriage face (drawing: 34 - 28)

/* [Nozzle motor (check with calipers)] */
N_SIZE = 28.2;        // NEMA 11 body + 0.2
N_LEN = 34;
N_HOLE = 23;          // M2.5
N_PILOT = 22;
N_SCREW_L = 6;        // M2.5 x 6 from below

/* [Paste motor (seller drawing)] */
P_SIZE = 42.3;        // 42.3 max
P_LEN = 34;           // 34 max
P_HOLE = 31;          // 4 x M3, 4.5 mm deep min
P_PILOT = 22;
P_PILOT_H = 2;
P_THREAD_DEPTH = 4.5;
SCREW_LEN = 135;      // lead screw length after cutting; the column grows with it

/* [Syringe (check with calipers)] */
BAR_OD = 19.1;        // 10 cc barrel outside diameter (Nordson EFD: 19.1)
BAR_L = 88.9;         // flange top to the end of the luer outlet (Nordson EFD 10 cc: 88.9)
FL_T = 2.0;           // finger flange thickness
FL_W = 32;            // flange, long way (front to back in the slot)
FL_D = 22;            // flange, short way
BAR_FLOOR = 8;        // luer end to the inside floor of the barrel
PISTON_H = 12;        // wiper piston height
TIP_L = 20;           // needle tip below the luer outlet end

/* [Printer fit] */
HOLE_GROW = 0.3;      // added to hole diameters; printed holes come out small

/* [Hidden] */
$fn = 64;
E = 0.01;

// ---------------------------------------------------------------- shared plate on the carriage
PLATE_T = 6;
CB_D = 6.5;                               // M3 socket head counterbore (head 5.5 x 3)
CB_DEPTH = 3.2;
M3_D = 3.2 + HOLE_GROW;
RELIEF = 1;                               // nozzle holder: back stands off the stage below the carriage
PLATE_TOP = CAR_L/2;
SHELF_TOP = -(CAR_HOLE_DZ/2 + CB_D/2 + 0.6);   // nozzle motor face, just below the lower counterbores
PASS_Y = STAGE_MOTOR_PROUD + 1.5;         // anything that passes over the stage ends must sit this far out

// ---------------------------------------------------------------- nozzle holder
N_SHELF_T = 4;
N_GUSSET_T = 4;
N_HALF = N_SIZE/2 + 0.5 + N_GUSSET_T;
N_SHELF_BOT = SHELF_TOP - N_SHELF_T;
N_FRONT = TOOL_Y + N_SIZE/2 + 1;
N_TIP = SHELF_TOP - 1.6 - 37;             // README: boss 1.6 mm, then 37 mm to the nozzle tip

// ---------------------------------------------------------------- paste head
P_SHELF_T = 5;
WALL_T = 5;
CAP_T = 4;
P_IN = P_SIZE/2 + 0.5;                    // inner face of the side walls
P_HALF = P_IN + WALL_T;
P_FRONT = TOOL_Y + P_SIZE/2 + 1;
FIN_K = STAGE_W/2 + PASS_Y;               // 45 degree back edge of the shelf and cap: prints on its back,
                                          // and stays PASS_Y clear of the stage over its width
// barrel holder under the shelf
BH_HALF = P_HOLE/2 + 5.5;
BH_BLOCK_T = 12;                          // lets the pusher lift clear of the barrel
SLOT_H = FL_T + 0.4;
LIP_T = 5;
BH_SCREW_L = 25;                          // 4 x M3 x 25 from below, through holder and shelf into the motor
BORE_D = 17;
// paste motor face, set so the needle tip is level with the nozzle tip
P_SHELF_TOP = N_TIP + TIP_L + BAR_L - FL_T + SLOT_H + BH_BLOCK_T + P_SHELF_T;
P_SHELF_BOT = P_SHELF_TOP - P_SHELF_T;
P_TOP = P_SHELF_TOP + P_LEN;              // motor rear face
BH_Z1 = P_SHELF_BOT - BH_BLOCK_T;         // slot top
BH_Z2 = BH_Z1 - SLOT_H;                   // lip top, flange rests here
BH_Z3 = BH_Z2 - LIP_T;                    // lip bottom
BH_CB = LIP_T + SLOT_H + BH_BLOCK_T + P_SHELF_T + 4 - BH_SCREW_L;   // counterbore depth for 4 mm of thread
FL_TOP = BH_Z2 + FL_T;                    // barrel top
CLIP_H = 8; CLIP_T = 3; CLIP_OPEN = 0.82*BAR_OD;
CLIP_Z = FL_TOP - BAR_L + 25;             // above the barrel's tapered end
P_TIP = FL_TOP - BAR_L - TIP_L;
// lead screw, pusher and key
PUSH_D = 14; PUSH_L = 10; PUSH_END = 2;
KEY_H = 10; KEY_Y = 10; KEY_X = 2*P_IN - 0.6;
PUSH_LOW = FL_TOP - BAR_L + BAR_FLOOR + PISTON_H;   // pusher bottom with the barrel empty
PUSH_HIGH = FL_TOP + 3;                              // pusher bottom lifted clear of the barrel
KEY_LOW = PUSH_LOW + PUSH_END + SCREW_LEN - KEY_H;   // key bottom at its lowest
KEY_HIGH = PUSH_HIGH + PUSH_END + SCREW_LEN;         // key top at its highest
WALL_TOP = KEY_HIGH + 1 + CAP_T;
COL_BOT = -CAR_L/2;
SCREW_MIN = P_TOP + 5 - (PUSH_LOW + PUSH_END) + KEY_H;

// ---------------------------------------------------------------- checks
assert(TOOL_Y - P_SIZE/2 >= PLATE_T + 2, "paste motor too close to the plate: raise TOOL_Y");
assert(TOOL_Y - P_SIZE/2 >= PASS_Y && TOOL_Y - N_SIZE/2 >= PASS_Y, "a motor would rub the stage motor at the top of travel");
assert(TOOL_Y - BH_HALF >= PASS_Y, "barrel holder would rub the stage motor at the top of travel");
assert(P_IN > STAGE_W/2 + 1, "column walls would hit the stage");
assert(CAR_SCREW_L - (PLATE_T - CB_DEPTH) >= 2.5, "M3 too short for the carriage thread");
assert(N_SCREW_L - N_SHELF_T >= 1.5 && N_SCREW_L - N_SHELF_T <= 2.5, "M2.5 would bottom out or barely engage");
assert(CAR_HOLE_DX/2 + CB_D/2 < N_SIZE/2 + 0.5, "counterbores run into the nozzle gussets");
assert(BH_CB >= 3.1 && BH_CB <= LIP_T - 1, "barrel-holder screw heads do not fit the lip");
assert(4 <= P_THREAD_DEPTH - 0.3, "paste motor screws would bottom out");
assert(FL_D/2 + 0.4 < P_HOLE/2 - 1.75 - 0.5, "flange slot runs into the motor screws");
assert(TOOL_Y - FL_W/2 - 1.5 > TOOL_Y - BH_HALF + 2, "flange too long for the barrel holder");
assert(PUSH_HIGH + PUSH_L <= P_SHELF_TOP - P_PILOT_H - 0.5, "pusher hits the motor when lifted clear of the barrel");
assert(KEY_LOW >= P_TOP + 5, str("lead screw too short: needs ", SCREW_MIN, " mm"));
assert(PUSH_D < BAR_OD - 3, "pusher too wide for the barrel bore");
assert(BH_Z3 > PLATE_TOP + 2, "barrel holder runs into the carriage plate: TIP_L or BAR_L too short for level tips");
assert(CLIP_Z > COL_BOT, "barrel clip below the column");
assert(abs(P_TIP - N_TIP) < 0.01, "tips not level");

echo(str("Both tool axes ", TOOL_Y, " mm out from the carriage face; both tips ", -N_TIP,
         " mm below the carriage centre. Mount the two stages level, carriage faces in one plane."));
echo(str("Paste motor face ", P_SHELF_TOP, " mm above the carriage centre; column ", COL_BOT, " to ", WALL_TOP,
         " mm (", WALL_TOP - COL_BOT, " mm long on the bed)"));
echo(str("Paste screw: ", SCREW_LEN, " mm (", SCREW_MIN, " mm minimum); pusher travel ", PUSH_HIGH - PUSH_LOW, " mm"));
echo(str("Screws: carriage 8 x M3 x ", CAR_SCREW_L, "; nozzle motor 4 x M2.5 x ", N_SCREW_L,
         "; paste motor 4 x M3 x ", BH_SCREW_L, "; key 1 x M3 x 10"));
echo(str("Stages at least ", P_HALF + N_HALF + 2, " mm apart centre to centre"));

// =================================================================== helpers
module box(p0, p1) translate(p0) cube([p1[0]-p0[0], p1[1]-p0[1], p1[2]-p0[2]]);

// Hole along Y from y0 to y1, teardrop point up (+Z)
module tear_y(x, z, d, y0, y1) translate([x, y1, z]) rotate([90, 0, 0]) linear_extrude(y1 - y0)
  hull() { circle(d=d); translate([0, d/2*sqrt(2) - 0.01]) square(0.02, center=true); }

// Hole along Z from z0 to z1, teardrop point toward +Y (up when the part prints on its back)
module tear_z(x, y, d, z0, z1) translate([x, y, z0]) linear_extrude(z1 - z0)
  hull() { circle(d=d); translate([0, d/2*sqrt(2) - 0.01]) square(0.02, center=true); }

// Vertical hole through a plate from z0, with a chamfer at the bottom against elephant foot
module v_hole(x, y, z0, d, h) translate([x, y, z0 - 1]) {
  cylinder(d=d, h=h + 2);
  translate([0, 0, 1 - E]) cylinder(d1=d + 1.2, d2=d, h=0.6);
}

// Carriage screws, counterbored from the front
module carriage_screws() for (sx=[-1,1], sz=[-1,1]) {
  tear_y(sx*CAR_HOLE_DX/2, sz*CAR_HOLE_DZ/2, M3_D, -1, PLATE_T + 1);
  tear_y(sx*CAR_HOLE_DX/2, sz*CAR_HOLE_DZ/2, CB_D + HOLE_GROW, PLATE_T - CB_DEPTH, PLATE_T + 3);
}

// =================================================================== nozzle holder
module nozzle_holder() {
  difference() {
    union() {
      box([-N_HALF, 0, N_SHELF_BOT], [N_HALF, PLATE_T, PLATE_TOP]);
      box([-N_HALF, PLATE_T - E, N_SHELF_BOT], [N_HALF, N_FRONT, SHELF_TOP]);
      for (s=[-1,1]) translate([s*(N_HALF - N_GUSSET_T/2), 0, 0]) rotate([90, 0, 90])
        linear_extrude(N_GUSSET_T, center=true)
          polygon([[PLATE_T - E, SHELF_TOP - E], [N_FRONT, SHELF_TOP - E],
                   [N_FRONT, SHELF_TOP + 4], [PLATE_T - E, PLATE_TOP - 1]]);
    }
    carriage_screws();
    // back relief: only the carriage footprint touches the stage
    for (s=[-1,1]) box([s > 0 ? CAR_W/2 - 0.5 : -N_HALF - 1, -1, N_SHELF_BOT - 1],
                       [s > 0 ? N_HALF + 1 : -CAR_W/2 + 0.5, RELIEF, PLATE_TOP + 1]);
    rotate([90, 0, 90]) linear_extrude(2*N_HALF + 2, center=true)   // below the carriage, 45 degree step
      polygon([[-1, N_SHELF_BOT - 1], [RELIEF, N_SHELF_BOT - 1], [RELIEF, -CAR_L/2 - RELIEF], [0, -CAR_L/2], [-1, -CAR_L/2]]);
    v_hole(0, TOOL_Y, N_SHELF_BOT, N_PILOT + 0.3 + HOLE_GROW, N_SHELF_T);
    for (sx=[-1,1], sy=[-1,1]) v_hole(sx*N_HOLE/2, TOOL_Y + sy*N_HOLE/2, N_SHELF_BOT, 2.6 + HOLE_GROW, N_SHELF_T, $fn=24);
  }
}

// =================================================================== paste head
// Shelf and cap outline (XY): back edge rises at 45 degrees from the walls, so the column
// prints on its back, and stays PASS_Y clear of the stage motor over the stage width.
module fin_outline() polygon([[-P_IN - E, P_FRONT], [P_IN + E, P_FRONT], [P_IN + E, 0],
                              [P_IN, FIN_K - P_IN], [0, FIN_K], [-P_IN, FIN_K - P_IN], [-P_IN - E, 0]]);

// Column: plate on the carriage, two side walls running past the stage on either side,
// the motor shelf high up so the needle tip is level with the nozzle tip, and a cap that
// ties the walls above the key's travel. The key slides between the walls.
module paste_column() {
  difference() {
    union() {
      box([-P_HALF, 0, COL_BOT], [P_HALF, PLATE_T, PLATE_TOP]);                        // plate
      for (s=[-1,1]) box([s > 0 ? P_IN : -P_HALF, 0, COL_BOT], [s > 0 ? P_HALF : -P_IN, P_FRONT, WALL_TOP]);
      translate([0, 0, P_SHELF_BOT]) linear_extrude(P_SHELF_T) fin_outline();          // motor shelf
      translate([0, 0, WALL_TOP - CAP_T]) linear_extrude(CAP_T) fin_outline();         // cap
    }
    carriage_screws();
    tear_z(0, TOOL_Y, P_PILOT + 0.3 + HOLE_GROW, P_SHELF_BOT - 1, P_SHELF_TOP + 1);
    for (sx=[-1,1], sy=[-1,1]) tear_z(sx*P_HOLE/2, TOOL_Y + sy*P_HOLE/2, 3.2 + HOLE_GROW, P_SHELF_BOT - 1, P_SHELF_TOP + 1, $fn=24);
  }
}

// Barrel holder: hangs under the shelf on the 4 motor screws, so the dispensing force
// closes through motor -> screws -> lip -> barrel flange and never loads the column or the stage.
// The barrel loads from the front: flange ears front to back into the slot, barrel into the clip.
module paste_barrel_holder() {
  difference() {
    union() {
      box([-BH_HALF, TOOL_Y - BH_HALF, BH_Z3], [BH_HALF, TOOL_Y + BH_HALF, P_SHELF_BOT]);
      box([-6, TOOL_Y - BAR_OD/2 - 4.2, CLIP_Z], [6, TOOL_Y - BAR_OD/2 + 1, BH_Z3 + E]);   // spine
      translate([0, TOOL_Y, CLIP_Z]) cylinder(d=BAR_OD + 0.3 + 2*CLIP_T, h=CLIP_H);
    }
    translate([0, TOOL_Y, BH_Z1 - 1]) cylinder(d=BORE_D, h=BH_BLOCK_T + 2);                 // pusher bore
    box([-FL_D/2 - 0.4, TOOL_Y - FL_W/2 - 1.5, BH_Z2], [FL_D/2 + 0.4, TOOL_Y + BH_HALF + 1, BH_Z1]);   // flange slot
    translate([0, TOOL_Y, BH_Z3 - 1]) cylinder(d=BAR_OD + 0.4, h=LIP_T + 2);                // barrel through the lip
    box([-(BAR_OD + 0.4)/2, TOOL_Y, BH_Z3 - 1], [(BAR_OD + 0.4)/2, TOOL_Y + BH_HALF + 1, BH_Z2 + E]);
    translate([0, TOOL_Y, CLIP_Z - 1]) cylinder(d=BAR_OD + 0.3, h=CLIP_H + 2);              // clip bore
    box([-CLIP_OPEN/2, TOOL_Y, CLIP_Z - 1], [CLIP_OPEN/2, TOOL_Y + BAR_OD, CLIP_Z + CLIP_H + 1]);   // snap opening
    for (sx=[-1,1], sy=[-1,1]) translate([sx*P_HOLE/2, TOOL_Y + sy*P_HOLE/2, BH_Z3 - 1]) {
      cylinder(d=3.2 + HOLE_GROW, h=200, $fn=24);
      cylinder(d=CB_D + HOLE_GROW, h=1 + BH_CB, $fn=32);
    }
  }
}

// Key: clamps the top of the lead screw (M3 x 10 pinch screw) and slides between the walls
module paste_key() {
  difference() {
    translate([-KEY_X/2, -KEY_Y/2, 0]) cube([KEY_X, KEY_Y, KEY_H]);
    translate([0, 0, -1]) cylinder(d=8.3, h=KEY_H + 2);
    box([0, -0.6, -1], [KEY_X/2 + 1, 0.6, KEY_H + 1]);
    translate([9, KEY_Y/2 + 1, KEY_H/2]) rotate([90, 0, 0]) cylinder(d=3.4, h=KEY_Y/2 + 1, $fn=24);
    translate([9, 0, KEY_H/2]) rotate([90, 0, 0]) cylinder(d=2.7, h=KEY_Y/2 + 1, $fn=24);
  }
}

// Pusher: twist onto the bottom of the lead screw (it forms its own thread), add a drop of glue
module paste_pusher() difference() {
  cylinder(d=PUSH_D, h=PUSH_L);
  translate([0, 0, PUSH_END]) cylinder(d=7.7, h=PUSH_L);
}

// =================================================================== fit test
module fit_test() {
  difference() {
    translate([-CAR_W/2, -CAR_L/2, 0]) cube([CAR_W, CAR_L, 2]);
    for (sx=[-1,1], sz=[-1,1]) translate([sx*CAR_HOLE_DX/2, sz*CAR_HOLE_DZ/2, -1]) cylinder(d=M3_D, h=4, $fn=24);
    translate([0, 0, 1.4]) linear_extrude(1) polygon([[-3, 4], [3, 4], [0, 10]]);   // arrow toward the stage motor
  }
  translate([CAR_W/2 + 4 + N_SIZE/2, 0, 0]) difference() {
    translate([-N_SIZE/2, -N_SIZE/2, 0]) cube([N_SIZE, N_SIZE, 2]);
    translate([0, 0, -1]) cylinder(d=N_PILOT + 0.3 + HOLE_GROW, h=4);
    for (sx=[-1,1], sy=[-1,1]) translate([sx*N_HOLE/2, sy*N_HOLE/2, -1]) cylinder(d=2.6 + HOLE_GROW, h=4, $fn=24);
  }
}

// =================================================================== preview only
C_DARK = [0.13, 0.13, 0.14]; C_PRINT = [0.93, 0.45, 0.12]; C_PRINT2 = [0.98, 0.62, 0.25];
C_STEEL = [0.78, 0.79, 0.80]; C_BRASS = [0.80, 0.63, 0.30]; C_JUKI = [0.15, 0.55, 0.32];
C_WHITE = [0.94, 0.94, 0.92]; C_BLUE = [0.20, 0.45, 0.85]; C_BARREL = [0.88, 0.92, 0.96, 0.45];
C_PASTE = [0.55, 0.57, 0.58]; C_RED = [0.85, 0.15, 0.10];

// Stage from the seller drawing: 30 wide, 28 tall, length = stroke + 75 (100 mm stroke).
// Carriage shown 20 mm above its lowest position.
module stage() {
  zb = -CAR_L/2 - 20; zt = CAR_L/2 + 80;
  color(C_DARK) {
    box([-STAGE_W/2, -28, zb - 5], [STAGE_W/2, -20, zt + 5]);
    for (s=[-1,1]) box([s*STAGE_W/2 - (s > 0 ? 3 : 0), -28, zb], [s*STAGE_W/2 + (s < 0 ? 3 : 0), -5, zt]);
    box([-STAGE_W/2, -28, zb - 5], [STAGE_W/2, 0, zb]);
    box([-STAGE_W/2, -28, zt], [STAGE_W/2, 0, zt + 5]);
    box([-CAR_W/2, -14, -CAR_L/2], [CAR_W/2, 0, CAR_L/2]);
    translate([0, -14, zt + 5]) box([-14, -14, 0], [14, STAGE_MOTOR_PROUD + 14, 30]);
  }
  color(C_STEEL) translate([0, -14, zb]) cylinder(d=6, h=zt - zb, $fn=24);
}

module nozzle_head() translate([0, TOOL_Y, SHELF_TOP]) {
  color(C_DARK) translate([-14, -14, 0]) cube([28, 28, N_LEN]);
  color(C_STEEL) translate([0, 0, -1.6]) cylinder(d=N_PILOT, h=1.6);
  zt = N_LEN;
  color(C_STEEL) { translate([0, 0, zt]) cylinder(d=6, h=2); translate([0, 0, zt + 2]) cylinder(d=9.2, h=5.7, $fn=6); translate([0, 0, zt + 7.7]) cylinder(d=11, h=4); }
  color(C_WHITE) { translate([0, 0, zt + 11.7]) cylinder(d=11, h=13.8); translate([0, 0, zt + 25.5]) cylinder(d=9.8, h=9.8); }
  color(C_BLUE) translate([0, 0, zt + 35.3]) cylinder(d=10.3, h=4.6);
  z0 = -1.6;
  color(C_BRASS) translate([0, 0, z0 - 9.5]) cylinder(d=9, h=9.5);
  color(C_JUKI) translate([0, 0, z0 - 11.5]) cylinder(d=12, h=2);
  color(C_BRASS) translate([0, 0, z0 - 18.5]) cylinder(d=8, h=7);
  color(C_JUKI) translate([0, 0, z0 - 25]) cylinder(d=15, h=6.5);
  color(C_STEEL) translate([0, 0, z0 - 30.5]) cylinder(d=4.5, h=5.5);
  color(C_DARK) translate([0, 0, z0 - 37]) cylinder(d1=0.7, d2=3.5, h=6.5, $fn=16);
}

module paste_head(fill=0.6) {
  push = PUSH_LOW + (PUSH_HIGH - 3 - PUSH_LOW)*fill;    // pusher bottom on the piston
  translate([0, TOOL_Y, 0]) {
    color(C_DARK) translate([0, 0, P_SHELF_TOP]) linear_extrude(P_LEN) offset(delta=4, chamfer=true) square(P_SIZE - 8, center=true);
    color(C_STEEL) translate([0, 0, P_SHELF_TOP - P_PILOT_H]) cylinder(d=P_PILOT, h=P_PILOT_H);
    color(C_STEEL) translate([0, 0, push + PUSH_END]) cylinder(d=8, h=SCREW_LEN, $fn=24);
    color(C_PRINT2) translate([0, 0, push]) paste_pusher();
    color(C_PRINT2) translate([0, 0, push + PUSH_END + SCREW_LEN - KEY_H]) paste_key();
    // barrel, flange (ears front to back), piston, paste, luer outlet and needle
    color(C_WHITE) translate([0, 0, push - PISTON_H]) cylinder(d=BAR_OD - 3.2, h=PISTON_H);
    color(C_PASTE) translate([0, 0, FL_TOP - BAR_L + BAR_FLOOR]) cylinder(d=BAR_OD - 3.2, h=push - PISTON_H - (FL_TOP - BAR_L + BAR_FLOOR));
    color(C_BARREL) difference() {
      union() {
        translate([0, 0, FL_TOP - BAR_L + 10]) cylinder(d=BAR_OD, h=BAR_L - 10);
        translate([0, 0, FL_TOP - BAR_L]) cylinder(d1=5, d2=BAR_OD, h=10);
        translate([0, 0, FL_TOP - FL_T]) scale([1, FL_W/FL_D, 1]) cylinder(d=FL_D, h=FL_T);
      }
      translate([0, 0, FL_TOP - BAR_L + BAR_FLOOR]) cylinder(d=BAR_OD - 3, h=BAR_L);
    }
    color(C_BLUE) translate([0, 0, FL_TOP - BAR_L - 8]) cylinder(d1=6, d2=8, h=8);
    color(C_STEEL) translate([0, 0, P_TIP]) cylinder(d=0.7, h=TIP_L - 8, $fn=12);
  }
}

module assembly() {
  translate([X_SEP/2, 0, 0]) { stage(); color(C_PRINT) nozzle_holder(); nozzle_head(); }
  translate([-X_SEP/2, 0, 0]) {
    stage();
    color(C_PRINT) paste_column();
    color(C_PRINT2) paste_barrel_holder();
    paste_head();
  }
  color(C_RED) translate([-X_SEP/2 - 12, TOOL_Y, N_TIP]) rotate([0, 90, 0]) cylinder(d=0.6, h=X_SEP + 24, $fn=8);   // common tip line
}

if (part == "nozzle_holder") nozzle_holder();
else if (part == "paste_column") paste_column();
else if (part == "paste_barrel_holder") paste_barrel_holder();
else if (part == "paste_key") paste_key();
else if (part == "paste_pusher") paste_pusher();
else if (part == "fit_test") fit_test();
else assembly();
