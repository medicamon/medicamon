// PnP-200: closed printed box for the 24 V supply, mounted on a 20-series extrusion through a
// 2020 straight connector (100 mm strip in the slot, 4 x M5 holes at 10, 40, 60 and 90 mm)
//
// Supply: RS PRO 262-9111, 24 V 6.5 A 156 W, 159 x 97 x 30 mm (LRS-150-24 case).
// Terminals L, N, PE, -V, -V, +V, +V along one end; mount the box with that end down.
//
// Touch protection:
//   - the supply sits fully inside; the lid is held by 4 screws, so it needs a tool to open
//   - every vent is a slot 2.2 mm wide: a finger (12 mm) or a 2.5 mm wire cannot get in
//   - the lid has a lip that overlaps the walls, so there is no straight gap at the joint
//   - cables enter through glands with strain relief: M16 mains, M16 DC, M12 for the frame earth
//   - a wall in the wiring space keeps the mains wires (L, N, PE) apart from the 24 V wires
//   - the 4 frame screws (M5 button heads) sit under the supply's earthed base, far from the
//     terminals; they are at frame potential, so the frame must be bonded to earth
//
// Frame: X across the box, Y out from the extrusion face, Z along the extrusion, Z = 0 at the
// outer face of the wiring end (bottom). Facing the lid, +X is on your left; the mains
// terminals (L, N, PE) are on that side, as in the photo of the supply.
//
// Print without supports in PETG or ASA (a UL94 V-0 grade is better); never PLA.
//   tray: back face on the bed (exported that way)
//   lid:  outer face on the bed (exported that way)
//
// OpenSCAD 2021.01 or newer.

/* [Part] */
part = "assembly"; // [assembly, open, tray, lid]

/* [Supply (check with calipers)] */
PSU_W = 97;
PSU_H = 30;
PSU_L = 159;
FIT = 0.3;
DIV_X = 8.5;          // divider between the PE and the first -V terminal (from the photo, +/- 2 mm)

/* [Box] */
WALL = 3;
BACK_T = 5;           // 5 mm under the M5 heads, so M5 x 10 reaches 5 mm into the connector
LID_T = 3;
SIDE_GAP = 4;         // air along the supply's perforated sides
RAIL_H = 4;           // air behind the supply's base; also clears the M5 button heads
FRONT_GAP = 6;        // air over the mesh
COMP = 34;            // wiring space below the terminals
TOP_GAP = 8;          // hot air space above the supply
LIP_H = 4;            // lid lip inside the walls
SLOT = 2.2;           // vent slot width

/* [Glands and mounting] */
M16_HOLE = 16.4;      // M16 x 1.5 cable gland, locknut inside
M12_HOLE = 12.4;      // M12 x 1.5 cable gland
MAINS_X = 30;
DC_X = -27;
CONN_HOLES = [-40, -10, 10, 40];   // straight connector's M5 holes, from its centre (= box centre)
M5_D = 5.5;
M5_HEAD = [9.5, 2.75];               // ISO 7380 button head: diameter, height
BOSS_D = 7;
BOSS_HOLE = 2.6;      // M3 self-tapping into the print; use your insert's hole size for heat-set inserts

/* [Hidden] */
$fn = 48;
E = 0.01;
IN_W = PSU_W + 2*FIT + 2*SIDE_GAP;
IN_L = COMP + PSU_L + 2*FIT + TOP_GAP;
IN_H = RAIL_H + PSU_H + FIT + FRONT_GAP;
OUT_W = IN_W + 2*WALL;
OUT_L = IN_L + 2*WALL;
TRAY_H = BACK_T + IN_H;               // rim of the tray
PSU_Z0 = WALL + COMP;                 // lower end of the supply
PSU_Y0 = BACK_T + RAIL_H;             // base of the supply
PSU_YF = PSU_Y0 + PSU_H;              // mesh face
GLAND_Y = BACK_T + IN_H/2;
DIV_TOP = TRAY_H - LIP_H - 0.5;
BOSSES = [for (sx=[-1,1], z=[WALL + BOSS_D/2 - 0.5, WALL + IN_L - BOSS_D/2 + 0.5]) [sx*(IN_W/2 - BOSS_D/2 + 0.5), z]];   // merged 0.5 mm into the walls

assert(MAINS_X - 12 > DIV_X + 1 && DC_X + 12 < DIV_X - 1, "a gland nut runs into the divider");
assert(abs(MAINS_X) + 12 < IN_W/2 - BOSS_D, "mains gland nut runs into a lid boss");
assert(GLAND_Y + 12 < DIV_TOP + 4, "gland nut too close to the lid");
assert(SLOT < 2.5, "vent slots must stay below 2.5 mm");

assert(BACK_T + M5_HEAD[1] <= PSU_Y0 - 0.5, "M5 heads touch the supply's base");
assert(OUT_L/2 + CONN_HOLES[0] - M5_HEAD[0]/2 > PSU_Z0 + 2, "an M5 head lands in the wiring space");
assert(M5_HEAD[0]/2 < PSU_W/2 - 15 - 2.5, "M5 heads run into the rails");

echo(str("Box ", OUT_W, " x ", TRAY_H + LID_T, " x ", OUT_L, " mm (X x Y x Z); the tray needs a bed ", OUT_L, " mm long"));
echo(str("Screws: 4 x M5 x 10 button head (ISO 7380) into the straight connector, 4 x M3 x 12 (lid)"));

module box(p0, p1) translate(p0) cube([p1[0]-p0[0], p1[1]-p0[1], p1[2]-p0[2]]);

// =================================================================== tray
module tray() {
  difference() {
    union() {
      difference() {
        box([-OUT_W/2, 0, 0], [OUT_W/2, TRAY_H, OUT_L]);
        box([-IN_W/2, BACK_T, WALL], [IN_W/2, TRAY_H + 1, WALL + IN_L]);
      }
      // rails under the supply
      for (s=[-1,1]) box([s*(PSU_W/2 - 15) - 2.5, BACK_T - E, PSU_Z0], [s*(PSU_W/2 - 15) + 2.5, PSU_Y0, PSU_Z0 + PSU_L]);
      // side ribs that centre the supply
      for (s=[-1,1], z=[58, 80, 100]) mirror([s < 0 ? 1 : 0, 0, 0])
        box([PSU_W/2 + FIT, BACK_T - E, PSU_Z0 + z], [IN_W/2 + E, PSU_YF, PSU_Z0 + z + 6]);
      // corner stops under the supply's lower end, below the terminals' height
      for (s=[-1,1]) mirror([s < 0 ? 1 : 0, 0, 0])
        box([PSU_W/2 + FIT - 7, BACK_T - E, PSU_Z0 - 3], [IN_W/2 + E, PSU_Y0 + 4, PSU_Z0]);
      // divider between mains and 24 V wiring
      box([DIV_X - 1, BACK_T - E, WALL - E], [DIV_X + 1, DIV_TOP, PSU_Z0 - 1.5]);
      // lid screw bosses in the four corners
      for (b=BOSSES) translate([b[0], BACK_T - E, b[1]]) rotate([-90, 0, 0]) cylinder(d=BOSS_D, h=IN_H + E);
    }
    // frame screws into the straight connector, centred on the box, under the supply
    for (z=CONN_HOLES) translate([0, -1, OUT_L/2 + z]) rotate([-90, 0, 0]) cylinder(d=M5_D, h=BACK_T + 2);
    // glands: mains and DC in the bottom wall, frame earth in the +X wall (mains side)
    for (x=[MAINS_X, DC_X]) translate([x, GLAND_Y, -1]) cylinder(d=M16_HOLE, h=WALL + 2);
    translate([OUT_W/2 - WALL - 1, GLAND_Y, WALL + COMP/2]) rotate([0, 90, 0]) cylinder(d=M12_HOLE, h=WALL + 2);
    // lid screw holes
    for (b=BOSSES) translate([b[0], TRAY_H - 12, b[1]]) rotate([-90, 0, 0]) cylinder(d=BOSS_HOLE, h=13, $fn=16);
    // vents: side walls low and high, top wall; 2.2 mm slots
    for (s=[-1,1], z0=[PSU_Z0 + 6, OUT_L - WALL - 52]) for (i=[0:7]) mirror([s < 0 ? 1 : 0, 0, 0])
      box([IN_W/2 - E, PSU_Y0 + 4, z0 + i*6], [OUT_W/2 + 1, TRAY_H - LIP_H - 3, z0 + i*6 + SLOT]);
    for (i=[-7:7]) box([i*5.5 - SLOT/2, PSU_Y0 + 2, OUT_L - WALL - 1], [i*5.5 + SLOT/2, TRAY_H - LIP_H - 3, OUT_L + 1]);
  }
}

// =================================================================== lid
module lid() {
  difference() {
    union() {
      box([-OUT_W/2, TRAY_H, 0], [OUT_W/2, TRAY_H + LID_T, OUT_L]);
      // lip inside the walls
      difference() {
        box([-IN_W/2 + 0.3, TRAY_H - LIP_H, WALL + 0.3], [IN_W/2 - 0.3, TRAY_H + E, WALL + IN_L - 0.3]);
        box([-IN_W/2 + 2.3, TRAY_H - LIP_H - 1, WALL + 2.3], [IN_W/2 - 2.3, TRAY_H + 1, WALL + IN_L - 2.3]);
        for (b=BOSSES) translate([b[0], TRAY_H - LIP_H - 1, b[1]]) rotate([-90, 0, 0]) cylinder(d=BOSS_D + 1, h=LIP_H + 2);
      }
      // closes the gap over the divider
      box([DIV_X - 1, DIV_TOP + 0.3, WALL + 0.3], [DIV_X + 1, TRAY_H + E, PSU_Z0 - 1.5]);
      // ribs that hold the supply down on its rails
      for (s=[-1,1]) box([s*(PSU_W/2 - 4) - 1, PSU_YF + 0.2, PSU_Z0 + 10], [s*(PSU_W/2 - 4) + 1, TRAY_H + E, PSU_Z0 + PSU_L - 10]);
    }
    for (b=BOSSES) translate([b[0], TRAY_H - 1, b[1]]) rotate([-90, 0, 0]) cylinder(d=3.4, h=LID_T + 2, $fn=16);
    // vents over the mesh: 2.2 mm slots, mains wiring space left closed
    for (i=[-6:6], z=[[PSU_Z0 + 15, PSU_Z0 + 72], [PSU_Z0 + 87, PSU_Z0 + 145]])
      box([i*6 - SLOT/2, TRAY_H - 1, z[0]], [i*6 + SLOT/2, TRAY_H + LID_T + 1, z[1]]);
  }
}

// =================================================================== preview only
module ext2040(len) color([0.12, 0.12, 0.13]) difference() {
  translate([-10, -40, 0]) cube([20, 40, len]);
  for (y=[-10, -30]) translate([-11, y - 3, -1]) cube([2.5, 6, len + 2]);
  for (y=[-10, -30]) translate([8.5, y - 3, -1]) cube([2.5, 6, len + 2]);
  translate([-3, -1.8, -1]) cube([6, 2, len + 2]);
}
// 2020 straight connector in the slot: 6 mm rib in the opening, 10 mm wide under the lips, 5 mm thick
module connector() color([0.6, 0.62, 0.65]) translate([0, 0, OUT_L/2]) {
  box([-5, -5.8, -50], [5, -1.8, 50]);
  box([-3, -1.8, -50], [3, -0.8, 50]);
}
module m5_heads() color([0.75, 0.76, 0.78]) for (z=CONN_HOLES)
  translate([0, BACK_T, OUT_L/2 + z]) rotate([-90, 0, 0]) cylinder(d=M5_HEAD[0], h=M5_HEAD[1]);
module psu() {
  color([0.75, 0.76, 0.78]) box([-PSU_W/2, PSU_Y0, PSU_Z0], [PSU_W/2, PSU_YF, PSU_Z0 + PSU_L]);
  color([0.2, 0.2, 0.22]) box([-PSU_W/2 + 8, PSU_YF - 12, PSU_Z0 - 0.5], [PSU_W/2 - 14, PSU_YF + 0.6, PSU_Z0 + 12]);
}
module glands() color([0.25, 0.25, 0.27]) {
  for (x=[MAINS_X, DC_X]) translate([x, GLAND_Y, -14]) { cylinder(d=20, h=14, $fn=6); translate([0, 0, WALL + 14]) cylinder(d=21, h=5, $fn=6); }
  translate([OUT_W/2, GLAND_Y, WALL + COMP/2]) rotate([0, 90, 0]) cylinder(d=15, h=11, $fn=6);
}
module assembly(open=false) {
  translate([0, 0, -40]) ext2040(OUT_L + 80);
  connector();
  color([0.93, 0.45, 0.12]) tray();
  m5_heads();
  psu();
  glands();
  color([0.98, 0.62, 0.25]) translate([open ? OUT_W + 20 : 0, 0, 0]) lid();
}

if (part == "tray") rotate([90, 0, 0]) tray();
else if (part == "lid") translate([0, 0, TRAY_H + LID_T]) rotate([-90, 0, 0]) lid();
else if (part == "open") assembly(open=true);
else assembly();
