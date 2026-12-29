// X-40 v5.32-HDZero parametric airframe = v5.31 made lighter, plan 2 of the weight study (date 2026-12-29). Both video versions use the same model.
//   This file holds the solid shapes. The hollow shells and all their reinforcements are only in the .3mf project files; their data: print/reinf32.py.
//   TA. Main gear wire 4.0 mm, coil 24 mm mean diameter (20 mm mandrel). Channels of gear_rib, gear_strap, C3 and I3 and the cut-out of root_frame follow it.
//   TB. 12 small hatches are closed with taped PET sheets 0.1 mm (list TAPED): no ledge, no magnets, no printed cover. module sheet(name) shows the sheet.
//   TC. cover_steer and cover_fc hold with a front tongue 16 x 4 mm and two magnet pairs at the rear edge. 12 magnet pairs in the aircraft (44 before).
//   TD. rod_stop: printed rings 5 x 5 mm (PA6-CF), glued on the elevon rods in place of 8 steel collars.
//   Foam walls 0.38 mm also in C1, C4, I1, I3 and M2 (only in the .3mf files). Outer shape, spars, hinges, nose leg and electronics are those of v5.31.
//   Mass 1899 g, battery centre y = 322 mm.
//
// X-40 v5.31-HDZero parametric airframe = v5.30 made strong enough for hard landings and for full stick in an overspeed dive (date 2026-12-28). Both video versions use the same model.
//   This file holds the solid shapes. The hollow shells and all their reinforcements (closed seam walls, floors under the nacelles, slanted bulkheads, denser ribs, thicker zones) are only in the .3mf project files; their data: print/reinf31.py.
//   SA. gear_rib: channel walls 1.8 mm, roof and end wall, belly plate runs out to x = 135; its upright plate now stands outside of C3 (x 80 .. 81.2).
//   SB. gear_strap (PA6-CF, one piece from side to side, two carbon strips 1 x 5 x 157 mm) replaces the two gear_cap.
//   SC. Groove in the belly of I3 and M1 for two carbon strips 1 x 5 x 250 mm per side (x 94.6 .. 345.5).
//   SD. root_frame_R / _L: flat PETG frame 1.2 mm between C3 and the inner wing. C3 is 1.35 mm narrower on each side to make room.
//   Outer shape, spars, hinges, nose leg, wire of the main gear, electronics, wiring and flight controller parameters are those of v5.30.
//   Mass 1980 g, battery centre y = 342 mm for a CG at y = -8.
//
// X-40 v5.30-HDZero parametric airframe = v5.29.1 with the changes for real thin-shell printing on the Bambu Lab X2D (date 2026-12-27). Both video versions use the same model.
//   This file holds the solid shapes. The hollow shells (0.45 mm skin, ribs, glue flanges, inside fins, pointed roofs of tunnels and spar bores, open bay ceilings) are only in the .3mf project files.
//   SA. C2 is split at the nose rib into C2a (rear) and C2b (front). In one piece the wall over the slot of nose_rib had to be printed in the air.
//   SB. nose_rib is glued between them, two more alignment pins (x +-73, z -19) go through it. New: nose_frame, 2 pieces of PETG, 1.2 mm, closes the joint above nose_rib.
//   Outer shape, spars, hinges, landing gear, electronics and wiring are those of v5.29.1. Wiring: x40_v5_29_1_HDZero "接線圖與線路審查".pdf.
//   Mass 1878 g, battery centre y = 356 mm for a CG at y = -8.
//
// X-40 v5.29.1-HDZero parametric airframe: every printed part is that of v5.29 (date 2026-12-27). Only two supplies in the wiring changed, see x40_v5_29_1_HDZero "接線圖與線路審查".pdf.
//   Mass 1879 g, battery centre y = 348 mm for a CG at y = -8.
//
// ---- v5.29 header ----
// X-40 v5.29-HDZero parametric airframe = v5.28.1 plus the items below (date 2026-12-27). Both video versions use the same model.
//   RA. C1, C2: channel 5.6 x 10 mm in the left wall of the battery bay (y 246 .. 414) for the leads of video transmitter and airspeed sensor. Before, they lay across the pack and it could not be taken out.
//   RB. C1: roof of the bay under the skin bridge 29.5 -> 32 mm (the pack had 0.4 mm of room).
//   RC. New: battery_bar in two bar_rail glued into C1. Down at y 342, 13 mm forward to the stop. Holds the pack down; before only foam friction did.
//   RD. New: cap_clip_13 (C1) and cap_clip_10 (C4, C5, one per ESC). Electronics have fixed places now, see the wiring document, page 2 F and page 3.
//   RE. C3: room beside the Pi to pull the micro SD card out.
//   RF. I2: the lead tunnel opens straight into the ESC bay (before a slit about 4 mm wide into the bore of the motor leads).
//   Order: slide I1 .. I4 on first, then push gear_rib up. Motor leads: solder at the motor first, then feed them forward to the ESC.
//   Mass 1878 g, battery centre y = 349 mm for a CG at y = -8.
//
// ---- v5.28.1 header ---- X-40 v5.28.1 parametric airframe = v5.28 plus the items below (date 2026-12-27). Both video versions use the same model.
//   QJ. C2: channel 17 x 33 x 10 mm from the bay of the steering servo to the signal tunnel. In v5.28 this was a solid wall and the servo lead had no way out. Only C2 changes, print it from this set.
//   QK. The 5 V UBEC moves from the rear wall of the battery bay to the left wall above the flight controller (x -24.6 .. -14.6, y 45 .. 88, z 25 .. 42), next to the pads that feed it. No printed part changes.
//       Above the flight controller: servo plugs upright on straight pins (y 30 .. 38), C1 at (0, 27, 42), C4 at (19, 51, 31), C5 (HDZero) at (0, 86, 28), USB board at (2, 62, 42). Hatch closed: 0.9 mm or more to every part.
//   Mass 1883 g, battery centre y = 331 mm for a CG at y = -8.
//
// X-40 v5.28 parametric airframe = v5.27 with the faults of the mechanism and assembly review of 2026-12-25 removed. One airframe for both video systems (v5.28 DJI, v5.28-HDZero).
//   All-up 1.85 kg (HDZero) / 1.86 kg (DJI), v5.27: 1.81 / 1.83 kg. CG target y = -8, set with the battery (centre y 354 HDZero, 330 DJI). Wing shape, spars, motors, landing gear loads and flight controller unchanged.
//   Print everything from the v5.28 package. Do not mix with parts of v5.27 or earlier.
//   QA. Hinges: v5.27 had none in the model. Now 18 pairs of printed PA6-CF leaves (x 350, 409, 484, 506, 552, 655 per side; fin 22, 100, 172 mm up the hinge line) and one 1.0 mm GLASS fibre rod per hinge line.
//       Pull the rod out at the wing tip / fin top and the surface comes off; a piece of clear tape there holds it in flight. No carbon or steel rod: it would lie parallel to antenna ANT2.
//   QB. Elevon servos: PETG cradles with slots for the ears, closed by two servo_tab with M2 x 6 countersunk screws. v5.27: no mount, servo 1 mm too large for the bay, the arm cut into the cover.
//       Shaft 9.0 mm above the datum (6.55), bay y -245 .. -209.9, rod 65.1 mm hole to hole (63.9), rod_guide open at the bottom: the servo comes out with its arm and rod.
//   QC. Rudders: one EMAX ES9052MD per side under the fin (S5 right, S9 left, both function 21) with a 96.3 mm rod of 1.5 mm music wire. v5.27: one servo with two Bowden cables, 155 deg of bends, up to 9 deg of rudder play.
//   QD. Nose steering: servo on the centre line, arm level with steer_arm (PA6-CF, on the 4 mm Ti shaft, now 88 mm). v5.27: the servo arm hit C2 and stood 13 mm higher than the shaft arm.
//       Shaft, steer_arm, rod and servo arm go in from above as one unit, the yoke is clamped on from below. The rod is 1.0 mm music wire with a U bend, 10 mm high: spring and overload fuse for the servo.
//       Leg bolts M3 x 35 (30: thread too short for the lock nut).
//   QE. Fins: fin_key, a 3 x 28 mm PA6-CF blade from the lower wing skin 30 mm up into the fin. v5.27: butt joint on a 0.45 mm skin, about 110 MPa at 26 m/s, the foam breaks at 15 .. 20.
//   QF. Nose bay: the airspeed sensor stands upright on a slide-in carrier in front of the vent, so the battery comes out past it. The 5 V UBEC stood on the rear wall of the battery bay (v5.28.1: above the flight controller, QK) (it was sealed below pi_tray).
//   QG. 44 alignment pins (1.75 mm filament, 11.5 mm long) in the glue joints. Spar bores 6.4 / 5.4 mm for a 0.2 mm glue gap.
//   QH. Lead tunnels 9 / 10 mm: a servo plug (8.0 mm) and a 6-pin JST-GH plug (9.7 mm) go through. They run in front of the servo bays, clear of the arms.
//   QI. Main gear: straight axle 31 mm (18.6 / 22.6), room for the wheel and both collars. Same wire, same limit (168 N on one wheel).
//   Checked with mech/check28.py: fit, joints, build order, service and lead checks, all passed for both video systems. A model has no print error: print one hinge pair and one servo cradle first and try them.
//   Printer, filament and slicer settings: as v5.27 (Bambu Lab X2D, see below).
// ============================================================================
// ---- v5.27 header ---- X-40 v5.27 parametric airframe = v5.26 with a wider wing, a sturdier landing gear and the Raspberry Pi back on board. One airframe for both video systems (v5.27 DJI, v5.27-HDZero).
//   All-up 1.82 kg (HDZero) / 1.83 kg (DJI), v5.26: 1.66 / 1.68 kg. No lead: the battery slides in its bay to set the CG (target y = -8, flown in simulation -13 .. -2).
//   Print everything from the v5.27 package. Do not mix with parts of v5.26 or earlier (outer wing, elevons, C2, C3, nose, gear slot changed).
//   PA. Wing: x 0 .. 345 unchanged, tip 608 -> 680 mm, tip chord 166 -> 200 mm. S 0.574 m2, span 1.360 m. Elevons split at x 494, servos at x 410 and 525. Aft spar 1200 mm.
//       Purpose: lower landing speed, more roll damping (+27 %), roll power (+27 %) and pitch power (+30 %) against gusts near the ground. It costs about 40 g of foam.
//   PB. Main gear: 4.5 mm SWP-B wire with one coil per side again (one wheel 168 N, v5.26: 113 N). Contact plane z = -138, 8 mm lower. Wheels 45 mm behind the CG, track 320 mm.
//       Not chosen in the layout study: track 400 / 440 (no gain), longer wheel base (bounces more), two nose wheels (worse).
//   PC. Nose leg: steered trailing arm with a die spring, 45 mm of travel (v5.26: 20 mm strut). The aircraft stands 1.5 deg nose down, so the wing carries less right after the touch-down.
//   PD. Raspberry Pi Zero 2 W (or a board of the same size) in its own bay behind the main gear, with a 5 V 3 A regulator, an air inlet and a pocket for a downward camera. Height sensor TFmini-S in the belly at y = 128.
//   Fin claim of v5.26 corrected: the upright fins give +2 .. 5 % yaw stability, not +17 .. 19 %. The large number was an artefact of the panel layout in the vortex-lattice model.
//   Printer: planned for the Bambu Lab X2D (main nozzle 256 x 256 x 260 mm, both nozzles 235.5 x 256 x 256 mm, nozzle 300 C, bed 120 C, chamber 65 C). Every part fits, the longest one is 220 x 210 x 112 mm.
//     Foaming PLA / ASA and PA6-CF: main nozzle only, hardened steel 0.4 mm. TPU 95A (nose_bump) also on the main nozzle.
//   Filament sold in Taiwan (checked 2026-12-24): Bambu PLA Aero or eSUN PLA-LW, Bambu ASA Aero, PETG Basic, PA6-CF, TPU 95A.
//   Slicer: one wall 0.45 mm, layer 0.25, infill 1.5 % "adaptive cubic", hatch covers 10 %. This setting is part of the mass table. PETG / PA6-CF gear and motor parts: see the README of the print package.
// ============================================================================
// ---- v5.26 header ---- X-40 v5.26 parametric airframe = v5.25 made lighter, with upright fins and lighter motors. One airframe for both video systems (v5.26 DJI, v5.26-HDZero).
//   All-up 1.66 kg (HDZero) / 1.68 kg (DJI), v5.25: 1.98 kg. No lead: the battery slides in its bay to set the CG (target y = -1, allowed -6 .. +5).
//   Print everything from the v5.26 package. Parts of v5.25 do not fit (spar channels, motor nacelles, fins, GPS bay, battery bay).
//   NA. Fins upright (fin_cant 8 -> 0): yaw stability +17 .. 19 %, yaw damping +17 %, rudder +10 .. 40 % (vortex-lattice model). Slots, rudder tubes and the antenna groove turn with the fin.
//   NB. Motors EMAX ECO II 2306 1700KV (30 g instead of 57 g) on motor_plate + motor_mount (PA6-CF, four posts), propeller plane unchanged at y = -445.
//       Propeller hub 8.9 mm on the M5 shaft with a 5 mm ring: about 4.6 mm of thread is left, so use a full-height M5 nut (DIN 934, 4.0 mm) and medium thread locker, no nylon-insert nut.
//       Measure motor base to propeller blade middle: 22.5 mm. Another value: change motor_stack.
//   NC. Main gear wire 4.0 mm SWP-B without a coil, legs rake 5 mm aft. 1100 MPa at 2.0 m/s on one wheel. Limit used: 113 N on one wheel.
//   ND. Battery bay y 258 .. 411 (v5.25: 329 .. 411). Foam blocks in front of and behind the pack instead of printed spacers. There is no place for the Raspberry Pi any more: the radio script, the ground program and the flight controller log do its job.
//       Magnets at all hatches again (40 places, 80 magnets), hatch tongues are gone: the compass no longer sits there.
//   NE. GPS / compass in the tail (0, -245), 0.3 m from the battery leads. cover_gps is held by clear tape, no magnets. Cable to the FC through the rudder-servo bay, about 40 cm longer.
//   NF. Spars: main CF tube 6 x 4 x 460, aft CF tube 5 x 3 x 1100 (1 m tube + piece, joined by a 3 mm rod 60 mm long at x = 450). The left ballast bay is gone.
//   NG. HDZero: Race V3 transmitter (28 x 32 x 5, 5.5 g) on its own tray, one heat sink 14 x 14 x 6.
//   Slicer: one wall 0.45 mm, layer 0.25, infill 1.5 % "adaptive cubic", hatch covers 10 %. This setting is part of the mass table.
// ============================================================================
// ---- v5.25 header ---- X-40 v5.25 parametric airframe = v5.24 with the faults of the review of 2026-12-24 removed. One airframe for both video systems (v5.25 DJI, v5.25-HDZero).
//   Print again (compared with v5.24): C2, C3, I2 (2x), I3_R, I3_L, I4 (2x), cover_avionics, cover_steer, gear_rib (2x), gear_cap (2x), motor_mount (2x); HDZero also vtx_tray_HDZero.
//   New: nose_rib, nose_plate, hatch_tongue_avionics, hatch_tongue_steer. No longer used: nose_block.
//   MA. Magnets away from the compass: the pairs at y = 240 (avionics cover) and y = 200 (steering cover) are gone, two PETG tongues hold these edges under the 4 mm bridge between the hatches.
//       Field left at the compass 2 .. 54 uT (v5.24: 143 .. 317 uT, the firmware refuses to arm above 180). Magnets 88 -> 80. Put the tongue in first, then close the cover.
//   MB. Main gear wire 4.0 -> 4.5 mm (SWP-B). Elastic up to about 168 N (v5.24: 118 N), that is 2.0 m/s sink on ONE wheel (v5.24: 1.8 m/s, not 2.25 as written there). Coil inner diameter still 20 mm.
//   MC. Motor wire tunnel 8 -> 10 mm for three 16 AWG silicone wires per side. These wires (52 g) were missing in the mass table of v5.24.
//   MD. Nose: one-piece PETG cross rib from joint to joint with the tube block in its centre, 1.2 mm plate on the pocket floor. No 0.3 mm slits any more, so no special slicer setting.
//       Nose leg 4 mm Ti-6Al-4V (the 3 mm leg bends at 70 N), brass tube OD 5 / ID 4.1 (5.0 x 0.2 with 4.5 x 0.2 inside), spring OD 9 x 1.4, 16 coils, free length 47 mm, 5.3 N/mm.
//       LW-PLA stress at 100 N + 30 % drag 17 MPa, v5.24 had 24 MPa at 60 N. Limit used: 115 N.
//   ME. HDZero tray: two ribs 3.5 mm high instead of three of 7 mm, more air past the video transmitter.
//   Mass model: 1982 g (DJI), 1984 g (HDZero) with ballast, CG y = -2.0 mm.
// ============================================================================
// ============================================================================
// ---- v5.24 header ---- X-40 v5.24 parametric airframe = v5.23 with a new landing gear, reinforced gear mounts and belly vents. One airframe for both video systems (v5.24 DJI, v5.24-HDZero).
//   Print again (compared with v5.23): C2, C3, I2 (2x), I3_R, I3_L, cover_esc (2x), cover_avionics. New: gear_rib (2x, mirror), gear_cap (2x), nose_block, battery_floor.
//   No longer used: gear_clamp_R / _L.
//   LA. Main gear: v5.23 screwed the wire to the 0.45 mm LW-PLA belly skin (3 x M3 inserts per leg). Shell model: 180 MPa in the skin at 100 N wheel load, the material breaks at about 15 .. 20 MPa.
//       Now one spring wire from wheel to wheel (4.0 mm, one coil D24 per side, wheels at x = +-160) in two PETG ribs glued into the C3 / I3 joints: 7 MPa at 129 N (2.5 m/s on one wheel, 0.3 drag).
//       Wire: no permanent set up to 2.25 m/s sink on ONE wheel (1455 MPa), 1646 MPa at 2.5 m/s. The v5.22 / v5.23 leg had 2151 MPa at 2.5 m/s, not 1430 as stated then (the coil has a longer lever than assumed).
//       Bend the wire over part = "gear_wire_form" (flat in the x-z plane except for the coil pitch); inner diameter of the coil 20 mm. Stress relief 250 C, 30 min.
//   LB. Nose leg: two 0.3 mm slits in C2 make the slicer print a cross of double skins, a PETG block (nose_block) in its centre holds the brass tube. Compression spring OD 8 x wire 1.0 x free length 46 mm, 14 coils (2.4 N/mm) between block and collar,
//       18 mm travel. With a rigid leg the simulated aircraft bounced on the nose wheel and turned over in every second windy automatic landing.
//   LC. battery_floor: 0.6 mm PETG sheet on the floor of the battery bay (28 -> 8 MPa in a 10 g landing).
//   LD. Belly vents: 12 x 24 mm under the FC, 10 x 15 mm under the Pi, 14 x 8 mm under each ESC. They cool the bays and give the barometer the right static pressure (see the parameter file, LD).
//       Tape the edges of cover_fc and close the ESC cable tunnels with foam. Never close the belly holes. Keep water out: do not fly in rain.
//   LE. Pocket 43 x 16 mm in C2 for a TFmini-S range finder (automatic landing). Without the sensor cover it with tape.
//   Slicer: "slice gap closing radius" 0.05 mm or less, otherwise the slits of LB disappear.
//   Mass model: 1841 g (DJI), 1840 g (HDZero), CG y = -0.8 / -1.5 mm, no nose ballast.
// ============================================================================
// ---- v5.23 header ---- X-40 v5.23 parametric airframe = v5.22 with a new nose cover and new video inserts. One airframe for two video systems:
//   v5.23 = DJI O4 Pro, v5.23-HDZero = HDZero Freestyle V2 + Micro V3. Every other part is the same file for both.
//   Print again (compared with v5.22): C1, cover_nose. New: belly_scoop and the inserts below. No longer used: antenna_clip_R / _L, camera_seat (v5.22), vtx_heat_shield_tray.
//   DJI inserts:    camera_seat_DJI, vtx_tray_DJI, antenna_stalk_R, antenna_stalk_L.
//   HDZero inserts: camera_seat_HDZero, vtx_tray_HDZero, antenna_stalk_HDZero (right), antenna_blank_L.
//   KA. Lens: v5.22 kept the lens front 2.9 mm inside the shell behind a 40 deg cone; at 155 deg the shell covered 22 % of the picture.
//       Now the lens front stands 1.5 mm outside the shell (cam_proud) in an 18.5 mm hole (lens_bore). Measure the lens barrel first.
//       The opening runs down to the cover edge and the left-over body skin below the camera is removed, so the cover lifts straight up.
//       In v5.22 the cover hit the camera when it was lifted.
//   KB. camera_seat: same foot for both cameras; the seat closes the opening below the lens. Fix the camera with 1 mm double-sided foam tape.
//   KC. vtx_tray_HDZero: open centre, 2.5 mm air gap above and below the case, 6 mm behind it for the antenna plug.
//   KD. antenna_stalk: holds the antenna upright beside the nose cover, element 60 (DJI) / 80 mm (HDZero) above the datum. In v5.22 the DJI antennas
//       left the side ports without a holder; lying sideways they lost the picture in more than half of the simulated flights.
//       Print the stalk standing (PETG, 100 % infill). Hold coax and antenna with three 2.5 mm cable ties. It breaks before the fuselage does.
//   Nose ballast slabs now 3.0 x 19 x 17.5 mm (v5.22: 2.5 x 20.5 x 19.5, they touched the camera). Needed in total: DJI 4.1 g, HDZero 7.1 g (cut both slabs equally).
//   KG. Cooling: in v5.22 only 0.2 g/s of air passed the transmitter at 14 m/s. New: belly_scoop (lip in front of the inlet, hood over the rear slot),
//       rear slot 18 x 4 -> 24 x 7 mm, transmitter pocket 3 mm deeper, two 9 x 9 x 12 mm aluminium heat sinks on the transmitter through the top vent,
//       3 mm EVA pad between the pocket and the battery (keeps the warm air off the battery). Do not close the top vent (simulated: 12 K hotter).
//   Mass model: 1790 g (DJI), 1792 g (HDZero), CG y = -2.0 mm in both.
// X-40 v5.22 parametric airframe (v5.21 plus the mechanical part of the 27 targets in "X40 v5.22 改版目標")
//   Print again (geometry changed): C3, I2_R, I3_L, I3_R, I4_R, M1_R, M2_L, M2_R, T1_R, T2_R, fin_L, fin_R, cover_rx, cover_rx_L,
//     cover_elevon_servo_R. New: elevon_in_R, elevon_out_R, cover_elevon_servo2_R, elevon_horn_in / _out, rod_guide_in / _out,
//     motor_mount. No longer used: elevon_R, motor_firewall. *_R parts also mirrored (X = -1) for the left side.
//     Unchanged from v5.20 / v5.21: C1, C2, C4, C5, I1_R, rudder_R, gear_clamp_R, all other covers and small parts.
//   JA. Elevon split at x = 460 mm: inner panel 341..460, outer panel 460..592 mm, one ES08MA II each (S1 / S2 inner L / R, S7 / S8 outer L / R).
//       Do not buy the "HV" version of the servo: at 6 V it has only 1.4 kg cm.
//   JB. Servo bay 12.4 mm clear height for the 11.5 mm wide servo. In v5.21 the bay left 10.0 mm: the servo did not fit under the cover.
//       Outer servo 62 mm outboard of the inner one, lead through a 7 mm channel into the inner bay; servo leads need extensions: outer 410 mm, inner 350 mm at least (45 cm fits all four).
//   JC. Linkage 2.25 : 1: servo arm 8 mm, printed control horn (PA6-CF) 18 mm below the hinge axis, 1.5 mm music wire 63.9 mm hole to hole,
//       2.8 mm inboard of the horn plane. Servo arm at right angles to the rod at 5 deg elevon up.
//       Update 2026-12-23 (linkage study, "X40 v5.22 升降副翼連桿選型"): both holes 1.5 mm, drilled to fit the wire; bend the wire AFTER it is through the servo
//       arm (Z) and hold the L-bend at the horn with a collar. No ball links: they do not fit in the servo bay. A Z-bend pushed through a finished hole needs
//       2 .. 2.4 mm and leaves 3.5 .. 4.8 mm play at the trailing edge.
//       rod_guide (PA6-CF) moved from y = -266 to -271: at -266 the servo-side collar hit the lower skin at 3 deg down. Three collars per rod, bore 1.5 mm,
//       OD 5.2 mm and width 4.8 mm at most: two are the travel stops 25.5 deg up / 13.4 deg down, one holds the rod in the horn.
//       Servo arm centre at least 3.5 mm above the servo case, servo moved inboard until rod and fuselage axis are parallel (up to 3.9 mm free).
//       Print again if already printed: elevon_horn_in / _out, rod_guide_in / _out, cover_elevon_servo_R, cover_elevon_servo2_R (arm slot 1 mm wider outboard).
//       Acceptance: 100 g on the trailing edge of a panel moves it 1.4 mm at most (3 N m/rad); free play 0.3 mm at most.
//   JD. motor_mount (PA6-CF only; the screws end in the flange at up to 65 C, 56 C after landing, PETG-CF is too close to its limit): spigot 22 mm OD bonded 24 mm deep into the nacelle (epoxy, Tg 60 C or more), 3 mm flange, 7 mm stand-offs,
//       4 x M3 heat-set inserts in the flange. Ti-6Al-4V screws M3 x 16 (steel conducts 7 times more heat into the bond). No insert in LW-PLA any more.
//       Prop plane stays at y = -445 with a 36 mm motor + adapter stack (fixed APC 7x5E); measure yours and change motor_standoff if it differs.
//   JE. (replaced by LA in v5.24) Main legs 3.5 mm music wire with a coil of 2.5 turns, mean diameter 22 mm. The strength figures given for it were wrong: 1.7 m/s on one wheel is its real limit, not 2.5.
//       Calculated wire stress at 2.5 m/s on one wheel 1430 MPa (yield about 1500); v5.21 straight 3 mm leg: 2000 MPa already at 1.5 m/s.
//   JH. Washout 2.8 -> 4.5 deg, thickness of the outer wing 9.2..10 -> 11.5 %.
//   JK. Drooped leading edge outboard of x = 200..280 mm: 2.5 % chord over the front 20 % of the chord.
//       CFD: flow stays attached at the leading edge, CL at 16 deg 0.59 -> 0.67. Reversed flow on the outer wing at 13 deg 76 -> 61 % (target 30 % not reached).
//   JI. Antenna, coax and Bowden grooves moved with the new wing surface. Nose ballast slabs 2.5 x 20.5 x 19.5 mm, 2 x 11.3 g at most.
//   Print: white LW-PLA (or LW-ASA for I4_R, which holds the hot motor mount), single wall 0.032 g/cm2, infill 1.5 % (v5.21: 2 %).
//   Mass model: printed parts 777 g, all-up 1790 g with 21.9 g nose ballast, CG y = -2.0 mm (allowed -5 .. +5). Limit 1850 g.
// ============================================================================
// X-40 v5.21 parametric airframe (review of v5.20: aerodynamics / mechanism / motors / electrics / flight control)
//   v5.21 changes printed geometry: NONE. Print set = x40_v5_20_print_parts.zip (41 STL). Changed: the landing-gear wire /
//   wheel data in this file, the print specification and the balance procedure.
//   HI. Landing gear: static_attitude 4 -> 1.5 deg nose-up. Nose wheel contact z -146.3 -> -136.1 mm = nose leg 10.2 mm
//       shorter (main legs unchanged, contact z -130). With 4 deg the nose wheel touches before the mains at the usual
//       touchdown attitude (about 3 deg) and the aircraft porpoises into a propeller strike. Wheels: soft foam (EVA / sponge),
//       same diameters (55 / 45 mm). Drop test before flight: complete aircraft, 5 cm, level: first rebound <= 1 cm.
//       Propeller ground clearance at rest +17 mm; rotation prop-strike angle unchanged (13.1 deg, set by the main wheels).
//   HB. Mass: v5.20 counted the shell as outer skin area x 0.045 g/cm2 = 603 g. The 41 STL have 20334 cm2 of printed wall
//       (outer skin 13281, x-seam faces 2053, y-seam faces 1850, bays / gaps / covers 3150) and 20792 cm3 of volume.
//       Print specification: LW-PLA single wall 0.032 g/cm2 (coupon 100 x 100 mm single wall = 3.2 +- 0.2 g), infill 2 %,
//       y-seam faces open (0 top / bottom layers on that side), x-seam faces closed. Result 820 g shell, AUW about 1.70 kg.
//       Gates: AUW <= 1.85 kg to fly with the v5.21 parameters; never >= 2.00 kg. Weigh every part and use
//       x40_v5_21_mass_cg.py: it gives AUW, CG, inertia and the nose ballast. The fixed 12.27 g of v5.20 GG is withdrawn:
//       the calculated ballast is between 0 and 81 g depending on the print; the slab position below stays valid.
//   HH. Elevon neutral (servo centred, SERVO1/2_TRIM) = 4 deg trailing edge UP; travel 25 deg up / 20 deg down unchanged.
//   HA, HC..HG, HJ: ArduPlane parameters / radio settings, see x40_v5_21_arduplane_baseline.param.
// ============================================================================
// X-40 v5.20 parametric airframe (review of v5.19: aerodynamics / flight control / mechanism / electrics)
//   v5.20 changes printed geometry: NONE. Print set = x40_v5_20_print_parts.zip (v5.18 rev2 parts + v5.19 I3_L / I3_R
//   with the y = -1.0 mm CG dimple, rendered from this file). Changes are build / assembly / parameter items:
//   GG. Nose ballast: v5.19 "+12.8 g at y = +420 mm" is not buildable - y 411..448 is the O4 Pro VTX pocket with the PETG
//       heat-shield rails (the 24 mm centre gap is the cooling path from the y 415..419 rear-bottom intake) and the
//       airspeed_mount covers x +-13.5, y 411..424 on the nose-hatch floor. v5.20: two lead slabs (part = "nose_ballast_L/R",
//       reference only, not printed) 2.3 x 14.0 x 16.8 mm, 6.13 g each (lead 11.34 g/cm3; tungsten putty: same mass, any
//       shape inside the same box), epoxy-bonded on the C1 nose-hatch floor at x +-6.6..8.9, y 432..446, z 25.05..41.85,
//       beside the coax / pitot riser opening (x +-6.5, y 437.5..459). Mesh check (C1, cover_nose, camera_seat,
//       airspeed_mount/tray, vtx tray): no intersection, >= 1.21 mm to cover_nose, 2.5 mm to camera_seat.
//       Result (rev3 mass model + 12.27 g): AUW 1505.4 g, CG [0.000, +0.003, 11.85] mm (target y 0.0, SM 9.0 % with the
//       CFD neutral point -47.6 mm; v5.19 quoted 8.22 % from the wing-only VLM point -43.4 mm).
//   GH. Elevon linkage: mechanical advantage >= 1.6 (servo-arm hole radius <= control-horn hole radius / 1.6; e.g. 10 mm
//       arm hole with a 16 mm horn hole), servo travel +-40 deg for elevon 25 deg up / 20 deg down. With ArduPlane
//       MIXING_GAIN 1.0 (v5.20 GA) full elevon throw is now reachable at speed: VLM hinge moment Ch = 0.060 - 0.0128 d
//       - 0.0036 a (per deg, ref q c_e^2 s_e, c_e 65 mm, s_e 251 mm); ES08MA II at 6.0 V (2.0 kg cm) safety factor at
//       full deflection 2.19 @ 26 m/s and 1.36 @ 34 m/s with 1.6:1 (1:1 linkage: 1.37 / 0.98 = servo stall).
//   GA..GF, GI: ArduPlane parameters / radio script, see x40_v5_20_arduplane_baseline.param.
// ============================================================================
// X-40 v5.19 parametric airframe (CG dimple fix on top of rev3)
//   FO. (v5.19) CG dimples decoupled from legacy cg_y=-8.3 (which still drives thrust_tilt so existing
//       printed nacelles remain 100% compatible) and moved to cg_dimple_y=-1.0, r=2.5 mm (SM 8.03%,
//       strictly inside I3_L/I3_R clear of y=2.0 mm seam). Target flight CG: y=0.0 mm (SM 8.22%, +12.8 g
//       nose ballast @ y=+420 mm). Only I3_L and I3_R change if reprinting.
// ============================================================================
// X-40 RC Airframe - v5.18 rev3 (counter-rotating APC 7x5E / 7x5EP props, 4S1P Molicel P50B; see FA..FJ)
// rev3 is rev2 geometry unchanged (all print parts identical to x40_v5_18_rev2_print_parts.zip); only these notes change.
// based on v5.18 rev2 (lateral CG balance: mirrored left rx-pocket ballast bay + cover_rx_L; see EA..EC)
// based on v5.18 (review of v5.17 rev3.1: battery-lead riser groove in C1; build notes for nose leg, servo BEC, props)
// Parametric OpenSCAD source.  Coordinates: X = span (right +),
// Y = forward (nose tip at +516.8), Z = up.  Units: mm.
// ----------------------------------------------------------------------------
// Based on v4.7. Wing, fins, elevons, rudders, spars, magnets and print split unchanged.
// Electronics baseline: integration report rank 1 (Plan C): DJI O4 Air Unit Pro,
// SpeedyBee F405 Wing Mini (ArduPilot target SpeedyBeeF405WING), 2 x 35A no-BEC
// ESC, 4S1P Molicel P42A 21700, SunnySky X2212 + 7x4 folding props, EMAX ES08MA II.
// rev3: 4S1P Molicel P50B 21700 (same 21.55 x 70.15 mm cell, pack_len unchanged), APC 7x5E (left) / 7x5EP (right).
// grok_v1 items: Pi Zero 2 W as companion computer only, on its own 5 V 3 A UBEC
// fed from the battery (not the FC 5 V rail); control / video / RC links separate.
// v5.0 changes:
//   1. Battery bay 46 x 82 x 46 (y 329..411) for a 4S1P 21700 2 x 2 pack (74 mm).
//   2. Nose: O4 Air Unit Pro transmission module in a pocket ahead of the
//      battery (y 411..448, slides in from the battery bay) with bottom inlet /
//      outlet cooling slots; camera module tilted up 15 deg under a 2.5 mm camera
//      blister that is part of the nose hatch cover, conical lens window, printable
//      camera seat; MS4525DO on captive PETG airspeed_tray in airspeed_mount (y 391..413.4, z 32..45), cover stop post; 6 mm pitot tube
//      on the centre line through the nose tip (printed side boom removed).
//   3. Avionics hatch y 220..322: GPS at the rear (114 mm from the VTX), Pi Zero
//      2 W + UBEC at the front. Battery power tunnel to the FC/PDB moved to x = 14,
//      z = -13 (27 mm below the GPS).
//   4. Motor stack 44 mm (X2212 + folding-prop hub): nacelle face y = -399,
//      prop plane stays at -445.
// v5.1 fixes over v5.0:
//   A. Main gear groove & clamp fully inside C3 (x=28..74, outer screw x=70, 7.9 mm to x=80 seam); 3 mm wire splays to x=+-106.5.
//   B. Steerable nose gear moved to y=205 (C2), non-magnetic 3 mm Ti-6Al-4V/316L leg + 3 mm aluminum single arm + 4th EMAX ES08MA II (x=12, y=162, z=14, cover_steer).
//   C. Center signal wiring tunnel shifted to x=-18 (w=12, z=6) for 5 mm clearance to steering arm and 22.8 mm EMI separation from battery power tunnel.
//   D. Pitot bore moved to pitot_y0=452 (4 mm solid wall ahead of VTX) + dedicated vertical silicone-tube slot y=451..459; battery shifted -5 mm to y=365.
//   E. O4 Pro VTX cooling upgraded to 18x6 mm forward ram-air scoop + rear side/upper exhaust + printable 2 mm PETG heat-shield tray.
//   F. Restored 6 mm front locking tongue tab at y=470 on cover_nose (26 m/s peel SF 2.35x -> 10.26x).
// v5.2 corrections to v5.1 (each checked on the rendered mesh):
//   G. Battery bay back at y = 370 (v5.0). v5.1's -5 mm shift closed the battery bay -> VTX pocket opening with a
//      5 mm wall (VTX module could not be installed) and left 2.0 mm between the battery bay and the Pi bay.
//   H. Nose hatch opening extended aft to y = 329 (= battery bay rear wall): a rigid 74 x 43.4 mm 2x2 21700 pack
//      could not be lowered past the 13 mm overhang (v5.0 and v5.1, 2-D configuration-space search).
//   I. Nose cover front tab of v5.1 removed: it was a 20 x 7 x 26 mm block buried 250 mm3 in the nose cap (no
//      receiver slot; cover could not seat). Retention stays with the 4 magnet pairs.
//   J. VTX ducts: v5.1 inlet ran under the pocket into the pitot-tube channel (0.9 mm3 contact with the pocket) and
//      its inner end pointed forward. v5.2 inlet 18 x 4 mm enters the pocket floor at the front (y 442..446) and is
//      inclined 30 deg so its outer opening is ahead of its inner end; 18 x 4 mm outlet straight down at the rear
//      (y 413..417). Heat-shield tray split into two side rails so both openings stay clear under the module.
//   K. Extra magnet pair at y = 335 holds the 13 mm longer rear of the nose cover (3 positions per side: 6 cover + 6 airframe = 12 magnets).
// v5.3 improvements over v5.2:
//   L. FC bay enlarged 40x55x24 -> 50x72x25 mm (y=20..92, z=3.5..28.5, 1.4 mm solid floor above main spar) so Taiwan full-size SpeedyBee F405 Wing (52x32x19) + side servo plugs fit cleanly.
//   M. Top-spine hatch skin bridges restored to >= 4.0 mm everywhere: avionics front 322->319 (bridge 1.0->4.0 mm), steer front 214->210 (bridge 0.0->4.0 mm).
//   N. VTX exhaust moved from bottom-rear high-Cp slot to dual side-upper low-Cp flank ducts (10x6 mm each, total 120 mm2, 5 mm clear of battery bay, ~0.60 g/s, dT +16.7 C at 10 W).
//   O. Zero-interference nose cover front retention via 2.0 mm horizontal carbon dowel pin at (0, 470..476, z=29.0) into 2.4 mm nose socket (>10x peel SF at 26 m/s).
//   P. Cleaned module naming (full_airframe_v5_3) and added motor_stack note for fixed APC 7x4E props.
// v5.4 corrections to v5.3 (each checked on the rendered mesh):
//   Q. Nose cover pin (O) removed with its boss and socket. Engaging the pin needs ~6 mm of forward slide, but the cover
//      has 0.3 mm fore/aft play in its recess (0.5 mm aft = 183 mm3 into the rear ledge) and a tilted entry hits the
//      camera seat (109..154 mm3); the boss also overlapped the camera seat by 11 mm3 when seated. The nose cover is the
//      battery hatch. Retention: 12 magnets at 3 positions per side (peel SF 4.7 at 26 m/s 1 g, 3.3 at 2 g with N35).
//   R. Steering-arm pocket back to y 195..215 (v5.3 y 195..210 limited the 12 mm arm to +-12 deg; now +-38 deg).
//      The pocket top is z 22, far below the top skin (z ~66), so the 4 mm hatch skin bridge (M) is unchanged.
//   S. VTX pocket widened to 37 mm above the tray rims (z -2..10): module side gaps 0.75 -> 1.75 mm feed the flank
//      ducts (N). Below z -2 the pocket stays 35 mm so the tray still locates the module.
//   U. Nose cover lift-off relief: since v5.0 the cover front lip (y 470..472.2) sat under a skin overhang on the steep
//      nose (lifting 0.5..2 mm = 3.2 mm3 interference; no aft, forward or hinge path was clear). The part of the lip
//      that lies under the overhang (within 6 mm of vertical lift) is trimmed off the cover, hidden under the skin, so the
//      battery hatch lifts straight up and the outer skin stays closed.
//   T. v5.2 rear-bottom outlet (y 413..417, 18 x 4 mm) restored in parallel with the flank ducts: the 24 mm channel
//      under the module had become a dead end into the battery bay, and the flank exits sit on the swept leading edge.
// v5.5 improvements over v5.4:
//   V. Fixed VTX flank exhaust duct angle sign (v5.3/v5.4 rotate([0, s*12, 0]) sloped downward into the swept LE stagnation line).
//      Replaced with smooth 3-segment d=6.5 mm ducts staying low under the hatch ledge then rising to the upper-leeward suction
//      surface at (x=+-35.7, y=389.7, z=18.8; u=0.018, 4.6 mm inboard of LE, 3.7 mm clear of battery bay, 2.1 mm clear of ledge).
//   W. Localized 37 mm VTX pocket widening to y=411..440 (front-upper corner wall 1.87 -> 4.27 mm) and shifted rear-bottom outlet
//      2 mm forward to y=415..419 (wall to battery bay doubled 2.0 -> 4.0 mm, still 23 mm behind front inlet).
//   X. Shifted nose_pivot 3 mm aft (y=205 -> 202, steering pocket y=192..212) so 3 mm aluminum arm hub & hex key have 8.0 mm
//      radial clearance to steer hatch front edge (y=210) while keeping +-38.7 deg sweep and 8.0 mm clearance to GPS bay.
//   Y. Replaced 31-iteration cover_nose overhang loop with lightweight skin-only vertical projection extrusion (fast, smooth trim),
//      cleaned stale v5.0 castering nose-gear comment, and specified N52 5x1.5 mm nose magnets (SF 7.00 at 26 m/s 1g).
//   Z. ArduPilot v5.5 baseline: conservative SERVO6_MIN/MAX=1300/1700 (+-18..24 deg initial throw, prevents +-38.7 deg pocket stall)
//      plus official ArduPilot steering damping defaults (STEER2SRV_I=0.1, STEER2SRV_D=0.02, STEER2SRV_MINSPD=1.0).
// v5.6 corrections to v5.5 (rendered mesh + OpenFOAM RANS checked):
//   AA. Flank ducts of V removed. Their d=6.5 mm tubes broke the outer skin from (27.8, 417.3, 5.5): a 36 mm slot along
//       the nose flank (235 mm2 per side, skin < 0.8 mm), mostly on the windward band (CFD Cp +0.01 at 12 m/s,
//       +0.12 at 26 m/s, where it took air in). Nose flank skin is closed again.
//   AB. VTX exhaust now rises through a 20 x 14 mm vent (y 418..432, z 9.5..25.5) from the pocket ceiling into the nose
//       bay and leaves through 4 louvres 20 x 2.5 mm (200 mm2) in cover_nose at y 413..431, where CFD gives Cp -0.34
//       (12 m/s) and -0.21 (26 m/s). The v5.5 rear-bottom outlet (y 415..419) stays; inlet and outlet both feed it.
//   AC. cover_nose lip trim back to the v5.4 swept lift-off cut (9 mm3): v5.5's projection cut removed 445 mm3 and opened
//       ~230 mm2 of nose skin at the stagnation point (Cp +0.52), which pressurises the nose bay under the cover.
// v5.7 corrections to v5.6 (OpenSCAD + manifold3d real-mesh verified):
//   AD. Single-pass VTX cooling + PETG exhaust chimney (vtx_plenum_baffle): removed v5.6 rear-bottom slot (y 415..419) that
//       short-circuited 43% of cooling air directly under the top vent; widened 30 deg forward ram-air inlet from 18x4 (72 mm2)
//       to 22x5 mm (110 mm2, fits inside 24 mm tray gap); shifted 20x14 mm top vent 2 mm aft to y 416..430 (5.0 mm wall to battery,
//       7.5 mm to coax); added printable PETG vtx_plenum_baffle (y 412..433, z 25..53.5, 3 mm EVA foam top seal to cover_nose)
//       to isolate hot VTX exhaust directly into the 4 cover louvres and reduce reliance on full-perimeter cover taping.
//   AE. Dedicated MS4525DO airspeed sensor tray (airspeed_tray, PETG): resolves v5.6 floor conflict where the 20x14 mm vent
//       punched through the old y 415..437 sensor zone. Slides vertically into rear rails on vtx_plenum_baffle at y 390..411.5,
//       z 32..34 (20x20 mm Matek ASPD-4525 / Holybro MS4525DO, 15 mm M2.5 holes), >=2.5 mm above battery, >=4.5 mm below cover_nose.
//   AF. 40 deg aft-facing louvres on cover_nose: 4 x (20 x 2.4 mm normal = 192 mm2) at y 413..431 tilted +40 deg about X so
//       exhaust exits aft with freestream while blocking direct rain/grass ingress (min LW-PLA rib thickness 2.20 mm).
//   AG. ArduPilot 4.7 params: added AIRSPEED_STALL=11.0 (prevents 25 deg bank lock at 14 m/s), SCALING_SPEED=16, TRIM_THROTTLE=35;
//       unified louvre CFD Cp notation to -0.32 / -0.16 (12 / 26 m/s).
// v5.8 corrections to v5.7 (rendered mesh, OpenFOAM pressures + flow network checked):
//   AH. v5.6 rear-bottom intake (y 415..419, 18 x 4 mm) restored next to the v5.7 22 x 5 mm front inlet. With the
//       louvres both openings take air in: 0.865 g/s at 12 m/s (v5.7 0.70, v5.6 0.76), 0.59 g/s through the front inlet.
//   AI. vtx_plenum_baffle (chimney) removed: its top stayed 3.1..6.0 mm below the cover (3 mm foam did not touch), 34 % of
//       the louvre inlet area lay outside it, and the pocket also reaches the nose bay through the battery-bay front gap,
//       so it changed the flow by < 2 %. The airspeed_tray rails move to a 0.7 g PETG airspeed_mount (y 409.6..414).
//   AJ. nose_overhang() back on the full airframe (v5.6 trim, 9 mm3) inside render(): v5.7's skin-only version cut
//       114.5 mm3 off the cover front and opened 70 mm2 of nose skin.
//   AK. airspeed_tray lips 20.5 mm apart (v5.7: 19.0 mm, narrower than the 20 mm MS4525DO board). The tongue sits in a
//       closed rail slot: remove the tray by sliding it 2.5 mm aft, then lifting.
// v5.9 corrections to v5.8 (rendered mesh checks; the airframe, vent, louvres and outer mold are unchanged):
//   AL. airspeed_mount: glue footprint 44.8 -> 155 mm2 (U-foot: front strip y 411.2..413.6 + wings x +-10.5..13.5 beside the vent),
//       rails widened to x +-8.3..12.2 and filled down to the floor so a 2.2 mm outer rail wall remains with the deeper slot.
//   AM. tray retention: v5.8 rail ledges were 0.40 mm (0.10 mm with the 0.3 mm side play) and the tray pivoted freely
//       -5..+10 deg in the slot. Now: 1.5 mm ledges (>= 1.3 mm with side play), 0.2 mm clearance top/bottom/side,
//       tongue 2.4 mm long over the full rail depth; a 3 mm EVA pad under the tray rear rests on the pack.
//   AN. nose_tray_stop: a post on the cover_nose underside sits 0.4 mm behind the tray (x 6..10.2, y 387.6..390.6, down to z 32.5).
//       With the cover on, the tray cannot slide the 2.2 mm it needs to leave the rails. Cover off: slide 2.5 mm aft, lift.
//   AO. 13 mm wide notch in the mount back plate above z 33.8 for forward-facing pressure ports and tubes.
//   Option checked and rejected: MS4525DO in the avionics bay. No tube path from the pitot slot (y 451..459) to y 319 keeps
//       >= 2.2 mm walls: the nose is 22..27 mm half-width at y 430..445 beside the 18.5 mm VTX pocket, and a path over the
//       pack crosses the battery drop opening.
// v5.10 corrections to v5.9 (rendered mesh, flow network and mass checks):
//   AP. Pitot-tube passage: the camera_seat (y 448.5..466.4, z 25..34) covered the whole top of the v5.1 tube slot (352 mm3
//       overlap), so the tubes had no way into the nose bay. The slot is widened to 11 mm (x +-5.5) and joined to the coax
//       riser by a passage x +-6.5, y 437.5..459, z 13..25.6 (3 mm roof over the VTX pocket). Tubes and coax leave through
//       the 13 x 11 mm floor opening behind the camera seat (y 437.5..448.5).
//   AQ. Battery fixed at y = 370 (4 mm front and rear gaps) by two glued PETG spacers. At y 366 the pack closed both
//       tunnel mouths in the rear wall; at y 374 it closed the VTX pocket opening.
//   AR. battery_spacer_front (y 407.2..411, plate z 22..29.5 + side legs) closes the front gap top and both side slots, so warm VTX-pocket air no
//       longer rises directly under the MS4525DO. A 4 x 2.8 mm groove at x 12.5..16.5 passes the VTX cable (seal with foam).
//   AS. ArduPilot: airspeed mismatch protection enabled (ARSPD_OPTIONS, ARSPD_WIND_MAX/WARN, AHRS_WIND_MAX).
// v5.11 corrections to v5.10 (airframe, covers, mount, tray and front spacer unchanged):
//   AT. battery_spacer_rear thickness = 77.8 - pack_len (0.4 mm total play): measure the finished pack and print the
//       matching spacer (74.0 / 74.5 / 75.0 / 75.5 mm -> 3.8 / 3.3 / 2.8 / 2.3 mm). The rear gap that carries the
//       battery leads and signal wires equals this thickness; pack_len > 75.5 mm leaves less than 2.3 mm.
//   AU. Pitot tubes: path re-laid with R 24 mm arcs (v5.10: R 10) and checked clear of every part for 4.0 / 4.5 / 4.8 mm OD.
// v5.12 changes over v5.11:
//   AV. O4 Pro antenna side ports (both sides): stepped rectangular port through the VTX pocket side wall at y 416..426,
//       inner part 10 x 7 mm (z 0..7) from the pocket (x 18.5) to x 27.0, counterbore 12 x 9 mm from x 27.0 to the skin.
//   AW. antenna_clip_R / _L (PETG): flush plug for the port (0.15 mm clearance, seats on the counterbore step), with a
//       side-entry cable slot (ant_coax_d - 0.1 wide, ant_coax_d + 0.1 bore) so an antenna is changed without threading
//       its connector through a hole, 4 crush ribs (0.15 mm press fit) and a 3 x 1 mm pry notch at the bottom edge.
//   AX. battery_spacer_front cable groove moved to x -16.5..-12.5 (left), in line with the signal tunnel (x -24..-12).
// v5.13 changes over v5.12 (right side only; the left M2 / fin are now printed from M2_L / fin_L, not mirrored):
//   AY. ELRS receiver (RadioMaster RP3-H, 28 x 24 x 8) pocket in M2_R outboard of the right fin root:
//       x 330..376, y -252..-226, z 4..14 (receiver x 331..359, coax slack coil x 360..375), top hatch "rx"
//       (opening 46 x 26 from z 14, 7 / 3 mm ledge, 4 magnets), part cover_rx.
//   AZ. ANT1 (vertical): open groove in the right fin outboard face along the fin span axis (8 deg cant),
//       element centre h 70 / y -335.5 (z 44.6..110), straight round-bottom groove 3.8 mm wide (element <= 3.2 x 66 mm, axis >= 2.0 mm below the face),
//       T-junction pocket 10 x 7 x 4.6 mm; coax groove 1.8 wide x 1.9 deep (1.13 or 1.37 mm coax) runs forward to the 30 % chord line, down it
//       to the fin root, then a 3.2 mm closed channel (connector passes) into the pocket. Tape over the open grooves.
//   BA. ANT2 (horizontal, spanwise): open groove in the wing top surface at y -275, x 337..403 (junction x 370),
//       coax groove forward into the pocket (3.6 mm deep under the aft ledge).
//   BB. CRSF wire channel d 5 from the pocket front wall (x 340) into the right elevon servo tunnel
//       (tunnel -> rudder servo bay -> centre tunnel -> FC bay).
//   BC. Part selectors M2_L and fin_L (left parts without the receiver features).
// v5.14 changes over v5.13 (real-mesh verified assembly & RF/EMI fixes):
//   BD. rx_pocket layout reversed: RP3-H sits outboard (x 347..375, y -251..-227), inboard x 330..346 is dedicated
//       wiring/plug bay so ANT1 (x 338, y -252), ANT2 (x 343, y -252), and CRSF (x 338, y -226) never collide with the RX case.
//   BE. ANT1 closed curved Ø3.2 mm hole (53.5 deg elbow) replaced by an open wing-top coax groove (1.8 mm wide) from
//       fin root (319.1, -279.4) to (338, -251) diving 4.0 mm under cover_rx rear ledge: zero IPEX1 threading, -1.3 mm shorter coax.
//   BF. CRSF channel enlarged from d 5.0 to d 6.8 mm (at x 338) so a 6.0 mm JST-GH 4-pin plug passes without de-pinning.
//   BG. rudder_cuts root relief extended aft (+12 mm vs +4 mm) to eliminate the 0.0055 mm3 trailing-edge sliver on fin_R/fin_L.
// v5.15 changes over v5.14:
//   CA. rx_pocket lengthened outboard 376 -> 382 (52 x 26 x 10). RP3-H stays at x 347..375; x 375..382 (7 mm) is free
//       for antenna leads that leave the receiver case on its outboard end (exit side not published by RadioMaster).
//       Hatch "rx" 52 x 26 (centre x 356), ledge x 323..389, outboard magnets moved to x 385.5.
//       Wall from the pocket front to the right elevon servo tunnel at x 382: 3.9 mm.
//   CB. Notes only (no geometry): the JST-GH 4-pin housing is 6.25 x 4.15 mm (diagonal 7.50 mm), larger than the
//       6.8 mm CRSF channel and the 7.0 mm elevon servo tunnel: keep the GH plug at the receiver end and pull the bare
//       end of the cable to the FC. The 6.8 mm channel stays (more room for the cable, walls >= 6.4 mm).
// v5.18 changes over v5.17 rev3.1 (mesh, VLM, propulsion and wiring checks in x40_v5_18_verification.json):
//   DA. Battery-lead riser groove in the battery-bay rear wall (C1): x 8..20, y 325..329, z -15..29.5, open to the bay and
//       merged with the power-tunnel mouth (x 14, z -10). v5.10 puts the XT60 on top of the pack (y 340..372); its two
//       12 AWG silicone leads (OD 4.0-4.3 mm) had to pass the rear gap, which is 3.8 mm with a 74.0 mm pack and 2.3 mm
//       with a 75.5 mm pack. Groove + gap now give 7.8 / 6.3 mm x 12 mm. Wall to the Pi bay 6.0 mm. C1 only.
//   DH. Nose leg: Ti-6Al-4V only. 4 g nose-first landing with 0.4 drag factor gives 1.67 N m at the skin exit of the 3 mm
//       leg (631 MPa): Ti-6Al-4V yield ~880 MPa (SF 1.39); 316L bends (annealed SF 0.32, cold-drawn SF 0.71) - removed.
//   DI. Props: prop plane must sit at y = -445 +/- 2 mm (21.6 mm behind the trailing edge at x = +-80). Measure the
//       motor + prop adapter + hub stack and set motor_stack before printing I4 (44 = folding hub; ~36 = APC 7x4E).
//       Only APC 7x4E (tractor) is sold in Taiwan: mount both lettering-forward and run both motors CCW seen from the front.
//       rev3 replaces this with FA (counter-rotating APC 7x5E / 7x5EP).
//   EA. (rev2) Lateral CG: the v5.18 mass model has CG x = +2.37 mm (right). Unmirrored items: ELRS RP3-H 5 g at x 345.5,
//       rx pocket walls/ledge/cover/magnets (right only), aft-spar splice 1.2 g at x +450, CRSF cable 2.5 g, steering servo
//       12 g at x 12, steering arm and cover_steer. rev2 mirrors the rx pocket, hatch ledge, 4 magnet pairs and cover
//       (cover_rx_L) on the left wing (x -382..-330, y -252..-226, z 4..14) and uses it as a ballast bay.
//   EB. (rev2) Ballast: 7.6 g steel/lead adhesive weight in the left bay, centred at x -361 (mirror of the RP3-H centre),
//       z 4..10. Trim the exact amount on the finished airframe with the lateral balance check in the rev2 notes.
//   EC. (rev2) Parts changed: M2_L (ballast bay + hatch ledge + magnet pockets), new cover_rx_L. All other parts unchanged.
//   FA. (rev3) Props: left APC 7x5E (CCW seen from the front), right APC 7x5EP (CW seen from the front); both mounted
//       lettering-forward (toward the nose) like v5.18 DI. Same diameter, hub (0.50 x 0.33 in) and mass (7.93 g) as the
//       7x4E: prop_plane_y, motor_stack (~36 mm fixed-prop adapter) and all clearances unchanged. Right motor reversed by
//       DShot (SERVO_BLH_RVMASK 8, SERVO_DSHOT_ESC 1); both ESC / motor harnesses wired identically. Top blades move
//       inboard, descending blades inboard: at high AoA the thrust centre shifts inboard on both sides.
//   FB. (rev3) Battery: 4S1P Molicel P50B (60 A continuous, 71 g max per cell, 308 g pack in the mass model); battery bay,
//       spacers and pack_len unchanged. Spot-welded nickel strip only (no soldering on cells).
//   FJ. (rev3) Mass: AUW 1493.1 g (+8.0 g), CG y -3.60 mm (rev2 -5.62), x 0.00 with the same 7.63 g ballast; SM 7.5 %.
//   FI. (rev3) Prop nuts on this pusher layout: the nut is on the aft end. Left prop turns clockwise seen from the nut,
//       so a right-hand-thread nut is driven toward loosening (start-up and drag torque); the right prop turns
//       counter-clockwise seen from the nut (tightening). Left motor: nylon-insert lock nut or left-hand-thread adapter,
//       paint witness mark on both nuts, checked before every flight. (v5.18 with both props CCW had both nuts loosening.)
//   FC..FH. (rev3) Throttle limits, TRIM_THROTTLE, MANUAL limit (RC3_MAX), overspeed alert, altitude fence, one motor out: see
//       x40_v5_18_rev3_arduplane_baseline.param and the rev3 notes.
//   DJ. Servo BEC jumper 6.0 V (ES08MA II 2.0 kg cm): VLM inviscid hinge moment at 26 m/s, -25 deg elevon = 1.82 kg cm;
//       use a servo arm no longer than the control-horn arm.
//   5. Tricycle landing gear, removable: 3 mm music-wire mains in L-grooves
//      under flush clamps (3 x M3 heat-set inserts each) at y = -46, wheel
//      55 mm at x = +-106.5; steerable 3 mm Ti-6Al-4V/316L nose leg in 4 mm brass
//      tube at (0, 202) with 15 mm trail, 45 mm wheel, 4th EMAX ES08MA II servo.
//      Static attitude 4 deg nose-up. Ventral skids kept as tail bumpers.
// ============================================================================


/* [Build Selection] */
// "all" (print-ready assembly), "outer" (aero outer mold), "main_body",
// center parts "C1".."C5", right-side parts "I1_R".."I4_R", "M1_R", "M2_R",
// "T1_R", "T2_R", "elevon_in_R", "elevon_out_R", "elevon_horn_in", "elevon_horn_out", "rod_guide_in", "rod_guide_out", "fin_R", "rudder_R",
// covers "cover_nose", "cover_avionics", "cover_fc", "cover_esc_R",
// "cover_servo", "cover_elevon_servo_R", "cover_elevon_servo2_R", "cover_steer", "vtx_heat_shield_tray", "airspeed_mount", "airspeed_tray", "motor_mount".  Mirror *_R parts (X = -1) for left.
part = "all";
include_bays    = true;  // bays, hatches, tunnels, spar channels, CG dimples
show_elevon_gap = true;  // 3-sided elevon gap + LE bevel
show_rudder_gap = true;  // rudder hinge gap + root relief


/* [Airfoil & Twist] */
camber_max     = 0.015;
reflex_xr      = 0.76;
droop_max      = 0.025;   // v5.22 JK: drooped leading edge of the outer wing (x chord), over the front droop_u of the chord
droop_u        = 0.20;
droop_x0       = 200;     // ramp start / end (mm from the centre line)
droop_x1       = 280;
root_incidence = 0.0;
washout_deg    = 4.5;    // v5.22 JH: 2.8 -> 4.5
twist_start_x  = 160;
n_af           = 40;


/* [Elevons] */
elevon_hinge_y = -295;   // 65 mm elevon chord
elevon_x_in    = 341;
elevon_x_out   = 664;    // v5.27 PA: 592 -> 664
elevon_x_mid   = 494;    // v5.27 PA: 460 -> 494. v5.22 JA: split; gap elevon_gap wide centred here. Inner panel x 341..494, outer panel x 494..664
elevon_gap     = 1.5;
elevon_up_max  = 30;   // v5.22: endpoints SERVO1/2/7/8 = 24 up / 12 down;     // bevel sized for this swing; v5.20 GA: ArduPlane SERVO1/2 endpoints = 25 deg up / 20 deg down (MIXING_GAIN 1.0)
elevon_dn_max  = 17;     // v5.22 JA: endpoint 12 down, mechanical stops on the push rod at 25.5 up / 13.4 down
bevel_margin   = 3;      // deg


/* [Propulsion] */
nacelle_x      = 120;
prop_plane_y   = -445;
prop_hub_z     = 52;
prop_diam      = 178;    // APC 7x5E / 7x5EP
cg_y           = -8.3;   // maiden CG (8.0% static margin)
cg_z           = 17.2;   // v4.4 mass model gives 16.9 at maiden CG (0.005 N m at full thrust)
nacelle_front_y = 15;
nacelle_r_front = 34;
nacelle_r_rear  = 22;      // v5.26 NB: 29 -> 22 behind the smaller motor
motor_wire_d    = 10;      // v5.25 MC: three 16 AWG silicone wires per side (OD 3.0) need room and air; v5.24: 8 mm, and the wires were missing in the mass table
motor_stack     = 30.5;   // v5.26 NB: nacelle face to prop plane less firewall_t: flange 3 + posts 4.5 + plate 2.5 + motor 18.1 + half the APC hub 4.4 mm. MEASURE motor base to the middle of the blades (22.5) and change motor_post if it differs
motor_bolt_a    = 16;     // v4.5: cross-mount hole spacing (check against your motor)
motor_bolt_b    = 16;     // v5.26 NB: 16 x 16 cross (2306)
motor_bolt_d    = 4.2;    // v4.6: M3 brass heat-set insert pocket (set 2.6 for direct M3 tap into PETG)
motor_mount_od  = 22; motor_mount_id = 18.4; motor_mount_l = 24; motor_mount_fl = 3; motor_post = 4.5; motor_plate_t = 2.5; motor_ear_r = 17.6;   // v5.26 NB: spigot bonded 24 mm deep, 3 mm flange with four ears; motor_plate carries the motor and comes off with four M3 screws outside the motor can
firewall_t      = 2.0;    // v4.7: PETG/G10 firewall plate on the nacelle face (face moved forward by firewall_t)
motor_center_d  = 9.6;     // v5.25 MC: 8 -> 9.6


/* [Fins - Option C] */
fin_x       = 315;
fin_y_le    = -205;
fin_z0      = 8;
fin_height  = 205;
fin_cant    = 0;       // v5.26 NA: 8 -> 0 deg: 20 % more yaw stability, more rudder yaw, 7 % less dihedral effect (vortex lattice)
fin_c_root  = 230;
fin_c_tip   = 105;
fin_le_sweep_dy = 160.0;
rudder_frac = 0.35;
rudder_gap  = 1.5;       // swing-tested: no contact to +-30 deg


/* [Ventral skids] */
skid_x = 120;
skid_thk = 6;


/* [Bays] */
batt_y = 334.5;  batt_w = 46; batt_l = 153; batt_h = 44.5; batt_z = 7.25;   // v5.26 ND: bay y 258..411 (v5.25: 329..411). The pack goes in through the nose hatch and slides aft: 10 mm of battery = 1.9 mm of CG. No lead needed
vtx_y = 429.5; vtx_w = 35;  vtx_l = 37;  vtx_z0 = -9;  vtx_h = 19;      // v5.0: O4 Pro transmission module 33.5x33.5x13, slides in from the battery bay
cam_c = [0, 454, 43];  cam_tilt = 15;  cam_dim = [20, 25.6, 23.3];   // v5.0: O4 Pro camera module (W, L along lens axis, H)
// v5.23 KA/KB: one nose for both video systems. Only the printed inserts differ: camera_seat, VTX tray, antenna stalks / blank plug.
cam_dji = [20, 25.55, 23.3];        // DJI O4 Pro camera (W, L along the lens axis, H)
cam_hdz = [19, 24, 19];             // HDZero Micro V3 camera (W, L, H)
vtx_hdz = [28, 32, 5];              // v5.26 NG: HDZero Race V3 transmitter, 5.5 g (W, L, H); v5.25: Freestyle V2 29 x 30 x 14
hdz_rail = 5.5;                     // the board sits in the middle of the pocket, air above and below
cam_proud = 1.5;                    // lens front stands this far outside the shell, so the shell does not cut the picture corners (v5.22: 2.9 mm inside, 20 .. 24 % of the picture blocked at 155 deg)
lens_bore = 18.5;                   // hole for the lens barrel: MEASURE the barrel (needs barrel diameter + 0.5 mm or more; barrel length 4.4 mm or more)
function cam_fwd(L) = cam_dim[1]/2 + cover_t + 0.4 + cam_proud - L/2;   // camera centre ahead of cam_c along the lens axis
hdz_coax_d = 1.37;                  // coax of the HDZero antenna (measure)
pitot_d = 6.2;  pitot_y0 = 452;  // v5.1: 4 mm solid wall ahead of VTX pocket (y=411..448)                                       // v5.0: 6 mm pitot tube on the centre line, z = 0
ant_coax_d = 1.13;   // v5.12 AW: antenna coax outer diameter (measure the antenna; slot = d - 0.1, bore = d + 0.1)
pack_len = 74.0;   // v5.11 AT: measured length (y) of the finished 2 x 2 21700 pack, mm
/* [Battery bay, v5.29] */
bay_ceiling = 32.0;                      // RB: roof of the bay under the skin bridge at y 319 .. 329 (v5.28: 29.5, only 0.4 mm above the pack)
lead_x0 = -28.5; lead_y0 = 246; lead_y1 = 414; lead_z0 = 1; lead_z1 = 11;     // RA: channel in the left wall for the leads of the video transmitter and the airspeed sensor
bar_y = 355; bar_w = 20; bar_t = 2.4; bar_z = 31.2;                          // RC: battery_bar across the bay, under side at bar_z; the pack ends at z 29.15, 3 mm EVA in between (squeezed to 2)
bar_tab = 12; bar_e = 3.0; bar_slide = 13;   // two end tabs 12 mm wide reach 3 mm behind the bay walls; the bar goes straight down 13 mm further aft and slides forward under the roof of the rails
/* [Landing gear] */
gear_wire_d   = 4.0;     // v5.32 TA: 4.0 mm SWP-B, one coil per side, stays straight up to 118 N on one wheel; in a harder landing the wire bends first and is changed (v5.31: 4.5 mm, 168 N, 17 g more).  Older: // v5.27 PB: 4.5 mm SWP-B with one coil per side again (limit 168 N on one wheel, v5.26 4.0 mm without a coil 113 N); contact 8 mm lower. // v5.26 NC: 4.0 mm SWP-B without a coil at 1.6 kg: 1100 MPa at 2.0 m/s on one wheel, 91 N (v5.25: 975 MPa, 107 N), 42 g instead of 73 g // v5.25 MB: 4.5 mm SWP-B (v5.24: 4.0): elastic up to 2.0 m/s on one wheel instead of 1.8, 20 % less travel at the same sink rate = more propeller clearance
gear_y_main   = -53.0;     // v5.27 PB: main wheel plane, 45 mm behind the CG (v5.26: -46)
gear_slot_y   = -48.0;     // plane of the centre run (the coils walk 5 mm aft to the wheel plane)
gear_run_z    = -10;     // centre run of the wire, straight from side to side inside the belly slot
gear_xr       = 90;      // the wire bends down here and leaves the belly
gear_bend_r   = 7;       // bend radius (wire centre line)
gear_coil_n   = 1.1; gear_coil_d = 24.0; gear_coil_z = -44;   // wound on the same 20 mm mandrel.  v5.27 PB (as v5.25): one coil below the belly, axis fore-aft, wound so that the landing load closes it
gear_xw       = 160;     // wheel centre (v5.23: 112): wider track, softer leg, does not tip over when one motor stops on the ground
gear_rib_p    = 1.2;     // rib plate in the C3 / I3 joint
gear_rib_t    = 1.8;     // v5.31 SA: wall of the wire saddle (v5.30: 1.2)
gear_rib_b    = 1.2;     // belly plate, flush with the skin
gear_cap_t    = 2.0;     // v5.31 SB: gear_strap, one piece from side to side in place of the two caps, stands 2 mm proud of the belly
gear_strap_w  = 17.7;    // width between the two screwed ends
gear_tongue_x = 135;     // v5.31 SA: the belly plate of gear_rib runs out to here under the inner wing
strip_t = 1.0; strip_w = 10.4; strip_x0 = 94.6; strip_x1 = 345.5;     // v5.31 SB / SC: two pultruded carbon strips 1 x 5 mm side by side
gear_rib_c    = 0.15;    // glue gap
gear_cap_screws = [[72.5, gear_slot_y - 7.9], [72.5, gear_slot_y + 7.9]];
steer_z = 26.1;   // v5.28 QD: middle of the steering arm
nose_pivot    = [0, 202];  // v5.5 X: shifted 3 mm aft for 8.0 mm hub/wrench drop-in access through steer hatch (y=148..210)
steer_servo_pos = [0, 165, 14];   // v5.28 QD: 12 -> 0, both arms point to the right, straight rod
// // v5.17 rev3: shifted +3 mm forward so 32 mm ES08MA II ears (y=149..181) clear steer hatch rear wall (y=148)
nose_tube_d   = 5.2;     // v5.25 MD: brass tube 5 x 0.45 for the 4 mm Ti leg (v5.24: 4 x 0.45 for 3 mm; the 3 mm leg bends at 70 N with 0.3 drag)
nose_boss     = 9;       // PETG block 9 x 9 mm for the brass tube
// nose_spring_l = 44;      // v5.25 MD: installed length of the compression spring (OD 9, wire 1.4, 5 N/mm, free length about 47): leg travel 18 .. 20 mm
main_wheel_d = 55; nose_wheel_d = 45; nose_trail = 8;   // v5.27 PC: contact 8 mm behind the steering axis at rest, 33 mm with the arm all the way up
/* [Belly vents, v5.24 LD]  x, y, width x, length y, floor of the bay above */
vent_fc  = [-18.5,  64,   12, 24,  3.6];   // FC bay: static reference of the barometer + cooling. The belly pressure is within 0.03 q of the free stream; the covers sit at -0.2 .. -0.4 q
pi_y = -76.5;   // v5.27 PD: centre of the Pi bay
vent_pi = [27, pi_y, 12, 20];      // air inlet from the belly (x, y, w, l), outlet: two slots in cover_pi
cam_down = [0, pi_y, 26, 25.5, -17];   // pocket for a downward camera (Pi Camera Module 25 x 24 x 9..11.5): x, y, w, l, top. Without a camera close it with tape
gps_pos  = [0, -245, 5.0];   // v5.26 NE: x, y, floor z of the pocket for the 25 x 25 x 8 mm GPS / compass (v5.25: y 236, next to the battery leads)
lidar_pos = [0, 128]; lidar_l = 43; lidar_w = 16; lidar_top = -20;   // v5.24 LE: Benewake TFmini-S (42 x 15 x 16 mm, 5 g). Without the sensor close the pocket with tape
vent_esc = [120, 122,   14,  8, 14.1];   // ESC bays: air in at the belly, out through the two rear slots of cover_esc
static_attitude = -1.5;   // v5.27 PC: 1.5 -> -1.5: the wing carries less right after the touch-down, so the aircraft stays down
//   // v5.21 HI: deg nose-up on the ground (v5.20: 4)
z_main_contact = -138;   // v5.27 PB: -130 -> -138: 8 mm more propeller clearance and room for 45 mm of nose wheel travel
//   // v5.17 rev3: +10 mm leg height -> prop strike 13.12 deg, 36.8 mm clearance at 8 deg rotation
RS_BL = 19.9; RS_EL = 28.5; RS_W = 8.4; RS_LB = 31.2;        // EMAX ES9052MD (or any 5 g servo up to 20 x 8.4 mm)
RS_X = 312.35; RS_Y = -268; RS_Z = 9; RS_SY = -263; RS_ARM = 10; RS_ROD = 300.5;   // ear plane, case centre, shaft height, shaft y, arm length, plane of the push rod
RB_X0 = 297.0; RB_X1 = 327.5; RB_Y0 = -283.75; RB_Y1 = -252.25; RB_TOP = 14.9;
eservo_x = 410; eservo2_x = 525;   // v5.22 JA: inner / outer elevon servo (horn plane = servo x + 13)
eservo_y = -227.45; eservo_w = 32; eservo_l = 35.1; eservo_h = 21.3; eservo_z = 3.7; eservo_top = 16.3; eservo_shaft_z = 9;   // v5.28 QB: bay y -245 .. -209.9, z up to 16.3 for the PETG cradle; the shaft is 9 mm above the datum (v5.27: 6.55), so arm and cover no longer touch
//   // v5.22 JB: bay top z 12.4 (v5.21 8.0): 12.4 mm clear above the 2.5 mm cover for the 11.5 mm wide servo
//    // v4.5: 9 g servo on its side, shaft outboard
eservo_shaft_y = -233;   // horn slot centre in bottom cover
rudder_tube_d = 3.2;      // Bowden outer tube OD
rudder_tube_bore = 3.8;   // v4.7: channel bore (0.3 mm radial clearance on the curve)
main_spar_d = 6.4;  aft_spar_d = 5.4;   // v5.28 QH: 0.2 mm glue gap all round (v5.27: 0.1)
//   // v5.26 NF: CF tubes 6 x 4 and 5 x 3 mm (v5.25: 8 x 6 and 6 x 4)
main_spar_len = 463;  aft_spar_len = 1203;  aft_spar_z = 1;   // v5.28 QH: channels 3 mm longer than the tubes (460 and 1200 mm)
//  aft_spar_z = 1;   // v5.27 PA: 1100 -> 1200 (x +-600)
//   // v4.6: aft spar extended 980 -> 1100 mm (x=+-550) across M/T wingtip seam x=500
rudder_servo_y = -120; // v4.6: shifted 5 mm forward so rear magnet clears C3/C4 split at y=-142
nose_ballast_w = 3.0; nose_ballast_l = 19.0; nose_ballast_h = 17.5;   // v5.20 GG: lead slab (11.2 g each at full size, trim to the grams that x40_v5_22_mass_cg.py asks for), reference only
nose_ballast_xc = 8.1; nose_ballast_yc = 435.0; nose_ballast_z0 = 25.05;  // v5.20 GG: on the C1 nose-hatch floor beside the riser
cg_dimple_x = 95;   cg_dimple_y = -8.0;  cg_dimple_z = -27.2;  cg_dimple_r = 2.5; // v5.27: balance on these marks, y -13 .. -2 was flown in simulation (static margin 8.4 % at the mark)


/* [Hatch covers] */
cover_t     = 2.5;   // v4.6: 2.5 mm cover leaves 0.9 mm outer skin over 1.6 mm deep 5x1.5 mm magnet pockets
// ledge widths are set per hatch in HATCHES (3 mm; 7 mm on the sides that carry 5x1.5 mm magnets)
magnet_d    = 5.2;   // v4.6: 5 x 1.5 mm N35/N52 disc magnets, pocket diameter
magnet_t    = 1.6;   // pocket depth (airframe ledge and cover underside)
cover_clear = 0.3;   // clearance per side


// ---------------------------------------------------------------------------
// Planform stations: [x, LE_y, LE_z, chord, t/c]
ST = [
[0, 516.8, 0.00, 917.2, 0.1147],
[40, 390.8, 0.00, 809.2, 0.1119],
[80, 282.5, 0.00, 710.0, 0.1091],
[120, 209.2, 0.00, 630.0, 0.1070],
[160, 140.5, 0.04, 554.1, 0.1046],
[200, 104.7, 0.35, 506.7, 0.1038],
[240, 68.9, 0.65, 459.3, 0.1029],
[280, 33.1, 0.96, 412.0, 0.1050],
[320, -2.6, 1.27, 364.6, 0.1095],
[345, -25.0, 1.50, 335.0, 0.1125],
[370, -35.1, 1.16, 324.9, 0.1150],
[400, -47.1, 0.76, 312.8, 0.1150],
[430, -59.2, 0.35, 300.7, 0.1150],
[460, -71.3, -0.06, 288.7, 0.1150],
[490, -83.4, -0.46, 276.6, 0.1150],
[520, -95.5, -0.87, 264.5, 0.1150],
[550, -107.6, -1.28, 252.4, 0.1150],
[580, -119.6, -1.68, 240.3, 0.1150],
[610, -131.7, -2.09, 228.2, 0.1150],
[640, -143.8, -2.49, 216.1, 0.1150],
[670, -155.9, -2.90, 204.0, 0.1150],
[680, -159.9, -3.04, 200.0, 0.1150]
];
X_TIP = 680;     // v5.27 PA: 608 -> 680, tip chord 166 -> 200: S 0.527 -> 0.574 m2, span 1.216 -> 1.360 m. x 0 .. 345 is unchanged (same twist too)


// ---------------------------------------------------------------------------
function naca_t(u, t) = 5*t*(0.2969*sqrt(u) - 0.1260*u - 0.3516*u*u + 0.2843*u*u*u - 0.1036*u*u*u*u);
function cam_raw(u, xr) = u*(1-u)*(xr-u);
function cam_max(xr) = max([for (i=[0:200]) cam_raw(i/200, xr)]);
CAM_MAX = cam_max(reflex_xr);   // v5.22: cached (renders about 20x faster)
function droop(x) = droop_max * min(1, max(0, (abs(x) - droop_x0)/(droop_x1 - droop_x0)));   // v5.22 JK
function camber(u, dr = 0) = camber_max * cam_raw(u, reflex_xr) / CAM_MAX - dr*pow(max(0, 1 - u/droop_u), 2);
function cosu(i) = (1 - cos(180*i/n_af))/2;
TW345 = washout_deg*(345 - twist_start_x)/(608 - twist_start_x);   // v5.27 PA: twist at x 345 as in v5.26
function incidence(x) = root_incidence - (abs(x) <= 345 ? washout_deg*max(0, (abs(x) - twist_start_x)/(608 - twist_start_x)) : TW345 + (washout_deg - TW345)*min(1, (abs(x) - 345)/(X_TIP - 345)));


function af_loop(t, dr = 0) = concat(
    [for (i=[n_af:-1:0]) let(u=cosu(i)) [u, camber(u, dr) + naca_t(u,t)]],
    [for (i=[1:n_af-1]) let(u=cosu(i)) [u, camber(u, dr) - naca_t(u,t)]]);


function station_pts(s, sx) = let(
    c = s[3], inc = incidence(sx), loop = af_loop(s[4], droop(sx)))
    [for (p = loop) let(dy = -p[0]*c, dz = p[1]*c)
        [sx, s[1] + dy*cos(inc) - dz*sin(inc), s[2] + dy*sin(inc) + dz*cos(inc)]];


NS = len(ST);
STATIONS = concat([for (i=[NS-1:-1:1]) [ST[i], -ST[i][0]]], [for (i=[0:NS-1]) [ST[i], ST[i][0]]]);
NP = 2*n_af;


module main_body() {
    pts = [for (k=[0:len(STATIONS)-1]) each station_pts(STATIONS[k][0], STATIONS[k][1])];
    nst = len(STATIONS);
    side = [for (k=[0:nst-2]) for (j=[0:NP-1])
              let(a=k*NP+j, b=k*NP+(j+1)%NP, c2=(k+1)*NP+(j+1)%NP, d=(k+1)*NP+j) [a, d, c2, b]];
    cap0 = [[for (j=[0:NP-1]) j]];
    cap1 = [[for (j=[NP-1:-1:0]) (nst-1)*NP + j]];
    polyhedron(points = pts, faces = concat(side, cap0, cap1), convexity = 6);
}


// ---------------------------------------------------------------------------
thrust_tilt = atan((prop_hub_z - cg_z) / (cg_y - prop_plane_y));
motor_face_y = prop_plane_y + motor_stack + firewall_t;   // v4.7: nacelle face; firewall + motor behind it, prop plane stays at prop_plane_y
motor_y = motor_face_y + 12;                 // start of nacelle cylinder (tail cone from face to here)
nacelle_len = nacelle_front_y - motor_y;
nacelle_front_z = prop_hub_z - (nacelle_front_y - prop_plane_y) * tan(thrust_tilt);
echo(str("v5.0 Thrust line tilt (motor nose-down) = ", thrust_tilt, " deg; nacelle front z = ", nacelle_front_z));


module nacelles() {
    for (s=[-1,1]) {
        translate([s*nacelle_x, motor_y, prop_hub_z - (motor_y - prop_plane_y)*tan(thrust_tilt)])
        rotate([-90 - thrust_tilt, 0, 0])
        union() {
            cylinder(h = nacelle_len, r1 = nacelle_r_rear, r2 = nacelle_r_front, $fn = 40);
            translate([0,0,nacelle_len]) scale([1,1,1.6]) sphere(r = nacelle_r_front, $fn = 40);
            translate([0,0,-12]) cylinder(h = 12, r1 = 16, r2 = nacelle_r_rear, $fn = 40);
        }
    }
}


module fins() {
    for (s=[-1,1]) {
        h = fin_height;
        root = [s*fin_x, fin_y_le, fin_z0];
        tipd = [s*h*sin(fin_cant), -fin_le_sweep_dy, h*cos(fin_cant)];
        difference() {      // v5.28 QE: no sliver of the fin under the trailing edge of the wing, so the fin goes on from above over fin_key
        hull() {
            for (p = [[0,0], [-fin_c_root*0.35, 4.5], [-fin_c_root*0.35, -4.5], [-fin_c_root, 0]])
                translate(root + [p[1], p[0], 0]) cube([0.1, 0.1, 0.1], center = true);
            for (p = [[0,0], [-fin_c_tip*0.35, 2.75], [-fin_c_tip*0.35, -2.75], [-fin_c_tip, 0]])
                translate(root + tipd + [p[1], p[0], 0]) cube([0.1, 0.1, 0.1], center = true);
        }
        translate([s*fin_x - 8, 0, 0]) rotate([90, 0, 90]) linear_extrude(height = 16) polygon([[-335, 0], [-335, (surf_z(fin_x, -335, 1) + surf_z(fin_x, -335, -1))/2], [-352, (surf_z(fin_x, -352, 1) + surf_z(fin_x, -352, -1))/2], [-368.5, (surf_z(fin_x, -366, 1) + surf_z(fin_x, -366, -1))/2], [-368.5, 0]]); }
    }
}


module skids() {
    for (s=[-1,1])
        translate([s*skid_x, 0, 0]) rotate([90,0,90])
        linear_extrude(height = skid_thk, center = true)
        polygon([[-110,-12], [-360,-2], [-360,-62], [-170,-47], [-152,-47]]); // v5.17 rev3.1: aft top raised to z=-2 so tail bumper fuses 6.6 mm into tapered wing underside
}




// ---------------------------------------------------------------------------
// Surface helpers (for hinge-axis placement)
function st_col(x, k) = lookup(abs(x), [for (r = ST) [r[0], r[k]]]);
function surf_z(x, y, sgn) = let(c = st_col(x,3), u = (st_col(x,1) - y)/c, t = st_col(x,4),
    inc = incidence(x), dz = (camber(u, droop(x)) + sgn*naca_t(u,t))*c, dy = -u*c)
    st_col(x,2) + dy*sin(inc) + dz*cos(inc);
function hinge_zc(x) = (surf_z(x, elevon_hinge_y, 1) + surf_z(x, elevon_hinge_y, -1))/2;
ZC_IN  = hinge_zc(elevon_x_in);
ZC_OUT = hinge_zc(elevon_x_out);
echo(str("Elevon hinge axis z: ", ZC_IN, " (x=", elevon_x_in, ") -> ", ZC_OUT, " (x=", elevon_x_out, ")"));


// ---------------------------------------------------------------------------
module cam_frame() { translate(cam_c) rotate([cam_tilt, 0, 0]) children(); }
// v5.0: camera blister (2.5 mm shell = cover_t, becomes the front of the nose cover)
module blister_hull(rr) {   // rr = 3: outer surface; rr = 3 - cover_t: inner surface (exact 2.5 mm offset)
    e = cover_t + 0.4;
    hull() {
        cam_frame() for (i = [-1,1], j = [-1,1], k = [-1,1])
            translate([i*(cam_dim[0]/2 + e - 3), j*(cam_dim[1]/2 + e - 3), k*(cam_dim[2]/2 + e - 3)]) sphere(r = rr, $fn = 16);
        for (i = [-1,1]) translate([i*8, 352, 57.5 - (3 - rr)]) sphere(r = max(rr - 2, 0.05), $fn = 8);   // fairing runs back into the canopy line
    }
}
module camera_blister() { blister_hull(3); }
module blister_shell() { difference() { blister_hull(3 - 0.02); blister_hull(3 - cover_t); translate([0, 0, 0.07]) main_body(); } }
// printable 15 deg camera seat (PETG), glued to the nose hatch floor (z = 25) ahead of the VTX pocket
module camera_seat(cd = cam_dji) {   // v5.23 KB: cd = cam_dji or cam_hdz (same foot, higher pad for the smaller HDZero camera)
    intersection() {   // stays inside the blister cavity / below the nose cover band (0.4 mm clearance)
      union() { blister_hull(3 - cover_t - 0.4); translate([0, 0, -(cover_t + 0.4)]) main_body(); }
      difference() {
        intersection() {
            translate([-(cam_dim[0]/2 + 1.6), vtx_y + vtx_l/2 + 0.5, 25]) cube([cam_dim[0] + 3.2, 463.4 - (vtx_y + vtx_l/2 + 0.5), 30]);
            cam_frame() translate([0, 0, -50]) cube([cam_dim[0] + 3.2, 80, 100 - cam_dim[2] + 6], center = true);   // side walls 3 mm (DJI) / 1 mm (HDZero) up the camera: higher walls would be 0.3 mm thin
        }
        cam_frame() cube([cd[0] + 0.4, 80, cd[2] + 0.4], center = true);
      }
    }
    difference() {   // chin: closes the opening below the lens (belongs to the seat, so the cover still lifts straight up)
        intersection() { blister_hull(3 - 0.02); translate([-(cam_dim[0]/2 + 0.4), 462.9, 25]) cube([cam_dim[0] + 0.8, 14, 12.2]); }
        cam_frame() translate([0, -40 + cam_dim[1]/2 + 0.8, 0]) cube([40, 80, cd[2] + 0.4], center = true);   // camera body
        lens_window();
        minkowski_free_airframe();
    }
}
module minkowski_free_airframe() { for (d = [[0, 0, 0], [0, -0.25, 0], [0, 0, 0.2]]) translate(d) full_airframe_v5_15(); }   // airframe with 0.2 .. 0.25 mm clearance
module lens_window() {   // v5.23 KA: straight bore through the blister front (v5.22: 17 mm, 40 deg cone)
    cam_frame() translate([0, cam_dim[1]/2 - 0.6, 0]) rotate([-90, 0, 0]) cylinder(h = 14, d = lens_bore, $fn = 64);
}
module lens_slot() { hull() { lens_window(); translate([0, 0, -14]) lens_window(); } translate([-(cam_dim[0]/2 + 0.8), 463.8, 15]) cube([cam_dim[0] + 1.6, 14, 22.5]);
    translate([-12, 446, 15]) cube([24, 17.9, 23]); }   // v5.23 KA: also the leftover body skin below the camera (it hit the camera when the cover was lifted, v5.22 too)   // v5.23 KA: open at the bottom, so the cover lifts straight up past the lens barrel
module outer() { union() { main_body(); nacelles(); fins(); skids(); camera_blister(); } }


// vertical prism through everything (footprint centered at [x, y])
/* v5.32 TB: hatches that are opened only for repairs are closed with a sheet of white PET, 0.1 mm, taped on all four sides (12 mm clear tape on a base layer of the same tape that stays on the skin).
   No ledge in the airframe, no printed cover, no magnets: a smaller opening and 24 g less.  The sheet laps 7 mm over the skin (4.5 .. 6 mm where a neighbour is close). */
sheet_t = 0.1;
TAPED = ["gps", "pi", "esc_R", "esc_L", "servo", "elevon_servo_R", "elevon_servo_L", "elevon_servo2_R", "elevon_servo2_L", "rservo_R", "rservo_L", "rx"];
function taped(n) = search([n], TAPED, 1)[0] != [];
function is_eservo(h) = h[5] < 0 && abs(h[0]) > 390;
function lap(h) = h[6] == "rx" ? [5, 7, 7, 7] : h[6] == "pi" ? [7, 7, 4.5, 7] : h[6] == "servo" ? [7, 7, 7, 4.5] : is_eservo(h) ? [7, 7, 6, 7] : [7, 7, 7, 7];   // x-, x+, y-, y+
module prism(x, y, w, l, z0 = -300, z1 = 300) { translate([x - w/2, y - l/2, z0]) cube([w, l, z1 - z0]); }


// Hatch list: [x, y, w, l, z_floor, top(1)/bottom(-1), name]
HATCHES = [   // [x, y, w, l, z_floor, side, name, ledge_x, ledge_y]  (v4.6: 7 mm ledge for 5x1.5 mm magnets)
  [0,       399.5, 46, 141,  25,  1, "nose",            7, 3],   // v5.2: opening y 329..470 = battery bay rear wall .. nose (pack drops straight in)
  [0,       286,   42,  66,  20,  1, "avionics",       7, 3],   // v5.26 ND: y 253..319, over the battery leads; a Raspberry Pi Zero 2 W (65 x 30 mm, optional) fits here on top of the pack (v5.25: 220..319)
  [gps_pos[0], gps_pos[1], 26.6, 26.6, gps_pos[2], 1, "gps", 0, 0],   // v5.26 NE: GPS / compass in the tail, cover held by clear tape (no magnets)
  [5,       179,   30,  62,  18,  1, "steer",          7, 3],   // v5.3: y 148..210 -> 4.0 mm skin bridge to avionics hatch (y=217)
  [0,       -76.5, 73,  33,  18,  1, "pi",              0, 0],   // v5.27 PD: Raspberry Pi Zero 2 W (65 x 30 mm, also fits a Radxa Zero 3W) across the aircraft, component side up, on pi_tray
  [0,       56,    50,  72,  20,  1, "fc",              7, 3],   // v5.3: enlarged 50x72 mm for full-size SpeedyBee F405 Wing + side plugs
  [ nacelle_x, 100, 30, 60,  26,  1, "esc_R",           0, 0],
  [-nacelle_x, 100, 30, 60,  26,  1, "esc_L",           0, 0],
  [0, rudder_servo_y, 13, 34, 7.5, 1, "servo",          0, 0], // v5.17 rev3: 34 mm slot lets 32 mm ES08MA II ears seat at z=7.5 (horn at z=17 Bowden height)
  [ eservo_x, eservo_y, eservo_w, eservo_l, eservo_z, -1, "elevon_servo_R", 0, 0],
  [-eservo_x, eservo_y, eservo_w, eservo_l, eservo_z, -1, "elevon_servo_L", 0, 0],
  [ eservo2_x, eservo_y, eservo_w, eservo_l, eservo_z, -1, "elevon_servo2_R", 0, 0],   // v5.22 JA: outer panel servos
  [-eservo2_x, eservo_y, eservo_w, eservo_l, eservo_z, -1, "elevon_servo2_L", 0, 0],
  [ (RB_X0 + RB_X1)/2, RS_Y, RB_X1 - RB_X0, RB_Y1 - RB_Y0, 5, -1, "rservo_R", 0, 0],   // v5.28 QC: rudder servo under the fin, cover held by clear tape like cover_gps
  [-(RB_X0 + RB_X1)/2, RS_Y, RB_X1 - RB_X0, RB_Y1 - RB_Y0, 5, -1, "rservo_L", 0, 0],
  [356, -239, 52, 26, 14, 1, "rx", 0, 0]                    // v5.13 AY: ELRS receiver (right only); v5.26 NF: no ballast bay on the left
];


// 2 mm skin band just inside the top (s=1) or bottom (s=-1) surface, limited to
// the hatch side of its floor plane
module skin_band(s, zf) {
    intersection() {
        difference() { outer(); translate([0, 0, -s*cover_t]) outer(); }
        translate([-700, -700, s > 0 ? zf : -300]) cube([1400, 1400, s > 0 ? 300 - zf : zf + 300]);
    }
}


module hatch_cuts() {
    for (h = HATCHES) {
        // opening through the skin
        if (h[5] > 0) prism(h[0], h[1], h[2], h[3], h[4], (h[6] == "rx" || h[6] == "rx_L") ? 30 : 300);   // v5.13: rx hatch kept below the fin (z < 30)
        else          prism(h[0], h[1], h[2], h[3], -300, h[4]);
        // ledge recess (cover seat), only for the four printed covers
        if (!taped(h[6])) intersection() { skin_band(h[5], h[4]); prism(h[0], h[1], h[2] + 2*h[7], h[3] + 2*h[8], -300, (h[6] == "rx" || h[6] == "rx_L") ? 30 : 300); }
        if (h[6] == "steer" || h[6] == "fc") tongue_pocket(h);      // v5.32 TC
    }
}


// v5.6 AC: airframe skin around the nose cover front lip (v5.4 U swept trim: only the lip under the overhang is cut)
module nose_overhang() { render() intersection() { full_airframe_v5_15(); translate([-8, 464, 24]) cube([16, 12, 16]); } }   // v5.8 AJ

// v5.32 TB: the sheet as it lies on the skin (reference, not printed; cutting pattern 1:1 in the drawing "艙蓋貼片")
module sheet(name) {
    for (h = HATCHES) if (h[6] == name) { L = lap(h);
        difference() {
            intersection() { depth_band(h[5], -sheet_t, 0);
                translate([h[0] - h[2]/2 - L[0], h[1] - h[3]/2 - L[2], -300]) cube([h[2] + L[0] + L[1], h[3] + L[2] + L[3], name == "rx" ? 330 : 600]); }
            // air out: round holes of 6 mm (office punch) in place of the slots of the printed covers
            if (name == "pi") for (k = [-3:3]) translate([8*k, h[1] - 10, 0]) cylinder(h = 600, d = 6, center = true, $fn = 24);
            if (name == "esc_R" || name == "esc_L") for (k = [-1.5:1.5]) translate([h[0] + 7.5*k, h[1] - 22, 0]) cylinder(h = 600, d = 6, center = true, $fn = 24);
            // elevon servo: notch 8 x 28 mm from the rear edge for the servo arm and the push rod
            if (is_eservo(h)) translate([h[0] + sign(h[0])*10.6 - 4, -260, -300]) cube([8, 260 - 223.7, 600]);
        } }
}
// front tongue of cover_steer and cover_fc (v5.32 TC): goes 4 mm under the skin, two magnet pairs hold the rear edge
tongue_w = 16; tongue_l = 4; tongue_a = 1.2;   // width, length, depth of its upper face below the skin
module tongue_box(h, g) { y1 = h[1] + h[3]/2 + h[8] - cover_clear; translate([h[0] - tongue_w/2 - g, y1 - 3, -300]) cube([tongue_w + 2*g, 3 + tongue_l + g, 600]); }
module tongue(h) { intersection() { depth_band(h[5], tongue_a, cover_t); tongue_box(h, 0); } }
module tongue_pocket(h) { intersection() { depth_band(h[5], tongue_a - 0.3, cover_t + 0.5); tongue_box(h, 0.5); } }
module cover(name) {
    for (h = HATCHES) if (h[6] == name)
        union() {
            difference() {
                intersection() {
                    union() { skin_band(h[5], h[4]); if (name == "nose") blister_shell(); }
                    prism(h[0], h[1], h[2] + 2*h[7] - 2*cover_clear, h[3] + 2*h[8] - 2*cover_clear, -300, (h[6] == "rx" || h[6] == "rx_L") ? 30 : 300); }
                // v4.6: 5 x 1.5 mm magnet pockets on cover underside (leave 0.9 mm outer skin)
                intersection() { depth_band(h[5], cover_t - magnet_t, cover_t + 0.5); magnet_columns(h[5]); }
                if (name == "nose") lens_slot();
                if (name == "nose") translate([-11, 430.5, 20]) cube([22, 13, 33.5]);        // v5.28 QF: room for the edges of the airspeed board
                // v5.7 AF: 40 deg aft-facing VTX exhaust louvres, 4 x (20 x 2.4 mm normal = 192 mm2) at y 413..431 (CFD Cp -0.32 / -0.16 at 12 / 26 m/s)
                if (name == "nose") for (ly = [413, 419, 425, 431]) translate([0, ly, 58.2]) rotate([40, 0, 0]) cube([20, 2.4, 24], center = true);
                // ESC cover: outlets only (v5.24 LD; v5.23 had two slots at each end, all at the same pressure, so no air went through)
                if (name == "esc_R" || name == "esc_L")
                    for (dy = [-24, -19]) translate([h[0], h[1] + dy, 0]) cube([18, 2.5, 600], center = true);
                if (name == "pi") for (dy = [-12.5, -7.5]) translate([0, h[1] + dy, 0]) cube([40, 2.5, 600], center = true);   // v5.27 PD: air out
                // elevon servo horn slot (servo shaft outboard)
                if (name == "elevon_servo_R" || name == "elevon_servo_L" || name == "elevon_servo2_R" || name == "elevon_servo2_L")
                    { translate([h[0] + sign(h[0])*11.6, -234.2, 0]) cube([6.0, 21, 600], center = true); rod_slots(); }   // v5.28 QB: x + 8.6 .. 14.6 (arm and rod), v5.27 was 11 .. 16
                     // v5.22 JC: rod; 2026-12-23 slot 11..16 mm (was 11..15) for the bent wire end
            }
            if (name == "steer" || name == "fc") tongue(h);      // v5.32 TC
        }
}


function axis_z(y) = prop_hub_z - (y - prop_plane_y)*tan(thrust_tilt);
module motor_frame(s) { translate([s*nacelle_x, motor_face_y, axis_z(motor_face_y)]) rotate([-90 - thrust_tilt, 0, 0]) children(); }   // +z = forward along the thrust axis, z 0 = nacelle face
MOTOR_EARS = [45, 135, 225, 315];
module motor_mount_holes(s) {   // bore for the spigot + pockets for the insert bosses of the ears
    motor_frame(s) { translate([0, 0, -1]) cylinder(h = motor_mount_l + 1.5, d = motor_mount_od + 0.3, $fn = 48);
        for (a = MOTOR_EARS) rotate([0, 0, a]) translate([motor_ear_r, 0, -1]) cylinder(h = 1 + 2.5 + 0.5, d = 8.2, $fn = 28); }
}
module motor_mount() {   // v5.26 NB: print 2x in PA6-CF (HDT >= 100 C), flange down, 100 % infill. Bond the spigot with 30 min epoxy (Tg 60 C or more).
    // Four M3 x 4 heat-set inserts from the FORWARD side of the ears (before bonding). The thrust presses motor_plate against the flange, the screws only hold it.
    difference() {
        union() {
            cylinder(h = motor_mount_fl, d = 31.4, $fn = 64);
            for (a = MOTOR_EARS) rotate([0, 0, a]) hull() { cylinder(h = motor_mount_fl, d = 14, $fn = 32); translate([motor_ear_r, 0, 0]) cylinder(h = motor_mount_fl, d = 7.6, $fn = 28); }
            for (a = MOTOR_EARS) rotate([0, 0, a]) translate([motor_ear_r, 0, 0]) cylinder(h = motor_mount_fl + 2.5, d = 7.6, $fn = 28);
            translate([0, 0, motor_mount_fl]) cylinder(h = motor_mount_l, d = motor_mount_od, $fn = 64);
        }
        translate([0, 0, motor_mount_fl + 3]) cylinder(h = motor_mount_l, d = motor_mount_id, $fn = 48);
        translate([0, 0, -1]) cylinder(h = 20, d = motor_center_d, $fn = 24);                    // motor wires
        for (a = MOTOR_EARS) rotate([0, 0, a]) translate([motor_ear_r, 0, 0]) { translate([0, 0, -1]) cylinder(h = 10, d = 3.3, $fn = 20); translate([0, 0, motor_mount_fl + 2.5 - 4.5]) cylinder(h = 6, d = 4.2, $fn = 20); }
        for (a = [0, 90, 180, 270]) rotate([0, 0, a]) translate([12.6, 0, -1]) cylinder(h = motor_mount_fl + 2, d = 3.2, $fn = 16);   // cooling / drain holes outside the spigot
        translate([0, 0, motor_mount_fl + 12 + 20]) rotate([0, 0, 45]) cube([40, 1.2, 40], center = true);   // two slits: epoxy keys, lets the spigot fit a slightly small bore
    }
}
module motor_plate() {   // v5.26 NB: print 2x in PA6-CF, motor face down, 100 % infill. Motor base sits on the flat side (z 0). Motor screws M3 x 6 from the post side (3.5 mm into the motor: check that they do not touch the winding),
    // plate screws M3 x 12 through the posts into the inserts of motor_mount: a 2.5 mm hex key passes outside the 28 mm motor can.
    h = motor_plate_t + motor_post;
    difference() {
        union() {
            cylinder(h = motor_plate_t, d = 27, $fn = 56);
            for (a = MOTOR_EARS) rotate([0, 0, a]) { hull() { cylinder(h = motor_plate_t, d = 14, $fn = 32); translate([motor_ear_r, 0, 0]) cylinder(h = motor_plate_t, d = 7.6, $fn = 28); }
                translate([motor_ear_r, 0, 0]) cylinder(h = h, d = 7.6, $fn = 28); }
        }
        translate([0, 0, -1]) cylinder(h = 20, d = motor_center_d, $fn = 24);
        for (p = [[motor_bolt_a/2, 0], [-motor_bolt_a/2, 0], [0, motor_bolt_b/2], [0, -motor_bolt_b/2]]) translate([p[0], p[1], -1]) cylinder(h = 20, d = 3.3, $fn = 20);
        for (a = MOTOR_EARS) rotate([0, 0, a]) translate([motor_ear_r, 0, -1]) cylinder(h = 20, d = 3.3, $fn = 20);
    }
}


// v4.6: 5 x 1.5 mm magnet spots [x, y, side(1 top / -1 bottom)] centred on 7 mm ledges (0.9 mm wall each side)
MAGNETS = [   // v5.32 TB / TC: 12 pairs (v5.31: 44).  Twelve hatches are taped, the steering and flight controller covers have a front tongue
  [ 26.5, 335, 1], [-26.5, 335, 1], [ 26.5, 405, 1], [-26.5, 405, 1],      // nose cover: 4 pairs + front tongue (v5.31: 6)
  [ 24.5, 312, 1], [-24.5, 312, 1], [ 24.5, 262, 1], [-24.5, 262, 1],      // avionics cover: 4 pairs, no room for a front tongue in the 4 mm bridge to the nose hatch
  [ 23.5, 162, 1], [-13.5, 162, 1],                                         // steering cover: 2 pairs at the rear + front tongue
  [ 28.5,  36, 1], [-28.5,  36, 1]                                          // flight controller cover: 2 pairs at the rear + front tongue
];
// band between depth a and b below the top (s=1) or above the bottom (s=-1) surface
module depth_band(s, a, b) { difference() { translate([0, 0, -s*a]) outer(); translate([0, 0, -s*b]) outer(); } }
module magnet_columns(s, shift = [0,0,0]) {
    for (m = MAGNETS) if (m[2] == s) translate([m[0], m[1], -300] + shift) cylinder(h = 600, d = magnet_d, $fn = 20);
}
module magnet_pockets_airframe() {
    for (s = [1, -1]) intersection() { depth_band(s, cover_t, cover_t + magnet_t); magnet_columns(s); }
}




// ---------------------------------------------------------------------------
// v5.0 landing gear helpers
module below0() { translate([-700, -700, -300]) cube([1400, 1400, 300]); }
// v5.24 LA: the landing load goes into a PETG rib glued into each C3 / I3 joint (two full-height skins meet there). The wire runs through a saddle that sits
// astride the joint, so the rib is loaded in its own plane. The wire itself carries the bending moment from one side to the other.
// v5.23 held the legs with M3 inserts in the 0.45 mm LW-PLA skin; the simulated skin stress was more than ten times the strength of the material.
module gear_rib_2d(c) { polygon([[gear_slot_y - 30 - c, -60], [gear_slot_y + 30 + c, -60], [gear_slot_y + 30 + c, -16], [gear_slot_y + 14 + c, 12 + c], [gear_slot_y - 14 - c, 12 + c], [gear_slot_y - 30 - c, -16]]); }   // (y, z)
module gear_belt(x0, x1, w, c) { translate([x0 - c, gear_slot_y - w - c, -150]) cube([x1 - x0 + 2*c, 2*(w + c), 150]); }
module gear_rib_env(s, c = 0) {   // outer shape, grown by c
    zr = gear_run_z + gear_wire_d/2 + 0.2 + gear_rib_t + c; w = gear_wire_d/2 + 0.2 + gear_rib_t + c;
    mirror([s < 0 ? 1 : 0, 0, 0]) {
        translate([80, 0, 0]) rotate([90, 0, 90]) linear_extrude(height = gear_rib_p + c) gear_rib_2d(c);      // v5.31: on the outer face of root_frame (v5.30: x 78.8 .. 80)
        translate([67 - c, gear_slot_y - w, -60]) cube([27.25 + 2*c, 2*w, 60 + zr]);
        for (p = gear_cap_screws) translate([p[0], p[1], -60]) cylinder(h = 60 - 17 + c, d = 7.6 + 2*c, $fn = 32);      // screw bosses
        intersection() { depth_band(-1, -1, gear_rib_b + c); union() { gear_belt(62, 99, 15, c); gear_belt(75, 81.2, 30, c); gear_tongue_2d(c); } translate([0, -700, -300]) cube([140, 1400, 300]); }   // belly plate
        if (c > 0) {      // the recess in the foam: its front edge slopes at 45 deg (steps of 0.35 mm), so it prints without support
            for (k = [1:3]) intersection() { depth_band(-1, -1, gear_rib_b + c - 0.35*k); translate([0, 0.35*k, 0]) union() { gear_belt(62, 99, 15, c); gear_belt(75, 81.2, 30, c); gear_tongue_2d(c); } translate([0, -700, -300]) cube([140, 1400, 300]); }
            for (k = [1:3]) intersection() { depth_band(-1, -1, strip_t + 0.05 + gear_rib_b + c - 0.35*k); translate([0, 0.35*k, 0]) intersection() { gear_tongue_2d(c); gear_belt(94, 140, 8.5, c); } translate([0, -700, -300]) cube([140, 1400, 300]); }
        }
        intersection() { depth_band(-1, -1, strip_t + 0.05 + gear_rib_b + c); intersection() { gear_tongue_2d(c); gear_belt(94, 140, 8.5, c); } translate([0, -700, -300]) cube([140, 1400, 300]); }   // v5.31: thicker over the outer strips, they lie flush in a groove
    }
}
module gear_tongue_2d(c) { translate([0, 0, -150]) linear_extrude(height = 150) offset(delta = c) polygon([[93, gear_slot_y - 15], [gear_tongue_x, gear_slot_y - 4.5], [gear_tongue_x, gear_slot_y + 4.5], [93, gear_slot_y + 15]]); }
module belly_strip_cut(s) {   // v5.31 SC: groove for two carbon strips 1 x 5 mm, side by side, from the end of the wire channel to x = 345 (I3 and M1; crosses the joint x = 290)
    mirror([s < 0 ? 1 : 0, 0, 0]) for (k = [0:2]) intersection() { depth_band(-1, -1, strip_t + 0.05 - 0.35*k); translate([strip_x0, gear_slot_y - strip_w/2, -150]) cube([strip_x1 - strip_x0, strip_w + 0.35*k, 200]); }
}
module belly_strip(s) { intersection() { mirror([s < 0 ? 1 : 0, 0, 0]) translate([strip_x0 + 0.2, gear_slot_y - 5, -150]) cube([strip_x1 - strip_x0 - 0.4, 10, 200]); outer(); depth_band(-1, -1, strip_t); } }   // reference: two carbon strips 1 x 5 x 250
module strap_strips() { intersection() { translate([-78.5, gear_slot_y - 5, -150]) cube([157, 10, 150]); depth_band(-1, -gear_cap_t, -gear_cap_t + strip_t); } }   // reference: two carbon strips 1 x 5 x 157
module gear_wire_slot() { w = gear_wire_d/2 + 0.45; translate([-70, gear_slot_y - w, -60]) cube([140, 2*w, 60 + gear_run_z + gear_wire_d/2 + 0.3]); }   // free space of the centre run, close it with clear tape
module main_gear_cuts(s) { gear_rib_env(s, gear_rib_c); gear_wire_slot(); }
module gear_rib(s) {   // PETG, print on the belly plate with a brim
    m = s < 0 ? 1 : 0;
    difference() {
        intersection() { gear_rib_env(s); outer(); }
        mirror([m, 0, 0]) translate([60, gear_slot_y - gear_wire_d/2 - 0.2, -60]) cube([gear_xr + gear_wire_d/2 + 0.2 - 60, gear_wire_d + 0.4, 60 + gear_run_z + gear_wire_d/2 + 0.2]);
        for (p = gear_cap_screws) translate([s*p[0], p[1], -60]) cylinder(h = 60 - 18.5, d = 4.0, $fn = 24);          // M3 heat-set insert, 5 mm long, opens at the belly
        belly_strip_cut(s);
    }
}
// v5.31 SD: flat PETG frame, 1.2 mm, glued between C3 and the inner wing (both sides of the joint x = 80). It carries the wheel load from gear_rib to the main tube, the upper and the lower skin;
// in v5.30 this joint was two foam skins of 0.45 mm. Outline from cad/frame31.py (cross section of the aircraft at x = 80), in (y, z).
root_frame_pts = [[-141.8,-1.15],[-141.75,-0.97],[-141.58,-0.85],[-139.96,-0.81],[-137.94,-0.01],[-136.41,1.49],[-135.6,3.35],[-135.56,3.56],[-135.57,5.62],[-136.36,7.5],[-136.47,7.66],[-137.89,9.06],[-138.08,9.19],[-139.98,9.97],[-141.56,10.03],[-141.71,10.11],[-141.79,10.26],[-141.8,33.42],[-141.73,33.61],[-141.56,33.72],[-128.31,35.28],[-100.67,38.34],[-72.85,41.17],[-45.03,43.69],[-17.38,45.83],[9.92,47.5],[36.74,48.65],[62.87,49.21],[77.49,49.17],[77.69,49.11],[77.79,48.93],[77.8,-27.65],[77.73,-27.85],[77.56,-27.95],[62.88,-28.04],[36.8,-28.04],[9.95,-27.93],[-17.55,-27.7],[-17.72,-27.65],[-17.84,-27.48],[-17.86,-26.15],[-17.96,-25.97],[-18.12,-25.91],[-43.61,-25.46],[-43.78,-25.36],[-43.85,-25.16],[-43.85,-6.15],[-43.94,-5.94],[-44.15,-5.85],[-51.85,-5.85],[-52.02,-5.9],[-52.13,-6.04],[-52.15,-25.01],[-52.22,-25.21],[-52.4,-25.32],[-77.87,-24.89],[-78.06,-24.97],[-78.14,-25.13],[-78.16,-26.55],[-78.29,-26.71],[-78.46,-26.76],[-100.9,-26.28],[-128.26,-25.53],[-141.54,-25.09],[-141.73,-24.98],[-141.8,-24.79],[26.26,22.28],[25.68,22.28],[25.11,22.16],[24.57,21.93],[24.09,21.61],[23.68,21.19],[23.35,20.71],[23.13,20.17],[23.01,19.57],[23.0,-17.99],[23.06,-18.6],[23.23,-19.16],[23.51,-19.67],[23.89,-20.12],[24.31,-20.48],[24.83,-20.76],[25.13,-20.87],[25.71,-20.98],[36.82,-21.04],[67.81,-21.01],[68.41,-20.95],[68.97,-20.77],[69.49,-20.49],[69.94,-20.12],[70.31,-19.66],[70.58,-19.14],[70.74,-18.58],[70.8,-18.0],[70.8,39.19],[70.74,39.8],[70.57,40.36],[70.29,40.87],[69.91,41.33],[69.46,41.7],[68.94,41.97],[68.38,42.14],[67.8,42.2],[62.9,42.21],[36.94,41.65],[28.57,41.27],[27.76,41.04],[27.23,40.73],[26.62,40.14],[26.3,39.62],[26.04,38.81],[26.0,38.2],[26.15,37.37],[26.39,36.83],[43.39,6.93],[43.81,6.45],[44.26,6.11],[44.55,5.95],[45.12,5.74],[46.48,5.55],[47.25,5.35],[47.96,5.1],[48.61,4.79],[49.29,4.38],[49.89,3.93],[50.42,3.45],[50.96,2.86],[51.38,2.29],[51.74,1.69],[52.1,0.96],[52.35,0.25],[52.54,-0.48],[52.65,-1.22],[52.69,-1.98],[52.65,-2.73],[52.55,-3.48],[52.36,-4.21],[52.11,-4.92],[51.79,-5.61],[51.41,-6.25],[50.96,-6.86],[50.45,-7.42],[49.89,-7.93],[49.29,-8.38],[48.64,-8.77],[47.96,-9.1],[47.21,-9.36],[46.48,-9.55],[45.73,-9.65],[44.98,-9.69],[44.22,-9.65],[43.48,-9.54],[42.79,-9.36],[41.99,-9.07],[41.36,-8.77],[40.71,-8.38],[40.14,-7.96],[39.58,-7.45],[39.07,-6.89],[38.62,-6.29],[38.21,-5.61],[37.9,-4.96],[37.65,-4.25],[37.45,-3.48],[37.35,-2.78],[37.31,-2.02],[37.35,-1.22],[37.46,-0.48],[37.65,0.25],[37.89,0.92],[38.23,1.69],[38.38,2.27],[38.39,3.13],[38.16,3.93],[28.46,21.01],[28.08,21.45],[27.6,21.83],[26.83,22.18],[48.14,-1.39],[47.96,-0.79],[47.67,-0.23],[47.27,0.25],[46.79,0.65],[46.24,0.95],[45.64,1.13],[45.01,1.2],[44.39,1.14],[43.79,0.96],[43.23,0.67],[42.75,0.27],[42.35,-0.21],[42.05,-0.76],[41.87,-1.36],[41.8,-1.99],[41.86,-2.61],[42.04,-3.21],[42.33,-3.77],[42.73,-4.25],[43.21,-4.65],[43.76,-4.95],[44.36,-5.13],[44.99,-5.2],[45.61,-5.14],[46.21,-4.96],[46.77,-4.67],[47.25,-4.27],[47.65,-3.79],[47.95,-3.24],[48.13,-2.64],[48.2,-2.01],[15.39,-20.6],[15.91,-20.26],[16.31,-19.86],[16.5,-19.6],[16.76,-19.11],[16.87,-18.81],[17.0,-17.95],[17.0,19.1],[16.94,19.69],[16.77,20.25],[16.49,20.76],[16.12,21.21],[15.67,21.58],[15.16,21.86],[14.6,22.03],[14.02,22.09],[13.16,21.97],[12.39,21.63],[11.91,21.25],[11.38,20.56],[-9.36,-16.31],[-9.67,-17.13],[-9.73,-17.45],[-9.74,-18.02],[-9.64,-18.6],[-9.53,-18.91],[-9.26,-19.43],[-8.91,-19.87],[-8.67,-20.09],[-8.18,-20.43],[-7.63,-20.65],[-7.05,-20.77],[13.98,-20.95],[14.59,-20.89],[-15.7,-8.68],[-15.19,-8.96],[-14.63,-9.14],[-14.05,-9.2],[-13.44,-9.15],[-12.88,-8.99],[-12.15,-8.57],[-11.73,-8.17],[-11.38,-7.67],[13.33,36.3],[13.45,36.59],[13.57,37.16],[13.59,37.74],[13.49,38.31],[13.29,38.85],[12.98,39.34],[12.58,39.77],[12.12,40.11],[11.31,40.43],[10.46,40.52],[-14.19,39.01],[-14.79,38.91],[-15.59,38.56],[-16.09,38.17],[-16.62,37.48],[-16.87,36.9],[-16.98,36.33],[-17.0,36.01],[-17.0,-6.2],[-16.94,-6.8],[-16.66,-7.6],[-16.32,-8.11],[-59.15,0.84],[-59.06,1.06],[-58.84,1.15],[-37.16,1.15],[-37.01,1.11],[-36.89,0.99],[-36.85,0.84],[-36.85,-15.64],[-36.72,-16.51],[-36.5,-17.05],[-36.19,-17.51],[-35.79,-17.93],[-35.31,-18.26],[-34.77,-18.49],[-34.21,-18.61],[-26.04,-18.77],[-25.18,-18.65],[-24.87,-18.55],[-24.37,-18.29],[-23.89,-17.9],[-23.53,-17.46],[-23.36,-17.18],[-23.06,-16.37],[-23.0,-15.78],[-23.01,-13.32],[-23.06,-13.0],[-23.23,-12.44],[-42.89,34.74],[-43.18,35.28],[-43.55,35.73],[-44.0,36.09],[-44.52,36.37],[-45.08,36.54],[-45.66,36.6],[-51.1,36.1],[-51.9,35.82],[-52.4,35.49],[-52.82,35.08],[-53.17,34.56],[-73.36,-13.86],[-73.57,-14.72],[-73.58,-15.27],[-73.47,-15.85],[-73.36,-16.15],[-73.09,-16.67],[-72.74,-17.1],[-72.3,-17.48],[-71.51,-17.86],[-70.65,-18.01],[-61.92,-18.14],[-61.33,-18.04],[-60.75,-17.81],[-60.26,-17.48],[-59.68,-16.85],[-59.51,-16.57],[-59.29,-16.05],[-59.21,-15.73],[-59.15,-15.16],[-35.7,36.04],[-35.94,35.49],[-36.06,34.91],[-36.06,34.31],[-35.94,33.7],[-28.65,16.19],[-28.32,15.7],[-27.91,15.29],[-27.42,14.96],[-26.88,14.73],[-26.3,14.62],[-25.72,14.61],[-25.14,14.73],[-24.6,14.95],[-24.08,15.29],[-23.51,15.92],[-23.22,16.47],[-23.06,17.0],[-23.01,17.32],[-23.0,35.13],[-23.12,35.98],[-23.35,36.54],[-23.87,37.24],[-24.56,37.77],[-25.38,38.07],[-26.22,38.13],[-33.62,37.54],[-34.19,37.37],[-34.94,36.94],[-35.37,36.53],[-76.64,32.43],[-76.87,31.86],[-77.0,30.99],[-76.98,7.69],[-76.87,7.12],[-76.64,6.57],[-76.31,6.09],[-75.89,5.67],[-75.4,5.35],[-74.86,5.13],[-74.28,5.01],[-73.7,5.02],[-73.15,5.12],[-72.84,5.23],[-72.11,5.67],[-71.68,6.1],[-71.23,6.84],[-61.26,30.77],[-61.05,31.61],[-61.04,32.23],[-61.15,32.77],[-61.37,33.32],[-61.54,33.6],[-61.91,34.05],[-62.36,34.42],[-62.88,34.7],[-63.44,34.87],[-63.99,34.93],[-72.16,34.2],[-74.58,33.94],[-75.14,33.77],[-75.68,33.48],[-76.13,33.11],[-121.61,27.67],[-121.83,27.13],[-121.91,26.82],[-121.95,25.95],[-121.83,25.38],[-121.63,24.87],[-121.11,24.15],[-88.15,-9.42],[-87.67,-9.81],[-87.16,-10.09],[-86.59,-10.27],[-86.0,-10.32],[-85.42,-10.27],[-84.85,-10.1],[-84.33,-9.82],[-83.88,-9.44],[-83.5,-8.98],[-83.23,-8.46],[-83.06,-7.9],[-83.0,-7.32],[-83.0,29.77],[-83.06,30.38],[-83.24,30.94],[-83.52,31.46],[-83.89,31.91],[-84.35,32.28],[-85.12,32.65],[-85.7,32.76],[-86.3,32.76],[-99.94,31.37],[-119.29,29.23],[-119.88,29.11],[-120.64,28.74],[-121.11,28.35],[-133.53,-17.86],[-132.76,-18.25],[-131.89,-18.41],[-100.72,-19.28],[-93.67,-19.42],[-93.34,-19.38],[-92.77,-19.21],[-92.25,-18.94],[-91.79,-18.57],[-91.41,-18.12],[-91.12,-17.6],[-90.95,-17.07],[-90.88,-16.48],[-90.93,-15.89],[-91.09,-15.32],[-91.36,-14.8],[-91.75,-14.32],[-129.65,24.29],[-130.1,24.67],[-130.62,24.95],[-131.18,25.13],[-131.77,25.19],[-132.35,25.14],[-132.92,24.98],[-133.44,24.7],[-133.9,24.33],[-134.28,23.88],[-134.56,23.36],[-134.74,22.8],[-134.8,22.2],[-134.8,-15.42],[-134.74,-16.0],[-134.47,-16.79],[-134.14,-17.29]];
root_frame_paths = [[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65],[66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,116,117,118,119,120,121,122,123,124,125,126,127,128,129,130,131,132,133,134,135,136,137,138,139,140,141,142,143,144,145,146,147,148,149,150,151,152,153,154,155,156,157,158,159,160,161,162,163,164,165,166,167,168,169,170,171,172,173,174,175,176,177],[178,179,180,181,182,183,184,185,186,187,188,189,190,191,192,193,194,195,196,197,198,199,200,201,202,203,204,205,206,207,208,209],[210,211,212,213,214,215,216,217,218,219,220,221,222,223,224,225,226,227,228,229,230,231,232,233,234,235,236,237,238,239,240,241,242,243],[244,245,246,247,248,249,250,251,252,253,254,255,256,257,258,259,260,261,262,263,264,265,266,267,268,269,270,271,272,273,274,275],[276,277,278,279,280,281,282,283,284,285,286,287,288,289,290,291,292,293,294,295,296,297,298,299,300,301,302,303,304,305,306,307,308,309,310,311,312,313,314,315,316,317,318,319,320,321,322,323,324,325,326,327,328,329,330,331,332,333],[334,335,336,337,338,339,340,341,342,343,344,345,346,347,348,349,350,351,352,353,354,355,356,357,358,359,360,361,362,363],[364,365,366,367,368,369,370,371,372,373,374,375,376,377,378,379,380,381,382,383,384,385,386,387,388,389,390,391,392,393,394,395,396],[397,398,399,400,401,402,403,404,405,406,407,408,409,410,411,412,413,414,415,416,417,418,419,420,421,422,423,424,425,426,427,428,429,430],[431,432,433,434,435,436,437,438,439,440,441,442,443,444,445,446,447,448,449,450,451,452,453,454,455,456,457,458,459,460,461,462,463,464]];
module root_frame(s) { mirror([s < 0 ? 1 : 0, 0, 0]) translate([80 - root_frame_t, 0, 0]) rotate([90, 0, 90]) linear_extrude(height = root_frame_t) polygon(points = root_frame_pts, paths = root_frame_paths); }
root_frame_t = 1.2;
module gear_strap() {   // v5.31 SB: PA6-CF, four M3 x 8, print standing on its rear edge (ends and middle in one line there, no support). Takes the side pull of both wheel legs across the belly and closes the wire slot; the tongues hold the wire up against the saddle.
    // Two carbon strips 1 x 5 x 157 mm are glued side by side into the groove on the outside.
    difference() {
        union() {
            intersection() { depth_band(-1, -gear_cap_t, 0); union() { for (s = [0, 1]) mirror([s, 0, 0]) gear_belt(66.5, 78.5, 12, 0); translate([-67, gear_slot_y - 12, -150]) cube([134, gear_strap_w, 150]); } }
            for (s = [0, 1]) intersection() { mirror([s, 0, 0]) translate([67.5, gear_slot_y - gear_wire_d/2, -60]) cube([11, gear_wire_d, 60 + gear_run_z - gear_wire_d/2 - 0.1]); outer(); }
        }
        intersection() { depth_band(-1, -gear_cap_t - 1, -gear_cap_t + strip_t + 0.05); translate([-79, gear_slot_y - strip_w/2, -150]) cube([158, strip_w, 150]); }
        for (s = [-1, 1], p = gear_cap_screws) translate([s*p[0], p[1], -60]) cylinder(h = 60, d = 3.4, $fn = 20);
    }
}


// v5.25 MD: one-piece PETG cross rib with the tube block in its centre, glued into C2 from below. v5.24 had only the double LW-PLA skin of a 0.3 mm slit here (limit 60 N with drag;
// the simulated landings in 5 m/s wind gave up to 200 N). It also replaces lead in the nose.
nose_rib_t = 1.2; nose_rib_x = 79.9; nose_rib_y = 32; nose_rib_top = 2; nose_flange = 17;   // plate, half span, half length, top (floor of the steering pocket), half size of the belly flange
module nose_rib_env(c = 0) {
    py = nose_pivot[1]; h = 60 + nose_rib_top;
    intersection() { union() {
        hx = c > 0 ? 80.01 : nose_rib_x;      // the slot is open at the C2 / I2 joints, the plate ends are glued to the wing panels too
        translate([-hx, py - nose_rib_t/2 - c, -60]) cube([2*hx, nose_rib_t + 2*c, h + c]);
        translate([-nose_rib_t/2 - c, py - nose_rib_y - c, -60]) cube([nose_rib_t + 2*c, 2*(nose_rib_y + c), h + c]);
        translate([-nose_boss/2 - c, py - nose_boss/2 - c, -60]) cube([nose_boss + 2*c, nose_boss + 2*c, h + c]);
        intersection() { depth_band(-1, -1, 1.2 + c); translate([-nose_flange - c, py - nose_flange - c, -300]) cube([2*(nose_flange + c), 2*(nose_flange + c), 300]); }   // belly flange, flush
        } translate([-80.01, -700, -300]) cube([160.02, 1400, 600]); }
}
module nose_rib_cuts() { nose_rib_env(0.15); }
module nose_rib() {   // PETG 100 %, print upside down (flat top on the bed), support under the two belly flanges. v5.30: glued between C2a and C2b
    difference() {
        intersection() { nose_rib_env(); outer(); }
        translate([nose_pivot[0], nose_pivot[1], -80]) cylinder(h = 90, d = nose_tube_d, $fn = 24);
        hull() { translate([14, 333, -10]) sphere(d = 10.6, $fn = 16); translate([14, 250, -13]) sphere(d = 10.6, $fn = 16); }      // battery leads pass through
        hull() { translate([14, 250, -13]) sphere(d = 10.6, $fn = 16); translate([14, 86, -2]) sphere(d = 10.6, $fn = 16); }
        translate([-24.3, 190, 0.7]) cube([12.6, 24, 12]);      // signal tunnel
        dowel_cuts();                                          // v5.30 RA
    }
}
NOSE_FRAME = [[[[20.000, 17.850], [20.015, 17.851], [20.029, 17.853], [20.044, 17.856], [20.057, 17.861], [20.071, 17.868], [20.083, 17.875], [20.095, 17.884], [20.106, 17.894], [20.116, 17.905], [20.125, 17.917], [20.132, 17.929], [20.139, 17.943], [20.144, 17.956], [20.147, 17.971], [20.149, 17.985], [20.150, 18.000], [20.150, 59.087], [20.196, 59.076], [20.977, 58.897], [20.977, 57.422], [20.978, 57.408], [20.980, 57.393], [20.984, 57.379], [20.988, 57.366], [20.994, 57.353], [21.002, 57.340], [21.010, 57.328], [21.020, 57.318], [21.030, 57.308], [21.042, 57.299], [21.054, 57.291], [21.067, 57.285], [21.080, 57.280], [21.094, 57.276], [21.137, 57.266], [21.190, 57.254], [21.484, 57.186], [23.592, 56.704], [25.486, 56.270], [25.742, 56.211], [25.839, 56.189], [25.854, 56.186], [25.869, 56.185], [25.884, 56.185], [25.899, 56.187], [25.913, 56.191], [25.927, 56.195], [25.941, 56.202], [25.954, 56.209], [25.966, 56.218], [25.977, 56.228], [25.987, 56.239], [25.997, 56.251], [26.004, 56.263], [26.011, 56.277], [26.016, 56.291], [26.020, 56.305], [26.022, 56.320], [26.023, 56.335], [26.023, 57.742], [26.238, 57.693], [26.958, 57.481], [26.972, 57.478], [26.986, 57.476], [27.001, 57.475], [27.016, 57.476], [27.030, 57.478], [27.044, 57.482], [27.058, 57.487], [27.071, 57.493], [27.084, 57.501], [27.096, 57.510], [27.106, 57.520], [27.116, 57.530], [27.125, 57.542], [27.132, 57.555], [27.139, 57.568], [27.144, 57.582], [27.147, 57.596], [27.149, 57.611], [27.150, 57.625], [27.150, 59.925], [35.401, 57.503], [36.820, 57.086], [37.799, 56.798], [39.948, 56.008], [39.954, 56.006], [49.519, 52.933], [52.691, 51.698], [60.165, 48.769], [66.037, 46.019], [69.490, 44.389], [76.958, 40.225], [77.617, 39.854], [79.850, 38.379], [79.850, 2.450], [14.650, 2.450], [14.650, 17.850]], [[76.015, 6.231], [76.029, 6.233], [76.044, 6.236], [76.058, 6.241], [76.071, 6.248], [76.083, 6.255], [76.095, 6.264], [76.106, 6.274], [76.116, 6.285], [76.125, 6.297], [76.132, 6.309], [76.139, 6.322], [76.144, 6.336], [76.147, 6.351], [76.149, 6.365], [76.150, 6.380], [76.150, 36.308], [76.149, 36.322], [76.147, 36.337], [76.143, 36.351], [76.138, 36.365], [76.132, 36.379], [76.124, 36.391], [76.116, 36.403], [76.106, 36.414], [76.095, 36.424], [76.083, 36.433], [75.692, 36.691], [75.683, 36.696], [75.149, 36.997], [75.149, 36.997], [67.802, 41.094], [67.793, 41.099], [64.464, 42.670], [64.463, 42.671], [58.709, 45.365], [58.700, 45.369], [51.344, 48.252], [51.344, 48.252], [48.285, 49.443], [48.277, 49.446], [38.824, 52.483], [38.671, 52.536], [36.642, 53.281], [36.632, 53.284], [35.776, 53.536], [34.360, 53.952], [30.103, 55.198], [30.088, 55.201], [30.073, 55.203], [30.058, 55.204], [30.042, 55.203], [30.027, 55.200], [30.013, 55.196], [29.998, 55.190], [29.985, 55.183], [29.972, 55.175], [29.960, 55.165], [29.949, 55.154], [29.733, 54.913], [29.455, 54.660], [29.294, 54.539], [29.283, 54.530], [29.273, 54.520], [29.264, 54.509], [29.256, 54.497], [29.053, 54.166], [28.821, 53.860], [28.560, 53.578], [28.272, 53.324], [27.960, 53.100], [27.627, 52.908], [27.277, 52.751], [26.913, 52.629], [26.539, 52.543], [26.158, 52.496], [25.774, 52.487], [25.391, 52.515], [25.009, 52.583], [24.916, 52.605], [24.660, 52.663], [24.033, 52.807], [24.019, 52.809], [24.004, 52.810], [23.989, 52.810], [23.974, 52.808], [23.959, 52.805], [23.945, 52.800], [23.932, 52.794], [23.919, 52.786], [23.907, 52.778], [23.895, 52.768], [23.885, 52.757], [23.876, 52.745], [23.868, 52.732], [23.862, 52.719], [23.857, 52.705], [23.853, 52.690], [23.851, 52.675], [23.850, 52.660], [23.850, 18.004], [23.831, 17.623], [23.776, 17.249], [23.684, 16.882], [23.557, 16.527], [23.395, 16.185], [23.201, 15.861], [22.976, 15.558], [22.722, 15.278], [22.442, 15.024], [22.139, 14.799], [21.815, 14.605], [21.473, 14.443], [21.118, 14.316], [20.751, 14.224], [20.377, 14.169], [19.996, 14.150], [18.500, 14.150], [18.485, 14.149], [18.471, 14.147], [18.456, 14.144], [18.443, 14.139], [18.429, 14.132], [18.417, 14.125], [18.405, 14.116], [18.394, 14.106], [18.384, 14.095], [18.375, 14.083], [18.368, 14.071], [18.361, 14.057], [18.356, 14.044], [18.353, 14.029], [18.351, 14.015], [18.350, 14.000], [18.350, 6.305], [18.351, 6.290], [18.353, 6.276], [18.356, 6.262], [18.361, 6.248], [18.368, 6.234], [18.375, 6.222], [18.384, 6.210], [18.394, 6.199], [18.405, 6.189], [18.417, 6.180], [18.429, 6.173], [18.443, 6.167], [18.457, 6.162], [18.471, 6.158], [18.485, 6.156], [18.500, 6.155], [76.000, 6.230]]],
  [[[-79.850, 38.379], [-78.003, 39.595], [-78.002, 39.596], [-77.617, 39.854], [-71.438, 43.290], [-71.437, 43.290], [-69.490, 44.389], [-64.199, 46.860], [-64.199, 46.861], [-60.165, 48.769], [-56.246, 50.291], [-56.245, 50.291], [-49.519, 52.933], [-47.526, 53.569], [-47.526, 53.569], [-39.954, 56.006], [-39.948, 56.008], [-38.290, 56.616], [-38.289, 56.617], [-37.799, 56.798], [-37.378, 56.921], [-29.604, 59.200], [-29.604, 59.200], [-26.238, 60.193], [-25.596, 60.340], [-20.195, 61.575], [-20.162, 61.583], [-17.150, 62.273], [-17.150, 59.961], [-17.149, 59.946], [-17.147, 59.931], [-17.143, 59.917], [-17.138, 59.903], [-17.132, 59.889], [-17.124, 59.877], [-17.115, 59.865], [-17.105, 59.854], [-17.093, 59.844], [-17.081, 59.835], [-17.068, 59.828], [-17.055, 59.822], [-17.041, 59.817], [-17.026, 59.813], [-17.011, 59.812], [-16.996, 59.811], [-16.981, 59.812], [-16.967, 59.815], [-16.274, 59.974], [-16.124, 60.008], [-16.023, 60.031], [-16.023, 58.624], [-16.022, 58.609], [-16.020, 58.595], [-16.016, 58.580], [-16.011, 58.566], [-16.004, 58.553], [-15.997, 58.540], [-15.987, 58.528], [-15.977, 58.517], [-15.966, 58.507], [-15.954, 58.498], [-15.941, 58.491], [-15.927, 58.485], [-15.913, 58.480], [-15.899, 58.477], [-15.884, 58.475], [-15.869, 58.474], [-15.854, 58.476], [-15.839, 58.478], [-15.743, 58.500], [-15.659, 58.519], [-14.085, 58.880], [-11.731, 59.287], [-11.520, 59.324], [-11.185, 59.382], [-11.102, 59.396], [-11.087, 59.399], [-11.073, 59.404], [-11.059, 59.410], [-11.046, 59.418], [-11.034, 59.426], [-11.023, 59.436], [-11.013, 59.447], [-11.004, 59.459], [-10.996, 59.472], [-10.989, 59.485], [-10.984, 59.500], [-10.980, 59.514], [-10.978, 59.529], [-10.977, 59.544], [-10.977, 61.018], [-10.913, 61.029], [-10.654, 61.073], [-10.582, 61.086], [-10.525, 61.096], [-10.150, 61.160], [-10.150, 18.000], [-10.149, 17.985], [-10.147, 17.971], [-10.144, 17.956], [-10.139, 17.943], [-10.132, 17.929], [-10.125, 17.917], [-10.116, 17.905], [-10.106, 17.894], [-10.095, 17.884], [-10.083, 17.875], [-10.071, 17.868], [-10.057, 17.861], [-10.044, 17.856], [-10.029, 17.853], [-10.015, 17.851], [-10.000, 17.850], [-8.150, 17.850], [-8.150, 2.450], [-11.850, 2.450], [-11.850, 11.000], [-11.851, 11.015], [-11.853, 11.029], [-11.856, 11.044], [-11.861, 11.057], [-11.868, 11.071], [-11.875, 11.083], [-11.884, 11.095], [-11.894, 11.106], [-11.905, 11.116], [-11.917, 11.125], [-11.929, 11.132], [-11.943, 11.139], [-11.956, 11.144], [-11.971, 11.147], [-11.985, 11.149], [-12.000, 11.150], [-24.000, 11.150], [-24.015, 11.149], [-24.029, 11.147], [-24.044, 11.144], [-24.057, 11.139], [-24.071, 11.132], [-24.083, 11.125], [-24.095, 11.116], [-24.106, 11.106], [-24.116, 11.095], [-24.125, 11.083], [-24.132, 11.071], [-24.139, 11.057], [-24.144, 11.044], [-24.147, 11.029], [-24.149, 11.015], [-24.150, 11.000], [-24.150, 2.450], [-79.850, 2.450]], [[-27.985, 6.151], [-27.971, 6.153], [-27.956, 6.156], [-27.943, 6.161], [-27.929, 6.168], [-27.917, 6.175], [-27.905, 6.184], [-27.894, 6.194], [-27.884, 6.205], [-27.875, 6.217], [-27.868, 6.229], [-27.861, 6.243], [-27.856, 6.256], [-27.853, 6.271], [-27.851, 6.285], [-27.850, 6.300], [-27.850, 10.996], [-27.831, 11.377], [-27.776, 11.751], [-27.684, 12.118], [-27.557, 12.473], [-27.395, 12.815], [-27.201, 13.139], [-26.976, 13.442], [-26.722, 13.722], [-26.442, 13.976], [-26.139, 14.201], [-25.815, 14.395], [-25.473, 14.557], [-25.118, 14.684], [-24.751, 14.776], [-24.377, 14.831], [-23.996, 14.850], [-12.639, 14.850], [-12.624, 14.851], [-12.609, 14.853], [-12.595, 14.857], [-12.581, 14.862], [-12.567, 14.868], [-12.554, 14.876], [-12.542, 14.885], [-12.531, 14.896], [-12.521, 14.907], [-12.513, 14.919], [-12.505, 14.932], [-12.499, 14.946], [-12.494, 14.960], [-12.491, 14.975], [-12.489, 14.990], [-12.489, 15.005], [-12.490, 15.020], [-12.493, 15.035], [-12.497, 15.049], [-12.503, 15.063], [-12.510, 15.076], [-12.518, 15.089], [-12.528, 15.101], [-12.538, 15.111], [-12.722, 15.278], [-12.976, 15.558], [-13.201, 15.861], [-13.395, 16.185], [-13.557, 16.527], [-13.684, 16.882], [-13.776, 17.249], [-13.831, 17.623], [-13.850, 18.004], [-13.850, 54.950], [-13.851, 54.965], [-13.853, 54.980], [-13.857, 54.994], [-13.862, 55.008], [-13.868, 55.022], [-13.876, 55.034], [-13.885, 55.046], [-13.895, 55.057], [-13.907, 55.067], [-13.919, 55.076], [-13.932, 55.083], [-13.945, 55.089], [-13.959, 55.094], [-13.974, 55.098], [-13.989, 55.099], [-14.004, 55.100], [-14.019, 55.099], [-14.033, 55.096], [-14.833, 54.913], [-14.916, 54.894], [-15.009, 54.872], [-15.391, 54.805], [-15.774, 54.776], [-16.158, 54.785], [-16.539, 54.833], [-16.913, 54.918], [-17.277, 55.040], [-17.627, 55.198], [-17.960, 55.389], [-18.272, 55.614], [-18.560, 55.867], [-18.821, 56.149], [-19.053, 56.455], [-19.253, 56.782], [-19.283, 56.844], [-19.290, 56.858], [-19.299, 56.870], [-19.308, 56.881], [-19.319, 56.892], [-19.331, 56.901], [-19.399, 56.950], [-19.687, 57.204], [-19.948, 57.486], [-20.116, 57.707], [-20.125, 57.718], [-20.136, 57.728], [-20.147, 57.737], [-20.159, 57.745], [-20.171, 57.752], [-20.184, 57.757], [-20.198, 57.762], [-20.212, 57.765], [-20.226, 57.766], [-20.241, 57.766], [-20.255, 57.765], [-20.269, 57.763], [-24.770, 56.733], [-25.297, 56.612], [-25.306, 56.610], [-28.557, 55.651], [-28.563, 55.650], [-36.337, 53.371], [-36.630, 53.285], [-36.640, 53.282], [-37.006, 53.146], [-37.016, 53.142], [-38.673, 52.535], [-38.822, 52.484], [-46.392, 50.047], [-46.401, 50.044], [-48.274, 49.446], [-48.284, 49.443], [-54.892, 46.848], [-54.906, 46.842], [-58.697, 45.369], [-58.707, 45.365], [-62.616, 43.516], [-62.634, 43.508], [-67.790, 41.100], [-67.801, 41.094], [-69.619, 40.068], [-69.640, 40.056], [-75.680, 36.697], [-75.691, 36.691], [-75.944, 36.521], [-75.968, 36.505], [-76.082, 36.430], [-76.094, 36.421], [-76.105, 36.411], [-76.116, 36.400], [-76.124, 36.388], [-76.132, 36.375], [-76.138, 36.362], [-76.143, 36.348], [-76.147, 36.334], [-76.149, 36.319], [-76.150, 36.304], [-76.150, 6.300], [-76.149, 6.285], [-76.147, 6.271], [-76.144, 6.256], [-76.139, 6.243], [-76.132, 6.229], [-76.125, 6.217], [-76.116, 6.205], [-76.106, 6.194], [-76.095, 6.184], [-76.083, 6.175], [-76.071, 6.168], [-76.057, 6.161], [-76.044, 6.156], [-76.029, 6.153], [-76.015, 6.151], [-76.000, 6.150], [-28.000, 6.150]]]];   // v5.30 RA: [outline, hole] in x, z: 4 mm wide ring along the skin above nose_rib
module nose_frame() {   // v5.30 RA: PETG, two pieces, closes the joint C2a / C2b above nose_rib
    for (f = NOSE_FRAME) translate([0, 202.6, 0]) rotate([90, 0, 0]) linear_extrude(1.2) difference() { polygon(f[0]); polygon(f[1]); }
}
module nose_bump() {   // v5.27 PC: TPU 95A pad on the belly: the nose wheel runs against it at the end of its travel (45 mm)
    intersection() { depth_band(-1, -2.5, 0); translate([-11, 153, -300]) cube([22, 32, 300]); }
}
module nose_plate() { difference() { translate([-7.4, nose_pivot[1] - 9.7, 2]) cube([21.5, 19.4, 1.2]); translate([0, nose_pivot[1], -5]) cylinder(h = 20, d = nose_tube_d, $fn = 24); } }   // v5.25 MD: PETG, glued on the pocket floor and on the top of nose_rib (goes in through the steering hatch)
module pi_tray() {   // v5.27 PD: PETG. 58 x 23 mm hole pattern of the Pi Zero size, M2.5 x 5 screws into the posts (2.1 mm holes)
    difference() {
        union() { translate([-35.8, pi_y - 15.8, 18]) cube([71.6, 31.6, 1.2]);
            for (sx = [-1, 1], sy = [-1, 1]) translate([sx*29 - 1.25, pi_y + sy*11.5, 18]) cylinder(h = 4.4, d = 5.4, $fn = 28); }
        for (sx = [-1, 1], sy = [-1, 1]) translate([sx*29 - 1.25, pi_y + sy*11.5, 17]) cylinder(h = 10, d = 2.1, $fn = 18);
        translate([-9.5, pi_y - 17, 17]) cube([19, 7, 5]);                                      // camera cable
        translate([vent_pi[0] - vent_pi[2]/2, pi_y - vent_pi[3]/2 + 3, 17]) cube([vent_pi[2], 14, 5]);   // air
        translate([-24, pi_y - 7, 17]) cube([36, 14, 5]);                                       // air and weight, UBEC leads
    }
}
module battery_floor() { translate([-22.7, 260, -15]) cube([45.4, 148, 0.6]); }   // v5.24 LC: PETG sheet glued on the bay floor (the bare 0.45 mm floor bends under the battery in a hard landing)
// v5.29 RC: battery_bar holds the pack down (before: only the friction of the foam blocks; under the skin bridge the pack was caught at one end only).  PETG.
// In: straight down through the nose hatch at y 342 (tabs in the open rear half of the rails), press the 40 x 18 x 3 mm EVA pad down 1 mm, slide 13 mm forward to the stop.  One strip of tape behind it.
// The stop is at the front, so a hard landing pushes the bar against it.  Two bar_rail, glued into the walls of C1.
bar_y1 = bar_y + bar_w/2;                // front edge of bar and tabs
module bar_rail_env(sd, g = 0) { w = 1.2;
    mirror([sd < 0 ? 1 : 0, 0, 0]) translate([23 - (g > 0 ? 0.1 : 0), bar_y1 - bar_tab - bar_slide - 0.6 - w - g, bar_z - 0.25 - w - g]) cube([bar_e + 0.4 + w + g + (g > 0 ? 0.1 : 0), bar_tab + bar_slide + 0.9 + 2*w + 2*g, bar_t + 0.5 + 2*w + 2*g]); }
module bar_rail(sd) { y0 = bar_y1 - bar_tab - bar_slide - 0.6; difference() { bar_rail_env(sd);
    mirror([sd < 0 ? 1 : 0, 0, 0]) { translate([22, y0, bar_z - 0.25]) cube([bar_e + 1.4, bar_tab + bar_slide + 0.9, bar_t + 0.5]);
        translate([22, y0, bar_z]) cube([bar_e + 1.4, bar_slide + 0.3, 20]);                                                  // open for the way down
        translate([22, y0 + bar_slide + 0.3, bar_z + bar_t + 0.25]) rotate([45, 0, 0]) translate([0, -0.9, -0.9]) cube([bar_e + 1.4, 1.8, 1.8]); } } }     // lead-in under the roof
module battery_bar() { difference() { union() { translate([-22.6, bar_y - bar_w/2, bar_z]) cube([45.2, bar_w, bar_t]); translate([-23 - bar_e, bar_y1 - bar_tab, bar_z]) cube([46 + 2*bar_e, bar_tab, bar_t]);
            for (y = [bar_y - 6, bar_y + 6]) translate([-22, y - 0.8, bar_z + bar_t - 0.01]) cube([44, 1.6, 2.2]); }               // two ribs
        for (x = [-12, 0, 12]) translate([x, bar_y, bar_z - 1]) cylinder(h = 10, d = 8, $fn = 32); } }                              // lighter, finger holes
// v5.29 RD: snap-in clip for an electrolytic capacitor, PETG, base glued to the wall of the bay.  z = axis of the capacitor, the wall is at y = -(d/2 + 1.3)
module cap_clip(d) { r = d/2 + 0.1; t = 1.2; linear_extrude(height = 10) difference() {
        union() { circle(r = r + t, $fn = 64); translate([-r, -r - t]) square([2*r, t + 1.0]); }
        circle(r = r, $fn = 64); polygon([[0, 0], [2*d*cos(30), 2*d*sin(30)], [0, 3*d], [-2*d*cos(30), 2*d*sin(30)]]); } }
module bays() {
    // nose: battery, ballast pocket, airspeed sensor (all open into the nose hatch)
    translate([0, batt_y, batt_z]) cube([batt_w, batt_l, batt_h], center = true);
    translate([-23, 316.5, 28]) cube([46, 14.5, bay_ceiling - 28]);                                   // v5.29 RB
    translate([lead_x0, lead_y0, lead_z0]) cube([-22.9 - lead_x0, lead_y1 - lead_y0, lead_z1 - lead_z0]);     // v5.29 RA: from the signal tunnel along the left wall ..
    translate([lead_x0, 402, lead_z0]) cube([-18 - lead_x0, lead_y1 - 402, 9]);                       // .. round the corner into the pocket of the video transmitter
    for (sd = [1, -1]) translate([sd*112.5 - 6, 59.5, 7.5]) cube([12, 12, 13]);     // v5.29 RF: the lead tunnel opens straight into the ESC bay (before: only a 4 x 6 mm slit into the bore of the motor leads)
    translate([-51, -82.75, 21.5]) cube([15, 12.5, 6.8]); translate([-42, -82.75, 21.5]) cube([6, 12.5, 20]);     // v5.29 RE: room to pull the micro SD card of the Pi out to the left, open to the hatch
    for (sd = [1, -1]) { bar_rail_env(sd, 0.15); mirror([sd < 0 ? 1 : 0, 0, 0]) translate([22.9, bar_y1 - bar_tab - 0.3 - bar_slide - 0.6, bar_z]) cube([bar_e + 0.4 + 0.1, bar_slide + 0.6, 40]); }   // v5.29 RC, open upwards to the nose hatch over the rear half
    // v5.0: O4 Pro transmission module pocket, opens into the battery bay below z = vtx_z0 + vtx_h (battery stops on the wall above),
    // coax / pitot-tube channel up to the nose hatch floor, cooling inlet / outlet slots in the nose bottom
    translate([0, vtx_y, vtx_z0 + vtx_h/2]) cube([vtx_w, vtx_l, vtx_h], center = true);
    translate([0, vtx_y + vtx_l/2 - 6.5, (vtx_z0 + vtx_h + 25.5)/2 - 0.5]) cube([10, 8, 25.5 - vtx_z0 - vtx_h + 1], center = true);
    // v5.7 AD: single-pass VTX cooling — widened 22 x 5 mm (110 mm2) 30 deg forward ram-air inlet (fits inside 24 mm tray gap)
    translate([0, vtx_y + vtx_l/2 - 4.5 + 7.5, vtx_z0 + 0.5 - 13]) rotate([30, 0, 0]) cube([22, 5, 30], center = true);
    // v5.7 AD: 20 x 14 mm top exhaust vent shifted 2 mm aft to y 416..430 (5.0 mm wall to battery bay, 7.5 mm wall to coax channel)
    translate([0, 423, 17.5]) cube([20, 14, 16], center = true);
    // v5.8 AH: v5.6 rear-bottom intake restored (y 415..419, 4.0 mm wall to the battery bay); with the louvres it takes air in
    prism(0, vtx_y - vtx_l/2 + 7.5, 24, 7, -80, vtx_z0 + 0.5);   // v5.23 KG: rear bottom slot 18 x 4 -> 24 x 7 mm (y 415 .. 422), now the exhaust under belly_scoop
    // v5.5 W: pocket widened to 37 mm over y=411..440 (z -2..10) -> 1.75 mm side gaps, front corner wall restored 1.87 -> 4.27 mm
    translate([0, 425.5, (-2 + vtx_z0 + vtx_h)/2]) cube([vtx_w + 2, 29, vtx_z0 + vtx_h + 2], center = true);
    // v5.1: dedicated vertical pitot silicone-tube channel at y=451..459 (3 mm solid wall ahead of VTX pocket)
    for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0]) ant_port();                  // v5.12 AV
    translate([0, 455, 11]) cube([11, 8, 29], center = true);                      // v5.10 AP: widened 8 -> 11 mm (two 4.5 mm tubes)
    translate([-6.5, 437.5, 13]) cube([13, 21.5, 12.6]);                          // v5.10 AP: slot + coax riser joined under the camera seat (x +-6.5, y 437.5..459, z 13..25.6)
    difference() { camera_blister(); main_body(); }   // blister belongs to the nose cover
    // camera module pocket (+3 mm behind for the coax) and conical lens window
    cam_frame() translate([0, -3, 0]) cube([cam_dim[0] + 0.8, cam_dim[1] + 0.8 + 6, cam_dim[2] + 0.8], center = true);
    lens_window();
    // pitot tube bore through the nose tip into the VTX pocket
    translate([0, pitot_y0, 0]) rotate([-90, 0, 0]) cylinder(h = 80, d = pitot_d, $fn = 24);
    // avionics
    hull() { translate([0, gps_pos[1] + 11, gps_pos[2] + 5]) sphere(d = 10, $fn = 16); translate([0, -198, 9.6]) sphere(d = 10, $fn = 16); }      // v5.26 NE: GPS cable over the aft spar to the rudder servo bay
    hull() { translate([0, -198, 9.6]) sphere(d = 10, $fn = 16); translate([0, -131, 4]) sphere(d = 10, $fn = 16); }   // v5.28 QH: 8 -> 10 mm, a JST-GH 6-pin plug needs 9.7
    // v5.18 DA: battery-lead riser groove in the rear wall (two 12 AWG leads from the XT60 on the pack top to the tunnel mouth)
    translate([8, 253.4, -15]) cube([12, 4.7, 44.5]);   // v5.26 ND: at the new rear wall
    translate([-20, 318, 29]) cube([14, 12, 5]);         // v5.26 ND: signal wires pass between the pack and the skin bridge at y 319..329
    // v5.0: battery power tunnel to the FC/PDB, kept 27 mm below the GPS (x = 14)
    hull() { translate([14, 260, -10]) sphere(d = 10, $fn = 16); translate([14, 250, -12.7]) sphere(d = 10, $fn = 16); }
    hull() { translate([14, 250, -12.7]) sphere(d = 10, $fn = 16); translate([14, 86, -2]) sphere(d = 10, $fn = 16); }
    // v5.5 X: steerable nose gear at y=202 (brass-tube bore + single-arm steering pocket x=-7..18, y=192..212 + EMAX ES08MA II)
    translate([nose_pivot[0], nose_pivot[1], -80]) cylinder(h = 82, d = nose_tube_d, $fn = 20);
    translate([-8, nose_pivot[1] - 11, 2]) cube([22.5, 23.5, 27.6]);   // v5.28 QD: room for steer_arm +-38 deg
    translate([-11, 180, 18]) cube([26, 14, 12]);
    steer_servo_plate(0.15);
    //             // v5.5 X: +-38.7 deg sweep, 8.0 mm to GPS bay
    translate(steer_servo_pos) cube([13, 24, 24], center = true);                      // 4th EMAX ES08MA II upright
    translate([-13, 148.5, 2]) cube([17, 33, 10]);      // v5.28.1 QJ: lead of the steering servo to the signal tunnel (v5.28 had no opening here): a servo plug (8 mm) goes through, 4.5 mm free at both ends of the case
    // v5.28 QD: the push rod runs in the open hatch, slot removed
    //                        // straight pushrod slot servo (162) -> arm (202)
    // v5.0: main gear grooves, flush clamp seats, insert pockets
    for (s = [-1,1]) { main_gear_cuts(s); belly_strip_cut(s); }
    nose_rib_cuts();   // v5.25 MD
    for (v = [vent_fc]) translate([v[0] - v[2]/2, v[1] - v[3]/2, -60]) cube([v[2], v[3], 60 + v[4]]);                      // v5.24 LD
    translate([lidar_pos[0] - lidar_l/2, lidar_pos[1] - lidar_w/2, -60]) cube([lidar_l, lidar_w, 60 + lidar_top]);                        // v5.24 LE: pocket of the TFmini-S, looks down
    hull() { translate([-12, lidar_pos[1] - 2, lidar_top - 2]) sphere(d = 6, $fn = 12); translate([-16, 88, 7]) sphere(d = 6, $fn = 12); }   // its cable to the FC bay
    for (s = [-1, 1]) translate([s*vent_esc[0] - vent_esc[2]/2, vent_esc[1] - vent_esc[3]/2, -60]) cube([vent_esc[2], vent_esc[3], 60 + vent_esc[4]]);
    translate([0, 56, 16])  cube([50, 72, 25], center = true);       // v5.3: enlarged FC bay (y=20..92, z=3.5..28.5, 1.4 mm above main spar)
    hull() { translate([14, 86, -2]) sphere(d = 10, $fn = 16); translate([14, 84, 8]) sphere(d = 10, $fn = 16); } // power tunnel riser into FC bay
    // ESCs
    for (s = [-1,1]) translate([s*nacelle_x, 100, 22]) cube([30, 60, 16], center = true);
    // v5.27 PD: Pi bay
    translate([-36.5, pi_y - 16.5, 18]) cube([73, 33, 60]);
    translate([-9, pi_y - 5, 8.5]) cube([18, 10, 10]);        // v5.28 QF: only the wires pass here, the 5 V UBEC stands above the flight controller since v5.28.1 (QK)
    //                                       // 5 V 3 A UBEC under the tray, next to the wiring tunnel
    translate([vent_pi[0] - vent_pi[2]/2, vent_pi[1] - vent_pi[3]/2, -60]) cube([vent_pi[2], vent_pi[3], 60 + 18.1]);
    translate([cam_down[0] - cam_down[2]/2, cam_down[1] - cam_down[3]/2, -60]) cube([cam_down[2], cam_down[3], 60 + cam_down[4]]);
    translate([-9, pi_y - 16.5, cam_down[4] - 6]) cube([18, 5, 18 - cam_down[4] + 7]);         // flat cable of the camera
    // v5.28 QC: no servo here any more, the wiring of both wings and of the GPS meets under this hatch
    translate([0, rudder_servo_y, 4]) cube([13, 24, 24], center = true);
    // elevon servos (bottom access)
    for (s = [-1,1], ex = [eservo_x, eservo2_x]) translate([s*ex - eservo_w/2, eservo_y - eservo_l/2, eservo_top - eservo_h]) cube([eservo_w, eservo_l, eservo_h]);
    // v5.28 QH: servo leads run ahead of the bays (v5.27: through the arm of the inner servo), 9 mm: a servo plug needs 8.0
    for (s = [-1,1]) { for (p = [[[518, -212, 9], [507, -202, 11]], [[507, -202, 11], [392, -202, 11]], [[403, -212, 9], [392, -202, 11]], [[392, -202, 11], [286, -195, 11.2]]]) hull() for (e = p) translate([s*e[0], e[1], e[2]]) sphere(d = 9, $fn = 16);
        for (ex = [eservo_x, eservo2_x]) translate([s*(ex - 18) - 2.5, eservo_y - eservo_l/2, 3.4]) cube([5, eservo_l, 10]); }      // the lead passes behind the case
    horn_slots(); rod_slots();


    // internal wiring tunnels (closed top)
    translate([-18, 221, 6]) cube([12, 262, 10], center = true);          // v5.1: shifted to x=-18 (clears nose gear & 22.8 mm from power tunnel)
    translate([0, -33, 4]) cube([12, 162, 10], center = true);            // rudder servo -> FC
    for (s = [-1,1]) {
        // elevon servo -> rudder servo bay, routed over the aft spar (v4.4 tunnel ran through it)
        hull() { translate([s*286, -195, 11.2]) sphere(d = 10, $fn = 16);
                 translate([0, rudder_servo_y, 2]) sphere(d = 10, $fn = 16); }   // three servo leads per side
        hull() { translate([s*nacelle_x, 64, 10]) sphere(d = 9, $fn = 16);
                 translate([s*20, 64, 10]) sphere(d = 9, $fn = 16); }      // ESC -> FC
        // motor wires: ESC bay -> nacelle front -> along thrust axis to motor
        hull() { translate([s*nacelle_x, 85, 20]) sphere(d = motor_wire_d, $fn = 12);
                 translate([s*nacelle_x, nacelle_front_y, nacelle_front_z]) sphere(d = motor_wire_d, $fn = 12); }
        hull() { translate([s*nacelle_x, nacelle_front_y, nacelle_front_z]) sphere(d = motor_wire_d, $fn = 12);
                 translate([s*nacelle_x, motor_face_y - 1, axis_z(motor_face_y - 1)]) sphere(d = motor_wire_d, $fn = 12); }
    }
    // v4.5: motor mount face holes (cross pattern) + centre hole
    for (s = [-1,1]) motor_mount_holes(s);
    // v5.28 QC: the Bowden channels are gone, each rudder has its own servo
    // carbon spars, CG dimples
    translate([0, 45, -2])   rotate([0,90,0]) cylinder(h = main_spar_len, d = main_spar_d, center = true, $fn = 24);
    translate([0, -195, aft_spar_z]) rotate([0,90,0]) cylinder(h = aft_spar_len, d = aft_spar_d, center = true, $fn = 24);
    for (s = [-1,1]) translate([s*cg_dimple_x, cg_dimple_y, cg_dimple_z]) sphere(r = cg_dimple_r, $fn = 20);
}


// ---------------------------------------------------------------------------
// Elevon: 3-sided gap + leading-edge bevel (apex on straight hinge axis)
module elevon_cuts() {
    ye = elevon_hinge_y - elevon_gap/2;
    a_up = 90 - elevon_up_max - bevel_margin;
    a_dn = 90 - elevon_dn_max - 1.0;   
    for (s = [-1,1]) {
        translate([s*(elevon_x_in + elevon_x_out)/2, elevon_hinge_y, 0])
            cube([elevon_x_out - elevon_x_in, elevon_gap, 80], center = true);
        for (xe = [elevon_x_in, elevon_x_mid, elevon_x_out])
            translate([s*xe, elevon_hinge_y - 60, 0]) cube([elevon_gap, 120, 80], center = true);
        // bevel wedges (top & bottom) removed from the elevon nose
        for (k = [[a_up, 1], [a_dn, -1]]) hull() {
            for (xz = [[elevon_x_in - 1, ZC_IN], [elevon_x_out + 1, ZC_OUT]]) {
                translate([s*xz[0], ye, xz[1]]) cube([0.01, 0.01, 0.01], center = true);
                translate([s*xz[0], ye, xz[1] + k[1]*30]) cube([0.01, 0.01, 0.01], center = true);
                translate([s*xz[0], ye - 30/tan(k[0]), xz[1] + k[1]*30]) cube([0.01, 0.01, 0.01], center = true);
            }
        }
    }
}
module elevon_panel_region(s, x0, x1) { translate([s > 0 ? x0 : -x1, -700, -30]) cube([x1 - x0, 700 + elevon_hinge_y, 80]); }   // v5.22 JA
// v5.22 JC: control horns (print 2 + 2, PA6-CF, flat on the plate; left side mirrored). Horn hole 18 mm below the hinge axis, servo-arm hole 8 mm = 2.25 : 1 (v5.21 1.6 : 1): a servo that runs to any angle cannot move a panel more than 26 deg from the linkage neutral
horn_t = 2.4; horn_arm = 18; horn_hole_d = 1.2;   // 2026-12-23: 2.0 -> 1.2, then drill through by hand with a 1.5 mm drill (fit for the 1.5 mm wire)
function horn_x(k) = (k == 0 ? eservo_x : eservo2_x) + 13;
module horn_plate(k, grow = 0) {   // plate in the y-z plane at x = horn_x(k); the tab goes 7 mm into the elevon
    x = horn_x(k); zh = hinge_zc(x); y0 = elevon_hinge_y;
    translate([x - (horn_t + grow)/2, 0, 0]) rotate([90, 0, 90]) linear_extrude(height = horn_t + grow) offset(delta = grow/2)
        polygon([[y0 - 5.5, surf_z(x, y0 - 5.5, -1) + 7], [y0 - 21, surf_z(x, y0 - 21, -1) + 5], [y0 - 21, surf_z(x, y0 - 21, -1) - 0.6], [y0 - 3.4, zh - horn_arm - 3.4], [y0 + 1.5, zh - horn_arm - 3.4], [y0 + 3.4, zh - horn_arm - 1.0], [y0 + 3.0, zh - horn_arm + 2.6], [y0 - 5.5, surf_z(x, y0 - 5.5, -1) - 0.6]]);
}
// v5.22 JC: travel stop for a servo that runs away. A slotted PA6-CF guide is bonded to the lower skin; two wheel collars with 1.5 mm bore (set screw + thread
// locker) on the push rod, one on each side of the guide, are set on the bench so that the panel stops 1 .. 1.5 deg after each endpoint
// (24 deg up / 12 deg down -> stops at about 25.5 / 13.4 deg).
// Without stops the panel can reach 31 deg up or 21 deg down; the other three panels cannot land the aircraft then (simulation on ArduPlane 4.7.3).
guide_y = -271; guide_t = 3; guide_w = 14; rod_in = 2.8;   // 2026-12-23: y -266 -> -271, rod 2.2 -> 2.8 mm inboard of the horn plane (bend radius 0.8 mm)
module rod_guide(k) { x = horn_x(k) - rod_in; zs = surf_z(x, guide_y, -1);
    difference() {
        union() {
            translate([x - guide_w/2, guide_y - guide_t/2, zs - 9.5]) cube([guide_w, guide_t, 11]);
            intersection() { translate([x - 12, guide_y - 12, -40]) cube([24, 24, 80]); translate([0, 0, -1.4]) main_body(); } }
        main_body();
        rod_slot(k, 2.7); translate([x - 1.35, guide_y - 5, -60]) cube([2.7, 10, 55.5]);     // v5.28 QB: open at the bottom, so the servo comes out with its rod
        for (e = [-1, 1]) translate([x - 3.6, guide_y + (e > 0 ? guide_t/2 : -20), -30]) cube([7.2, 20 - (e > 0 ? guide_t/2 : guide_t/2), 60]); } }   // room for the collars
// v5.32 TD: PA6-CF sleeve, 8 pieces, glued on the sanded rod with 30 min epoxy on both sides of rod_guide (v5.31: 8 steel wheel collars, 0.9 g each).
// Bore 1.3 mm in the model, open it with a 1.5 mm drill.  Same outside as the collars.
module rod_stop() { difference() { cylinder(h = 5, d = 5.0, $fn = 32); translate([0, 0, -1]) cylinder(h = 7, d = 1.3, $fn = 20); } }
module elevon_horn(k) {
    x = horn_x(k); zh = hinge_zc(x);
    difference() {
        union() { horn_plate(k);
            intersection() { translate([x - 6, elevon_hinge_y - 22, -40]) cube([12, 15.5, 80]); difference() { translate([0, 0, -1.4]) main_body(); main_body(); } } }   // 1.4 mm flange glued on the lower skin
        translate([x - 10, elevon_hinge_y, zh - horn_arm]) rotate([0, 90, 0]) cylinder(h = 20, d = horn_hole_d, $fn = 20);
    }
}
// v5.22 JC: push rod (1.5 mm music wire, hole to hole 63.9 mm) runs 2.8 mm inboard of the horn plane (slots below are centred at 2.2 mm, checked for 2.8); envelope for -24 .. +15 deg with 1 mm clearance
rod_env = [[-26, -37.1], [-15, -12.8], [-5, 7.7], [7, 33.4], [15, 53.9]];   // v5.28 QB: rod 65.1 mm hole to hole, shaft at z 9
//   // [elevon deg, servo arm deg]
module rod_slot(k, dr = 3.5) { x = horn_x(k) - rod_in; zh = hinge_zc(x); zs = eservo_shaft_z;
    for (e = rod_env) hull() {
        translate([x, elevon_hinge_y + horn_arm*sin(e[0]), zh - horn_arm*cos(e[0])]) sphere(d = dr, $fn = 12);
        translate([x, eservo_shaft_y + 8*sin(e[1]), zs - 8*cos(e[1])]) sphere(d = dr, $fn = 12); } }
module collar_pocket(k) { x = horn_x(k) - rod_in; translate([x - 3.6, -283, -30]) cube([7.2, 31.5, 30 + 2.0]); }   // wheel collars, 5.2 mm diameter at most
module rod_slots() { for (s = [-1, 1], k = [0, 1]) mirror([s < 0 ? 1 : 0, 0, 0]) { rod_slot(k); collar_pocket(k); } }
module horn_slots() { for (s = [-1, 1], k = [0, 1]) mirror([s < 0 ? 1 : 0, 0, 0]) horn_plate(k, 0.25); }
module elevon_region(s) {
    translate([s > 0 ? elevon_x_in : -elevon_x_out, -700, -30]) cube([elevon_x_out - elevon_x_in, 700 + elevon_hinge_y, 80]);
}


// ---------------------------------------------------------------------------
// Rudder: hinge gap + root relief; rudder region = everything aft of the hinge plane
function root_hinge(s) = [s*fin_x, fin_y_le - fin_c_root*(1 - rudder_frac), fin_z0 + 12];
function tip_hinge(s)  = [s*fin_x + s*fin_height*sin(fin_cant), fin_y_le - fin_le_sweep_dy - fin_c_tip*(1 - rudder_frac), fin_z0 + fin_height*cos(fin_cant) + 2];
module rudder_cuts() {
    for (s = [-1,1]) {
        hull() { translate(root_hinge(s)) cube([16, rudder_gap, 1.5], center = true);
                 translate(tip_hinge(s))  cube([16, rudder_gap, 1.5], center = true); }
        translate([s*fin_x, fin_y_le - fin_c_root*(1 - rudder_frac/2) - 4, fin_z0 + 12])
            cube([16, fin_c_root*rudder_frac + 12, 1.5], center = true); // v5.14 BG: shifted aft -4 mm so forward edge is unchanged, TE sliver eliminated
    }
}
module rudder_region(s) {   // forward face lies exactly on the hinge-slot center line
    d = tip_hinge(s) - root_hinge(s);
    hull() {
        translate(root_hinge(s) + [-20, -150, 0]) cube([40, 150, 0.01]);
        translate(root_hinge(s) + 1.1*d + [-20, -150, 0]) cube([40, 150, 0.01]);
    }
}
module fin_skin_region(s) {   // fin material standing outside the wing, excluding rudder
    difference() { intersection() { fins(); translate([s > 0 ? 0 : -700, -700, -300]) cube([700, 1400, 600]); }
                   main_body(); rudder_region(s); }
}



// ===========================================================================
// v5.28 QA: hinges.  Printed PA6-CF leaves and one 1.0 mm GLASS fibre rod per hinge line (no carbon or steel: the rod lies parallel to antenna ANT2, 20 mm away).  Pull the rod out at the wing tip / fin top and the surface comes off.
//   Print them standing on their edge (hinge axis vertical, brim 4 mm): the hole comes out round and the pull runs along the layers.  Clear the hole with a 1.1 mm drill.
//   hinge_leaf_w: 2 knuckles, glued into the wing / fin.  hinge_leaf_s: 1 knuckle, glued into the elevon / rudder.  Local frame: x = hinge axis, +y = wing side.
HG_PIN = 1.0; HG_OD = 3.2; HG_T = 1.0; HG_L = 10.8; HG_W = 8.2;
EH_X = [350, 409, 484, 506, 552, 655];                      // stations along the elevons (x), three per panel
RH_S = [22, 100, 172];                                       // stations along the rudder axis, measured from its lower end
function eh_z(x) = ZC_IN + (ZC_OUT - ZC_IN)*(x - elevon_x_in)/(elevon_x_out - elevon_x_in);
EH_A = atan((ZC_OUT - ZC_IN)/(elevon_x_out - elevon_x_in));
module eh_frame(x) { translate([x, elevon_hinge_y, eh_z(x)]) rotate([0, -EH_A, 0]) children(); }
RH_D = tip_hinge(1) - root_hinge(1); RH_U = RH_D/norm(RH_D);
module rh_frame(q) { p = root_hinge(1) + RH_U*q; multmatrix([[0, 0, -1, p[0]], [RH_U[1], RH_U[2], 0, p[1]], [RH_U[2], -RH_U[1], 0, p[2]], [0, 0, 0, 1]]) children(); }   // right-hand fin: local x = up the axis, y = forward, z = inboard
module hg_cyl(d, h, x = 0) { translate([x, 0, 0]) rotate([0, 90, 0]) cylinder(h = h, d = d, center = true, $fn = 32); }
module hinge_leaf_w() { difference() {
        union() { for (m = [-1, 1]) { hg_cyl(HG_OD, 2.4, m*2.9); translate([m*2.9 - 1.2, 0, -HG_T/2]) cube([2.4, 3, HG_T]); }
            translate([-HG_W/2, 2.1, -HG_T/2]) cube([HG_W, HG_L - 2.1, HG_T]); }
        hg_cyl(HG_PIN + 0.1, 20); for (m = [-1, 1]) translate([m*2.2, 7, -2]) cylinder(h = 4, d = 1.8, $fn = 16); } }
module hinge_leaf_s() { difference() {
        union() { hg_cyl(HG_OD, 2.8); translate([-1.4, -3, -HG_T/2]) cube([2.8, 3, HG_T]);
            translate([-HG_W/2, -HG_L, -HG_T/2]) cube([HG_W, HG_L - 2.1, HG_T]); }
        hg_cyl(HG_PIN + 0.1, 20); for (m = [-1, 1]) translate([m*2.2, -7, -2]) cylinder(h = 4, d = 1.8, $fn = 16); } }
module hinge_pocket() { hg_cyl(3.9, HG_W + 0.6); translate([-HG_W/2 - 0.15, -HG_L - 0.3, -HG_T/2 - 0.1]) cube([HG_W + 0.3, 2*HG_L + 0.6, HG_T + 0.2]); }
module hinge_cuts() { for (sd = [0, 1]) mirror([sd, 0, 0]) {
        for (x = EH_X) eh_frame(x) hinge_pocket();
        for (q = RH_S) rh_frame(q) hinge_pocket();
        eh_frame(673) hg_cyl(1.5, 20);                       // way in for the elevon rod through the wing tip
        rh_frame(-2.5) hg_cyl(1.5, 6); } }                   // lower end stop of the rudder rod

// v5.28 QB / QC: PETG servo cradles.  Bonded to the roof and the end walls of the bay after the linkage is lined up; the servo slides in from below with its ears in the two slots,
// two servo_tab with M2 x 6 countersunk screws close them.  Local frame: x along the shaft (0 = middle of the ears), y along the case, z = 0 at the shaft.
module servo_cradle(bl, el, w, lb) { zr = w/2 + 0.3; zb = -w/2 - 0.25; difference() {
        union() { translate([-3.9, -lb/2, zr]) cube([9.1, lb, 0.9]);
            for (m = [-1, 1]) { translate([-2.4, m > 0 ? bl/2 + 0.2 : -lb/2, zb]) cube([4.8, lb/2 - bl/2 - 0.2, zr - zb + 0.1]);        // post with the slot for the ear
                translate([3.3, m*(bl/2 + 0.2 + lb/2)/2, zb]) cylinder(h = 7.5, d = 3.8, $fn = 24); translate([1.5, m*(bl/2 + 0.2 + lb/2)/2 - 1.9, zb]) cube([1.8, 3.8, 7.5]); } }     // screw boss
        for (m = [-1, 1]) { translate([-0.95, m > 0 ? 0 : -el/2 - 0.3, zb - 1]) cube([1.9, el/2 + 0.3, zr - zb + 1]);
            translate([3.3, m*(bl/2 + 0.2 + lb/2)/2, zb - 1]) cylinder(h = 7.8, d = 1.6, $fn = 16); } } }
module servo_tab() { difference() { translate([-2.4, -2.5, 0]) cube([7.8, 5.0, 1.4]); translate([3.3, 0, -1]) cylinder(h = 4, d = 2.2, $fn = 20); translate([3.3, 0, -0.01]) cylinder(h = 1.0, d1 = 4.1, d2 = 2.2, $fn = 24); } }   // head side z 0
ES_BL = 23; ES_EL = 32; ES_W = 11.5; ES_LB = 34.8;           // EMAX ES08MA II
module eservo_cradle_at(k) { translate([(k == 0 ? eservo_x : eservo2_x) + 0.8, eservo_y, eservo_shaft_z]) servo_cradle(ES_BL, ES_EL, ES_W, ES_LB); }
module rservo_cradle_at() { translate([RS_X, RS_Y, RS_Z]) rotate([0, 0, 180]) servo_cradle(RS_BL, RS_EL, RS_W, RS_LB); }
// rudder linkage: horn hole on the hinge axis, 14.5 mm inboard; rod env = [rudder deg (+ = trailing edge to the right), arm deg (+ = forward)]
RHN_S = 11; RHN_W = 14.5; RHN_T = 2.4;
rrod_env = [[-36, 52.3], [-18, 28.8], [0, 5.7], [18, -17.8], [36, -43.7]];
module rudder_horn_2d(g = 0) { offset(delta = g) polygon([[1.3, -7], [1.3, -16], [-3.8, -16], [-17.7, -1.8], [-17.7, 1.4], [-15.9, 3.2], [-13.1, 3.2], [-4.2, -6.6]]); }
module rudder_horn_plate(g = 0) { rh_frame(RHN_S) translate([-RHN_T/2 - g/2, 0, 0]) rotate([0, 90, 0]) linear_extrude(height = RHN_T + g) rudder_horn_2d(g/2); }
module rudder_horn() { difference() { union() { rudder_horn_plate();
            intersection() { rh_frame(RHN_S) translate([-5.5, -18.5, -1]) cube([11, 13.3, 14]); difference() { translate([-1.4, 0, 0]) fins(); fins(); }
                translate([280, -400, fin_z0 + 13.4]) cube([40, 60, 60]); } }
        rh_frame(RHN_S) translate([0, 0, RHN_W]) hg_cyl(1.2, 20); } }                            // drill to 1.5 mm by hand
function rh_rot(a, v) = let(u = RH_U) v*cos(a) + cross(u, v)*sin(a) + u*(u*v)*(1 - cos(a));      // about the hinge axis
function rhole(a) = root_hinge(1) + RH_U*RHN_S + rh_rot(a, [-RHN_W, 0, 0]);
function rarm(b) = [RS_ROD, RS_SY + RS_ARM*sin(b), RS_Z + RS_ARM*cos(b)];
module rudder_drive_cuts() { for (sd = [0, 1]) mirror([sd, 0, 0]) {
        translate([RB_X0, RB_Y0, 0]) cube([RB_X1 - RB_X0, RB_Y1 - RB_Y0, RB_TOP]);
        translate([RS_ROD - 2.3, RS_SY - 11.5, RS_Z]) cube([6, 24.2, 14]);                          // the arm comes up to the top skin
        intersection() { for (e = rrod_env) hull() { translate(rhole(e[0])) sphere(d = 3.7, $fn = 12); translate(rarm(e[1])) sphere(d = 3.7, $fn = 12); } translate([290.5, -345, -20]) cube([15.2, 100, 60]); }
        rudder_horn_plate(0.25);
        hull() { translate([323.5, -253, 8.6]) sphere(d = 9, $fn = 16); translate([323.5, -200, 10.5]) sphere(d = 9, $fn = 16); }   // servo lead to the wing trunk
    } }
// v5.28 QE: fin joint.  A PA6-CF blade 3.0 mm thick, 28 mm wide, stands on the lower wing skin and reaches 30 mm into the fin.  It is as wide as that because the side load goes into the 0.45 mm skins in their own plane.
FK_Y0 = -316.5; FK_Y1 = -288.5; FK_T = 3.0;
module fin_key(g = 0) { difference() { translate([fin_x - FK_T/2 - g, 0, 0]) rotate([90, 0, 90]) linear_extrude(height = FK_T + 2*g) offset(delta = g)
            polygon([[FK_Y0 + 3, surf_z(fin_x, FK_Y0 + 3, -1) + 0.8], [FK_Y1 - 4, surf_z(fin_x, FK_Y1 - 4, -1) + 0.8], [FK_Y1, 12], [FK_Y1, 21], [FK_Y1 - 9, 43], [FK_Y0 + 8, 43], [FK_Y0, 21], [FK_Y0, 12]]);
        if (g == 0) for (z = [6.5, 28, 37]) translate([fin_x - 5, (FK_Y0 + FK_Y1)/2, z]) rotate([0, 90, 0]) cylinder(h = 10, d = 5, $fn = 24); } }   // glue holes
module fin_joint_cuts() { for (sd = [0, 1]) mirror([sd, 0, 0]) fin_key(0.12); }

// v5.28 QD: nose steering.  Servo on the centre line, both arms 10 mm to the right, rod of 1.0 mm music wire, 31.4 mm hole to hole, with a U bend in the middle (5 mm wide, 10 mm high, upwards).
// The U is a spring and a fuse: a rigid rod put up to 0.53 N m on the servo (stall 0.20) when the nose wheel touched down in a slip; with the U 0.28 N m at most, and the wire bends before the servo gears break.  steer_arm: PA6-CF, 4.05 mm bore, M3 x 8 set screw, square nut from the top.
// Fixed to the shaft on the bench; shaft, steer_arm, rod (Z-bend at both ends) and servo arm go in together from above, the yoke is clamped on from below.  Its foot stands on nose_plate and holds the leg.
module steer_arm() { py = nose_pivot[1]; difference() {
        union() { translate([0, py, 3.4]) cylinder(h = 18, d = 6.6, $fn = 36);
            hull() { translate([0, py, 18.5]) cylinder(h = 9.1, d = 8.6, $fn = 36); translate([-4.6, py - 8.4, 18.5]) cube([9.2, 8, 9.1]); }
            hull() { translate([0, py, steer_z - 1.5]) cylinder(h = 3, d = 8.6, $fn = 36); translate([10, py, steer_z - 1.5]) cylinder(h = 3, d = 5.6, $fn = 28); } }
        translate([0, py, 0]) cylinder(h = 40, d = 4.05, $fn = 28);
        translate([0, py, 23]) rotate([90, 0, 0]) cylinder(h = 12, d = 3.2, $fn = 20);
        translate([-2.85, py - 6.3, 23 - 2.85]) cube([5.7, 2.4, 20]);                             // square nut M3 (5.5 x 1.8 .. 2.4)
        translate([10, py, 0]) cylinder(h = 40, d = 1.0, $fn = 16); } }                          // drill to 1.1 mm
module steer_servo_plate(g = 0) { py = steer_servo_pos[1]; difference() {                         // PETG, bonded flush into the hatch floor (z 18); servo screws go down into it
        union() { translate([-9 - g, py - 16.6 - g, 16.4 - g]) cube([18 + 2*g, 33.2 + 2*g, 1.6 + g + (g > 0 ? 0.1 : 0)]);
            for (m = [-1, 1]) translate([-4 - g, py + (m > 0 ? 12.1 : -16.6) - g, 10.4 - g]) cube([8 + 2*g, 4.5 + 2*g, 6.5 + g]); }
        if (g == 0) { translate([-6.05, py - 11.9, 0]) cube([12.1, 23.8, 40]); for (m = [-1, 1]) translate([0, py + m*13.95, 9]) cylinder(h = 12, d = 1.6, $fn = 16); } } }
// v5.28 QG: alignment holes for 1.75 mm filament pins, 11.5 mm long, in the glue joints between two panels: [x, y, z, axis]
DOWELS = [[-60.3, 298, 3.4, 1], [59.7, 298, 3.4, 1], [-66, 78, 11.2, 1], [66, 78, 11.2, 1], [-66, -142, -13.3, 1], [66, -142, -13.3, 1], [-66, -362, -0.8, 1], [66, -362, -0.8, 1], [80, 208, 6.6, 0], [-80, 208, 6.6, 0], [80, -12, 9.8, 0], [-80, -12, 9.8, 0], [80, -348, -1.2, 0], [-80, -348, -1.2, 0], [105, 222, 1.1, 1], [-105, 222, 1.1, 1], [94, 2, 9.8, 1], [-94, 2, 9.8, 1], [274, 2, 0.8, 1], [-274, 2, 0.8, 1], [94, -218, 0.9, 1], [-94, -218, 0.9, 1], [274, -218, 8.9, 1], [-274, -218, 8.9, 1], [290, -166, 10.2, 0], [-290, -166, 10.2, 0], [290, -14, 2.2, 0], [-290, -14, 2.2, 0], [290, -349.9, 9.2, 0], [-290, -349.9, 9.2, 0], [290, -233.9, 9.2, 0], [-290, -233.9, 9.2, 0], [304, -180, 9.8, 1], [-304, -180, 9.8, 1], [484, -180, 8.8, 1], [-484, -180, 8.8, 1], [500, -102, -1.9, 0], [-500, -102, -1.9, 0], [500, -253.2, 10.1, 0], [-500, -253.2, 10.1, 0], [546, -245, 10.9, 1], [-546, -245, 10.9, 1], [666, -245, 6.9, 1], [-666, -245, 6.9, 1],
  [73, 202, -19, 1], [-73, 202, -19, 1]];   // v5.30 RA: through nose_rib
module dowel_cuts() { for (d = DOWELS) translate([d[0], d[1], d[2]]) rotate(d[3] == 0 ? [0, 90, 0] : [90, 0, 0]) cylinder(h = 12.4, d = 2.0, center = true, $fn = 16); }
module v528_cuts() { hinge_cuts(); rudder_drive_cuts(); fin_joint_cuts(); dowel_cuts(); }


// v5.20 GG: nose ballast reference body (lead / tungsten putty, NOT printed; for fit checks and the mass model)
module nose_ballast(sx) {
    translate([sx*nose_ballast_xc - nose_ballast_w/2, nose_ballast_yc - nose_ballast_l/2, nose_ballast_z0])
        cube([nose_ballast_w, nose_ballast_l, nose_ballast_h]);
}


// ---------------------------------------------------------------------------
module vtx_tray_dji() {   // v5.23 KG: PETG rails (print 2 mirrored pieces, one file) for the DJI O4 Pro module: 3.5 mm air gap below and 2.5 mm above it, 28 mm open centre
    L = vtx_l - 0.6; w = vtx_w - 0.6; g = 33.9;
    for (sx = [-1, 1]) translate([sx > 0 ? 14 : -w/2, 0, 0]) {
        translate([0, -L/2, 0]) cube([w/2 - 14, L, 3.5]);
        for (sy = [-1, 1]) translate([0, sy > 0 ? g/2 : -L/2, 0]) cube([w/2 - 14, (L - g)/2, 6.5]);
    }
}
module vtx_tray_hdz() {   // v5.26 NG: PETG rails for the HDZero Race V3 (print the two mirrored pieces, one file). 20 mm open centre, the ram air passes above and below the board. Board on 1 mm silicone tape, heat sink 14 x 14 x 6 on the video chip
    L = vtx_l - 0.6; w = vtx_w - 0.6; hx = vtx_hdz[0] + 0.4; hy = vtx_hdz[1] + 0.4; yf = L/2 - 0.8;
    for (sx = [-1, 1]) mirror([sx < 0 ? 1 : 0, 0, 0]) {
        difference() { translate([10.4, -L/2, 0]) cube([w/2 - 10.4, L, hdz_rail]);
            translate([12.0, -L/2 + 4, -1]) cube([w/2 - 12.0 - 1.4, L - 8, hdz_rail - 0.4]); }            // hollow from below: 1.4 mm walls
        for (dy = [-L/2 + 1, yf - 7]) translate([hx/2, dy, hdz_rail - 0.01]) cube([1.4, 6, 4.5]);          // side fences
        translate([10.4, yf - 0.01, hdz_rail - 0.01]) cube([4.4, 0.8, 4.0]);                               // front stop
        translate([10.4, yf - hy - 1.2, hdz_rail - 0.01]) cube([3.0, 1.2, 3.5]);                           // rear stop
    }
}
// v5.23 KD: antenna stalk. The foot is the v5.12 port plug; the arm rises outside the cover (the cover still lifts straight up) and holds the
// antenna upright, so the element is above the battery and the camera instead of beside them. The same outline serves both systems.
stalk_top = 62; stalk_x0 = 34.0; stalk_x1 = 40.0;      // arm axis at z 0 and at the top
module stalk_sec(x, z, a, b) { translate([x, 421, z]) scale([a/b, 1, 1]) cylinder(h = 0.01, d = b, $fn = 48); }
module antenna_stalk(s = 1, d = ant_coax_d, tube = 3.6) {
    xz = function(z) stalk_x0 + (stalk_x1 - stalk_x0)*z/stalk_top;
    mirror([s < 0 ? 1 : 0, 0, 0]) difference() {
        union() {
            intersection() { union() {
                translate([18.7, 416.15, 0.15]) cube([8.65, 9.7, 6.7]);
                translate([27.15, 415.15, -0.85]) cube([20, 11.7, 8.7]);
                for (ry = [417.5, 424.5], rz = [-0.15, 6.85]) translate([19.2, ry - 0.3, rz]) cube([7.6, 0.6, 0.3]); }
                outer(); }
            difference() {
                union() {
                hull() { translate([28.4, 415.15, -0.85]) cube([0.8, 11.7, 8.7]); stalk_sec(xz(-0.85), -0.85, 6.4, 13); stalk_sec(xz(7.85), 7.85, 6.4 - 0.13, 13 - 0.5); }   // faired foot
                hull() { stalk_sec(xz(-0.85), -0.85, 6.4, 13); stalk_sec(xz(stalk_top), stalk_top, 5.4, 9); }
                }
                for (dx = [0, 0.2]) translate([dx, 0, 0]) full_airframe_v5_15();   // 0.2 mm off the skin
            }
        }
        translate([17, 421 - (d - 0.1)/2, 3.5]) cube([stalk_x0 - 17, d - 0.1, 12]);                            // plug slot (from the top)
        translate([17, 421, 3.5]) rotate([0, 90, 0]) cylinder(h = stalk_x0 - 17, d = d + 0.1, $fn = 16);         // bore
        translate([stalk_x0 - 5, 421 - (d + 0.1)/2, 2.8]) cube([20, d + 0.1, 10.5]);                           // bend window: the coax turns up with R >= 5 mm
        for (k = [0:15]) { z0 = 8 + k*(stalk_top - 8)/16; z1 = 8 + (k + 1)*(stalk_top - 8)/16 + 0.01; w = z1 > stalk_top - 14 ? tube : d + 0.1; g = z1 > stalk_top - 14 ? tube - 0.4 : d - 0.1;
            hull() { translate([xz(z0), 421, z0]) cylinder(h = 0.01, d = w, $fn = 20); translate([xz(z1), 421, z1]) cylinder(h = 0.01, d = w, $fn = 20); }
            hull() { translate([xz(z0), 421 - g/2, z0]) cube([8, g, 0.01]); translate([xz(z1), 421 - g/2, z1]) cube([8, g, 0.01]); } }   // groove open to the outside
        for (z = [18, 36, 55]) translate([xz(z), 421, z]) difference() { cylinder(h = 2.8, d = 30, center = true); scale([(6.4 - 1.4 - 0.9*z/62)/(13 - 1.4 - 3.6*z/62), 1, 1]) cylinder(h = 4, d = 13 - 1.4 - 3.6*z/62, center = true, $fn = 48); }   // three 0.7 mm grooves for 2.5 mm cable ties
        translate([25, 419.5, -1.5]) cube([4, 3, 1.65]);
    }
}
module antenna_blank(s = 1) {   // v5.23 KD: closes the port that is not used (HDZero has one antenna)
    mirror([s < 0 ? 1 : 0, 0, 0]) difference() {
        intersection() { union() {
            translate([18.7, 416.15, 0.15]) cube([8.65, 9.7, 6.7]); translate([27.15, 415.15, -0.85]) cube([20, 11.7, 8.7]);
            for (ry = [417.5, 424.5], rz = [-0.15, 6.85]) translate([19.2, ry - 0.3, rz]) cube([7.6, 0.6, 0.3]); } outer(); }
        translate([25, 419.5, -1.5]) cube([30, 3, 1.65]); }
}
module belly_scoop() {   // v5.23 KG: PETG, glued under the nose. Front lip rams air into the 22 x 5 mm inlet, the rear hood covers the 24 x 7 mm slot and opens backwards (suction)
    w = 22/2; t = 1.4; cy = vtx_y + vtx_l/2 + 3; cz = vtx_z0 - 12.5;
    difference() {
        union() {
            translate([0, cy, cz]) rotate([30, 0, 0]) {
                translate([-w - t, -2.5 - t, -17.5]) cube([2*w + 2*t, t, 14]);                                         // lip = the rear wall of the inlet, 6 mm longer
                for (sx = [-1, 1]) hull() { translate([sx > 0 ? w : -w - t, -2.5 - t, -17.5]) cube([t, 1, 14]); translate([sx > 0 ? w : -w - t, 5, -11]) cube([t, 1, 9]); }   // side walls
            }
            difference() {                                                                                          // hood over the rear slot, open at the back
                hull() { translate([-12 - t, 424.5, -34.5]) cube([24 + 2*t, 1.2, 14]); translate([-12 - t, 411.5, -41.5]) cube([24 + 2*t, 1, 20]); }
                hull() { translate([-12, 422.5, -33.4]) cube([24, 1, 14]); translate([-12, 411, -40.1]) cube([24, 0.8, 20]); }
            }
            intersection() { difference() { translate([0, 0, -1.9]) main_body(); }  translate([-17, 411.5, -45]) cube([34, 50, 45]); }   // 1.9 mm glue flange (1.2 .. 1.6 mm across the slope)
        }
        main_body();
        translate([0, cy, cz]) rotate([30, 0, 0]) cube([2*w, 5, 60], center = true);
        translate([-12, 411, -33.6]) cube([24, 11, 20]);         // slot stays open
        hull() { translate([-12, 422.5, -33.4]) cube([24, 1, 14]); translate([-12, 411, -40.1]) cube([24, 0.8, 20]); }
    }
}
module airspeed_mount() {   // v5.28 QF: PETG, glued on the nose floor (z 25) just ahead of the exhaust vent (y 416 .. 430).  The sensor stands upright and the battery passes behind it
    difference() {
        union() { for (m = [-1, 1]) translate([m > 0 ? 8.8 : -12.5, 430.4, 25]) cube([3.7, 4.4, 5.6]);
            translate([-12.5, 430.4, 25]) cube([25, 4.4, 1.4]);
            for (m = [-1, 1]) translate([m > 0 ? 7.2 : -12.5, 434.7, 25]) cube([5.3, 4.6, 1.4]); }
        translate([-10.7, 431.6, 26.4]) cube([21.4, 1.7, 30]); }
}
module airspeed_tray() {    // v5.28 QF: carrier for a 20 x 20 mm board (Matek ASPD-4525 / MS4525DO, 15 mm M2.5 holes), slides in from above, no tools.  The nose cover (0.6 mm above the tongue) keeps it down
    difference() { union() { translate([-10.45, 431.75, 26.6]) cube([20.9, 1.4, 25.2]); translate([-4, 431.75, 50]) cube([8, 1.4, 6.2]);
            for (a = [-7.5, 7.5], b = [-7.5, 7.5]) translate([a, 433.1, 41 + b]) rotate([-90, 0, 0]) cylinder(h = 1.2, d = 4.6, $fn = 24); }
        for (a = [-7.5, 7.5], b = [-7.5, 7.5]) translate([a, 430, 41 + b]) rotate([-90, 0, 0]) cylinder(h = 10, d = 2.1, $fn = 18);
        translate([-4.5, 430, 36.5]) cube([9, 10, 9]); translate([-6, 430, 26]) cube([12, 10, 3]); }
}
module nose_tray_stop() {
    // v5.9 AN: post on the cover_nose underside, 0.4 mm behind the tray rear edge (y 391.0), fused to the spine wall and roof
    translate([6.0, 387.6, 32.5]) cube([4.2, 3.0, 24.5]);   // z 32.5..57.0 (cover shell here z 56.0..59.1; spine wall at x 10.2 z 49.5..57.8)
}
module ant_port() {   // v5.12 AV: right-hand port (mirrored for the left)
    translate([18.0, 416, 0]) cube([9.0, 10, 7]);                                  // x 18.0..27.0 (opens into the pocket at x 18.5)
    translate([27.0, 415, -1]) cube([20, 12, 9]);                                  // counterbore x 27.0 .. outside
}
module antenna_clip(s = 1) {   // v5.12 AW: print 2 (s = 1 right, s = -1 left)
    mirror([s < 0 ? 1 : 0, 0, 0]) difference() {
        intersection() {
            union() {
                translate([18.7, 416.15, 0.15]) cube([8.65, 9.7, 6.7]);           // inner plug (inner face 0.2 mm outside the pocket wall)
                translate([27.15, 415.15, -0.85]) cube([20, 11.7, 8.7]);          // counterbore part, seats on the x 27.0 step
                for (ry = [417.5, 424.5], rz = [-0.15, 6.85]) translate([19.2, ry - 0.3, rz]) cube([7.6, 0.6, 0.3]);   // 4 crush ribs: 0.15 mm press fit in the 10 x 7 port
            }
            outer();                                                               // flush with the skin
        }
        translate([17, 421 - (ant_coax_d - 0.1)/2, 3.5]) cube([40, ant_coax_d - 0.1, 10]);   // side-entry cable slot (from the top face)
        translate([17, 421, 3.5]) rotate([0, 90, 0]) cylinder(h = 40, d = ant_coax_d + 0.1, $fn = 16);   // cable bore
        translate([25, 419.5, -1.5]) cube([30, 3, 1.65]);                          // pry notch at the bottom edge (flush side)
    }
}
module battery_spacer_front() {
    // v5.10 AQ/AR: PETG, glued to the battery-bay front wall (y = 411). Pack front face at y 407.2 (pack 74 mm, 0.2 mm play).
    //              Top seal plate z 22..29.5 over the full bay width; side legs x +-20.5..23 down to the floor (z -15)
    //              close the 1.3 mm side slots. The VTX pocket opening (x +-18.5, z -6..10) stays clear, so the module
    //              still slides in from the battery bay. Under the plate the 3.8 mm gap is a dead end off the pocket.
    difference() {
        union() {
            translate([-23, 407.2, 22]) cube([46, 3.8, 7.5]);
            for (s = [-1, 1]) translate([s > 0 ? 20.5 : -23, 407.2, -15]) cube([2.5, 3.8, 37]);
        }
        translate([-16.5, 407.0, 21]) cube([4, 3.0, 10]);                          // VTX cable groove 4 x 2.8 mm, open to the pack, 1.0 mm web at the wall
        for (m = [0, 1]) mirror([m, 0, 0]) hull() {                               // outer top corners follow the cover side slope (>= 0.4 mm clearance)
            translate([20.6, 406, 29.5]) cube([0.01, 6, 0.01]); translate([24, 406, 24.74]) cube([0.01, 6, 0.01]); translate([24, 406, 31]) cube([0.01, 6, 0.01]);
        }
    }
}
module battery_spacer_rear() {
    // v5.10 AQ: PETG pad glued to the battery-bay rear wall (y = 329), x -10..6, z 4..24: clear of the signal tunnel
    //           mouth (x -24..-12, z 1..11) and the power tunnel mouth (x 14, z -10, d 10). Pack rear face at y 406.8 - pack_len.
    assert(pack_len <= 75.5, "pack longer than 75.5 mm: rear wire gap would be < 2.3 mm");
    translate([-10, 329, 4]) cube([16, 77.8 - pack_len, 20]);   // v5.11 AT
}
ANT1_EL = [[[316.194, -335.5, 45.0], [322.194, -335.5, 45.0]], [[316.194, -335.5, 48.0], [322.194, -335.5, 48.0]], [[316.194, -335.5, 51.0], [322.194, -335.5, 51.0]], [[316.194, -335.5, 54.0], [322.194, -335.5, 54.0]], [[316.194, -335.5, 57.0], [322.194, -335.5, 57.0]], [[316.194, -335.5, 60.0], [322.194, -335.5, 60.0]], [[316.194, -335.5, 63.0], [322.193, -335.5, 63.0]], [[316.194, -335.5, 66.0], [322.194, -335.5, 66.0]], [[316.194, -335.5, 69.0], [322.194, -335.5, 69.0]], [[316.194, -335.5, 72.0], [322.194, -335.5, 72.0]], [[316.194, -335.5, 75.0], [322.194, -335.5, 75.0]], [[316.193, -335.5, 78.0], [322.194, -335.5, 78.0]], [[316.194, -335.5, 81.0], [322.194, -335.5, 81.0]], [[316.194, -335.5, 84.0], [322.194, -335.5, 84.0]], [[316.194, -335.5, 87.0], [322.194, -335.5, 87.0]], [[316.194, -335.5, 90.0], [322.194, -335.5, 90.0]], [[316.194, -335.5, 93.0], [322.194, -335.5, 93.0]], [[316.194, -335.5, 96.0], [322.194, -335.5, 96.0]], [[316.194, -335.5, 99.0], [322.194, -335.5, 99.0]], [[316.194, -335.5, 102.0], [322.194, -335.5, 102.0]], [[316.194, -335.5, 105.0], [322.194, -335.5, 105.0]], [[316.194, -335.5, 108.0], [322.194, -335.5, 108.0]], [[316.194, -335.5, 111.0], [322.194, -335.5, 111.0]]];
ANT1_COAX = [[[317.76, -330.5, 78.0], [321.76, -330.5, 78.0]], [[317.785, -329.666, 78.0], [321.785, -329.666, 78.001]], [[317.809, -328.832, 78.0], [321.81, -328.832, 78.0]], [[317.835, -327.998, 78.0], [321.834, -327.998, 78.0]], [[317.86, -327.165, 78.0], [321.86, -327.165, 78.0]], [[317.884, -326.331, 78.0], [321.884, -326.331, 78.0]], [[317.909, -325.497, 78.0], [321.909, -325.497, 78.0]], [[317.913, -324.663, 78.0], [321.913, -324.663, 78.0]], [[317.867, -323.829, 78.0], [321.867, -323.829, 78.0]], [[317.822, -321.252, 75.555], [321.821, -321.252, 75.556]], [[317.767, -318.854, 73.555], [321.767, -318.854, 73.556]], [[317.706, -316.634, 71.999], [321.706, -316.634, 72.0]], [[317.637, -314.593, 70.889], [321.637, -314.593, 70.889]], [[317.56, -312.732, 70.222], [321.56, -312.732, 70.223]], [[317.475, -311.049, 70.0], [321.475, -311.049, 70.0]], [[317.49, -309.854, 68.0], [321.49, -309.854, 68.0]], [[317.524, -306.812, 62.909], [321.524, -306.812, 62.909]], [[317.559, -303.769, 57.818], [321.558, -303.769, 57.819]], [[317.593, -300.727, 52.727], [321.593, -300.727, 52.727]], [[317.628, -297.685, 47.637], [321.628, -297.685, 47.636]], [[317.663, -294.643, 42.546], [321.663, -294.643, 42.546]], [[317.697, -291.601, 37.455], [321.697, -291.601, 37.455]], [[317.732, -288.559, 32.363], [321.732, -288.559, 32.364]], [[317.767, -285.517, 27.273], [321.767, -285.517, 27.272]], [[317.802, -282.475, 22.182], [321.801, -282.475, 22.182]], [[317.836, -279.432, 17.091], [321.836, -279.432, 17.091]], [[319.074, -279.432, 17.458], [323.0, -279.432, 17.458]]];
ANT2_EL = [[[337.0, -275.0, 17.281], [337.0, -275.0, 23.281]], [[340.0, -275.0, 17.281], [340.0, -275.0, 23.281]], [[343.0, -275.0, 17.281], [343.0, -275.0, 23.281]], [[346.0, -275.0, 17.281], [346.0, -275.0, 23.281]], [[349.0, -275.0, 17.281], [349.0, -275.0, 23.281]], [[352.0, -275.0, 17.281], [352.0, -275.0, 23.281]], [[355.0, -275.0, 17.281], [355.0, -275.0, 23.281]], [[358.0, -275.0, 17.281], [358.0, -275.0, 23.281]], [[361.0, -275.0, 17.281], [361.0, -275.0, 23.281]], [[364.0, -275.0, 17.281], [364.0, -275.0, 23.281]], [[367.0, -275.0, 17.281], [367.0, -275.0, 23.281]], [[370.0, -275.0, 17.281], [370.0, -275.0, 23.281]], [[373.0, -275.0, 17.281], [373.0, -275.0, 23.281]], [[376.0, -275.0, 17.281], [376.0, -275.0, 23.281]], [[379.0, -275.0, 17.281], [379.0, -275.0, 23.281]], [[382.0, -275.0, 17.281], [382.0, -275.0, 23.281]], [[385.0, -275.0, 17.281], [385.0, -275.0, 23.281]], [[388.0, -275.0, 17.281], [388.0, -275.0, 23.281]], [[391.0, -275.0, 17.281], [391.0, -275.0, 23.281]], [[394.0, -275.0, 17.281], [394.0, -275.0, 23.281]], [[397.0, -275.0, 17.281], [397.0, -275.0, 23.281]], [[400.0, -275.0, 17.281], [400.0, -275.0, 23.281]], [[403.0, -275.0, 17.281], [403.0, -275.0, 23.281]]];   // v5.22 JI
ANT2_COAX = [[[370.0, -271.0, 18.81], [370.0, -271.0, 22.91]], [[370.0, -267.0, 19.187], [370.0, -267.0, 23.287]], [[363.0, -264.0, 19.368], [363.0, -264.0, 23.468]], [[355.0, -261.0, 19.544], [355.0, -261.0, 23.644]], [[347.0, -258.5, 19.665], [347.0, -258.5, 23.765]], [[343.0, -256.5, 17.422], [343.0, -256.5, 23.922]], [[343.0, -254.0, 17.662], [343.0, -254.0, 24.162]], [[343.0, -251.0, 17.948], [343.0, -251.0, 24.448]]];   // v5.22 JI // v5.14 BD: routed into inboard wiring bay (x 343)
ANT1_WING_COAX = [[[319.074, -279.432, 17.458], [319.074, -279.432, 21.558]], [[321.778, -276.156, 17.804], [321.778, -276.156, 21.904]], [[324.481, -272.88, 18.145], [324.481, -272.88, 22.245]], [[327.185, -269.604, 18.485], [327.185, -269.604, 22.585]], [[329.889, -266.328, 18.82], [329.889, -266.328, 22.92]], [[332.593, -263.052, 19.148], [332.593, -263.052, 23.248]], [[335.296, -259.776, 19.478], [335.296, -259.776, 23.578]], [[338.0, -256.5, 17.412], [338.0, -256.5, 23.912]], [[338.0, -254.0, 17.651], [338.0, -254.0, 24.151]], [[338.0, -251.0, 17.937], [338.0, -251.0, 24.437]]];   // v5.22 JI // v5.14 BE: open wing-top coax groove (replaces closed 3.2 mm elbow hole)
ANT1_J = [318.611, -335.5, 78.0];  ANT1_N = [1, 0, 0];  ANT1_E1 = [0, 0, 1];   // v5.26 NA: upright fin
ANT2_J = [370.000, -275.000, 20.032];   // v5.22 JI
rx_pocket = [330, -252, 4, 52, 26, 10];   // v5.15 CA (was 46)   // v5.13 AY: x0, y0, z0, dx, dy, dz
ant_el_bore = 3.8;  ant_coax_bore = 1.8;  crsf_d = 8.4;   // v5.28 QH (v5.27: 6.8)
//  // v5.14 BF: 6.8 mm clears JST-GH 4-pin plug without de-pinning
module groove_chain(P, d) {   // open groove: each entry = [inner centre, point outside the skin]
    for (i = [0 : len(P) - 2]) hull() for (q = [P[i][0], P[i][1], P[i+1][0], P[i+1][1]]) translate(q) sphere(d = d, $fn = 16);
}
module rx_features() {   // v5.13 AY..BB (right side only)
    translate([rx_pocket[0], rx_pocket[1], rx_pocket[2]]) cube([rx_pocket[3], rx_pocket[4], rx_pocket[5]]);
    groove_chain(ANT1_EL, ant_el_bore);
    groove_chain(ANT1_COAX, ant_coax_bore);
    // ANT1 T-junction pocket: 10 mm along the element, 7 mm along the chord, 4.6 mm deep from the fin face
    multmatrix([[ANT1_E1[0], 0, ANT1_N[0], ANT1_J[0]], [0, 1, 0, ANT1_J[1]], [ANT1_E1[2], 0, ANT1_N[2], ANT1_J[2]], [0, 0, 0, 1]])
        translate([-5, -3.5, -4.6]) cube([10, 7, 7.6]);
    groove_chain(ANT1_WING_COAX, ant_coax_bore);   // v5.14 BE: open wing-top coax groove into inboard wiring bay
    groove_chain(ANT2_EL, ant_el_bore);
    groove_chain(ANT2_COAX, ant_coax_bore);
    translate(ANT2_J + [-5, -3.5, -4.6]) cube([10, 7, 7.6]);                     // ANT2 T-junction pocket
    hull() { translate([338, -227, 8.2]) sphere(d = crsf_d, $fn = 16); translate([338, -201, 9.8]) sphere(d = crsf_d, $fn = 16); }   // v5.14 BD+BF
}
module full_airframe_v5_15() {
    difference() {
        outer();
        if (include_bays) { bays(); hatch_cuts(); magnet_pockets_airframe(); rx_features(); v528_cuts(); }
        if (show_elevon_gap) elevon_cuts();
        if (show_rudder_gap) rudder_cuts();
    }
}
module body_core() {   // airframe minus control surfaces and fin skins
    difference() {
        full_airframe_v5_15();
        for (s = [-1,1]) { elevon_region(s); rudder_region(s); fin_skin_region(s); }
    }
}




// v5.0 landing gear preview (wire centre lines + wheels; not printed). Static attitude: static_attitude deg nose-up.
z_axle_main = z_main_contact + main_wheel_d/2;
y_nose_contact = nose_pivot[1] - nose_trail;
z_nose_contact = z_main_contact - (y_nose_contact - gear_y_main)*tan(static_attitude);
z_axle_nose = z_nose_contact + nose_wheel_d/2;
module gear_wire_path(pts, d) { for (i = [0:len(pts) - 2]) hull() { translate(pts[i]) sphere(d = d, $fn = 10); translate(pts[i + 1]) sphere(d = d, $fn = 10); } }
function gear_leg_pts(s) = let(R = gear_coil_d/2, cx = gear_xr + R, n = round(24*gear_coil_n), tot = 360*gear_coil_n, ax = gear_xw - 22, az = z_axle_main + 1.5, p = gear_wire_d + 0.3) concat(
    [[0, gear_slot_y, gear_run_z], [s*(gear_xr - gear_bend_r), gear_slot_y, gear_run_z]],
    [for (a = [15:15:90]) [s*(gear_xr - gear_bend_r + gear_bend_r*sin(a)), gear_slot_y, gear_run_z - gear_bend_r + gear_bend_r*cos(a)]],
    [for (k = [0:n]) let(a = 180 + tot*k/n) [s*(cx + R*cos(a)), gear_slot_y - p*(tot*k/n)/360, gear_coil_z + R*sin(a)]],
    [[s*ax, gear_slot_y - p*gear_coil_n, az], [s*(gear_xw - 19.8), gear_slot_y - p*gear_coil_n, z_axle_main], [s*(gear_xw + 16), gear_slot_y - p*gear_coil_n, z_axle_main]]);
module gear_wire_form() { for (s = [-1, 1]) gear_wire_path(gear_leg_pts(s), gear_wire_d); }   // bending template: project to the x-z plane
// v5.27 PC: steered trailing-arm nose leg. Prints: nose_yoke 1x, nose_arm 2x (mirror one), nose_cap 1x, all PA6-CF, 5 walls, 40 % infill, arms flat on the bed.
// Arms and yoke turn on a brass sleeve 4 x 0.45 x 20 mm clamped between the arms by an M3 x 30 screw, 28 mm ahead of the steering axis; the wheel runs on the same kind of sleeve. Its horn pushes nose_cap against a die spring (MISUMI SWL14-35: 14 x 7 x 35 mm, 19.6 N/mm, 14 mm / 275 N at most).
// Wheel load WL0 N at rest position, WL20 N at 20 mm, WL45 N at 45 mm of travel. A 4 mm rod glued into nose_cap (carbon) slides in the front wall and keeps the cap straight.
NL_P = [230, -60];  NL_A = [194, -109.2];  NL_R = 15;  NL_RT = 3.5;  NL_OFF = -105;   // pivot, axle at rest (y, z), horn length, horn tip radius, angle from the arm to the horn
NL_F0 = atan2(NL_A[1] - NL_P[1], NL_A[0] - NL_P[0]);  NL_L = norm(NL_A - NL_P);
NL_ZS = -47;  NL_YC = NL_P[0] + NL_R*cos(NL_F0 + NL_OFF) + NL_RT;         // spring axis height, rear face of the cap at rest
module nose_yoke() { w = 9.5; py = nose_pivot[1]; yw = NL_YC + 4 + 33.3;
    difference() {
        union() {
            hull() { translate([-7, py - 7.5, -62]) cube([14, 15, 22]); }                          // clamp block, its top carries the landing load into the belly flange over a washer
            hull() { translate([-4.5, py + 5, -66]) cube([9, 1, 12]); translate([-4.5, yw + 4, -64]) cube([9, 1, 9.5]); }   // beam under the spring
            hull() { translate([-4.5, py - 5, -60]) cube([9, 12, 3]); translate([-4.5, py + 7, -66]) cube([9, 2, 12]); }
            translate([0, NL_P[0], NL_P[1]]) rotate([0, 90, 0]) cylinder(h = 2*w, d = 9, center = true, $fn = 36);     // pivot boss
            hull() { translate([-7.6, yw, -55]) cube([15.2, 6.5, 14.5]); translate([-5.5, yw, -64]) cube([11, 6.5, 2]); }   // spring seat
        }
        translate([0, py, -61]) cylinder(h = 40, d = 4.1, $fn = 24);                               // shaft, blind at the bottom
        for (z = [-46, -56]) translate([0, py - 20, z]) rotate([-90, 0, 0]) { cylinder(h = 20, d = 3.2, $fn = 20); translate([-2.9, -20, 14.8]) cube([5.8, 40, 2.6]); }   // two M3 x 8 set screws on a flat of the shaft, square nuts from below / above
        translate([0, NL_P[0], NL_P[1]]) rotate([0, 90, 0]) cylinder(h = 40, d = 4.1, center = true, $fn = 24);      // turns on a brass sleeve 4 x 0.45 x 20, M3 x 30 through it
        translate([0, yw - 1, NL_ZS]) rotate([-90, 0, 0]) cylinder(h = 20, d = 4.3, $fn = 24);     // plunger rod
        translate([0, yw - 0.01, NL_ZS]) rotate([-90, 0, 0]) cylinder(h = 0.8, d = 14.6, $fn = 40); // spring seat 0.8 mm deep
    }
}
module nose_arm() {   // right side, x 10 .. 13.8; the left one is its mirror image
    q = [NL_P[0] + NL_R*cos(NL_F0 + NL_OFF), NL_P[1] + NL_R*sin(NL_F0 + NL_OFF)];
    translate([10, 0, 0]) rotate([90, 0, 90]) linear_extrude(height = 3.8) difference() {
        union() { hull() { translate(NL_P) circle(r = 6.5, $fn = 40); translate(NL_A) circle(r = 5.5, $fn = 32); } hull() { translate(NL_P) circle(r = 5, $fn = 40); translate(q) circle(r = 2.2, $fn = 28); } translate(q) circle(r = NL_RT, $fn = 28); }
        translate(NL_P) circle(d = 3.2, $fn = 24); translate(NL_A) circle(d = 3.2, $fn = 24); }
}
module nose_cap() {   // the horns push here; 4 mm carbon rod, 45 mm, glued into the bore
    difference() { union() { translate([-9, NL_YC, NL_ZS - 4.2]) cube([18, 4, 9.7]); translate([-14, NL_YC, NL_ZS - 1.5]) cube([28, 4, 7.0]); }
        translate([0, NL_YC - 1, NL_ZS]) rotate([-90, 0, 0]) cylinder(h = 10, d = 4.05, $fn = 24); }
}
module gear_preview() {
    gear_wire_form();
    for (s = [-1,1]) translate([s*gear_xw, gear_y_main, z_axle_main]) rotate([0, 90, 0]) cylinder(h = 18, d = main_wheel_d, center = true, $fn = 40);
    gear_wire_path([[0, nose_pivot[1], 27], [0, nose_pivot[1], -61]], 4);                    // v5.28 QD: 4 mm Ti-6Al-4V steering shaft, 88 mm
    nose_yoke(); nose_cap(); for (m = [0, 1]) mirror([m, 0, 0]) nose_arm();
    translate([0, NL_A[0], NL_A[1]]) rotate([0, 90, 0]) { cylinder(h = 16, d = nose_wheel_d, center = true, $fn = 40); cylinder(h = 30, d = 4, center = true, $fn = 16); }
    translate([0, NL_P[0], NL_P[1]]) rotate([0, 90, 0]) cylinder(h = 34, d = 4, center = true, $fn = 16);
    translate([0, NL_YC + 4, NL_ZS]) rotate([-90, 0, 0]) difference() { cylinder(h = 33.3, d = 14, $fn = 32); translate([0, 0, -1]) cylinder(h = 40, d = 7, $fn = 24); }
}
echo(str("v5.24 gear: main axle z = ", z_axle_main, ", nose contact (y, z) = ", y_nose_contact, ", ", z_nose_contact));


// ---------------------------------------------------------------------------
// v4.4 print split (220 x 220 x 250 mm bed). Grid cells: [name, x0, x1, y0, y1]
BIG = 800;
CELLS = [
  ["C1", -80,  80,  298,  BIG], ["C2a", -80, 80,  78, 201.25], ["C2b", -80, 80, 202.75, 298], ["C3", -78.65, 78.65, -142, 78],
  ["C4", -80,  80, -362, -142], ["C5", -80, 80, -BIG, -362],
  ["I1_R", 80, 290,  222,  BIG], ["I2_R", 80, 290,    2, 222], ["I3_R", 80, 290, -218,    2], ["I4_R", 80, 290, -BIG, -218],  // I4 keeps motor + aft nacelle with the wing
  ["M1_R", 290, 500, -180, BIG], ["M2_R", 290, 500, -BIG, -180],
  ["T1_R", 500, BIG, -245, BIG], ["T2_R", 500, BIG, -BIG, -245]
];
module cell(c) { translate([c[1], c[3], -300]) cube([c[2] - c[1], c[4] - c[3], 600]); }


if (part == "all") full_airframe_v5_15();
else if (part == "outer") outer();
else if (part == "main_body") main_body();
else if (part == "elevon_in_R")  intersection() { full_airframe_v5_15(); elevon_panel_region(1, elevon_x_in, elevon_x_mid); }    // v5.22 JA
else if (part == "elevon_out_R") intersection() { full_airframe_v5_15(); elevon_panel_region(1, elevon_x_mid, elevon_x_out); }   // v5.22 JA
else if (part == "elevon_horn_in")  elevon_horn(0);   // v5.22 JC
else if (part == "elevon_horn_out") elevon_horn(1);   // v5.22 JC
else if (part == "rod_guide_in")  rod_guide(0);   // v5.22 JC
else if (part == "rod_guide_out") rod_guide(1);   // v5.22 JC
else if (part == "rudder_R") intersection() { full_airframe_v5_15(); rudder_region(1); }
else if (part == "fin_R")    intersection() { full_airframe_v5_15(); fin_skin_region(1); }
else if (part == "cover_nose")           difference() {   // v5.6 AC: lip trimmed where the skin overhangs it (v5.4 U)
    cover("nose");
    for (dz = [0 : 0.2 : 6]) translate([0, 0, -dz]) nose_overhang();
}
else if (part == "cover_avionics")       cover("avionics");
else if (part == "cover_fc")             cover("fc");
else if (part == "battery_bar")          battery_bar();                             // v5.29
else if (part == "bar_rail_R")           bar_rail(1);
else if (part == "bar_rail_L")           bar_rail(-1);
else if (part == "cap_clip_13")          cap_clip(13);
else if (part == "cap_clip_10")          cap_clip(10);
else if (part == "hinge_leaf_w")         hinge_leaf_w();                            // v5.28
else if (part == "hinge_leaf_s")         hinge_leaf_s();
else if (part == "eservo_cradle")        servo_cradle(ES_BL, ES_EL, ES_W, ES_LB);
else if (part == "rservo_cradle")        servo_cradle(RS_BL, RS_EL, RS_W, RS_LB);
else if (part == "servo_tab")            servo_tab();
else if (part == "rudder_horn_R")        rudder_horn();
else if (part == "rudder_horn_L")        mirror([1, 0, 0]) rudder_horn();
else if (part == "fin_key")              fin_key();
else if (part == "steer_arm")            steer_arm();
else if (part == "steer_servo_plate")    steer_servo_plate();
else if (part == "pi_tray")              pi_tray();         // v5.27 PD
else if (part == "nose_bump")            nose_bump();       // v5.27 PC
else if (part == "nose_yoke")            nose_yoke();       // v5.27 PC
else if (part == "nose_arm_R")           nose_arm();        // v5.27 PC
else if (part == "nose_arm_L")           mirror([1, 0, 0]) nose_arm();
else if (part == "nose_cap")             nose_cap();        // v5.27 PC
else if (part == "cover_steer")          cover("steer");
else if (part == "fin_L")    intersection() { full_airframe_v5_15(); fin_skin_region(-1); }
else if (part == "M2_L")     intersection() { body_core(); translate([-500, -700, -300]) cube([210, 520, 600]); }
else if (part == "vtx_tray_DJI") vtx_tray_dji();
else if (part == "airspeed_mount")       airspeed_mount();
else if (part == "airspeed_tray")        airspeed_tray();
else if (part == "antenna_clip_R")       antenna_clip(1);
else if (part == "antenna_clip_L")       antenna_clip(-1);
else if (part == "motor_mount")          motor_mount();          // v5.26 NB
else if (part == "motor_plate")          motor_plate();          // v5.26 NB
else if (part == "gear_rib_R")       gear_rib(1);   // v5.24 LA
else if (part == "gear_rib_L")       gear_rib(-1);
else if (part == "root_frame_R")     root_frame(1);       // v5.31 SD
else if (part == "root_frame_L")     root_frame(-1);
else if (part == "belly_strip_R")    belly_strip(1);      // reference: carbon, not printed
else if (part == "belly_strip_L")    belly_strip(-1);
else if (part == "strap_strips")     strap_strips();      // reference: carbon, not printed
else if (part == "gear_strap")           gear_strap();        // v5.31 SB
else if (part == "rod_stop")         rod_stop();         // v5.32 TD
else if (len(part) > 6 && str(part[0], part[1], part[2], part[3], part[4], part[5]) == "sheet_") sheet(chr([for (i = [6:len(part) - 1]) ord(part[i])]));   // v5.32 TB: reference, PET sheet
else if (part == "gear_wire_form")       gear_wire_form();   // reference: not printed
else if (part == "camera_seat" || part == "camera_seat_DJI") camera_seat(cam_dji);
else if (part == "camera_seat_HDZero")   camera_seat(cam_hdz);
else if (part == "vtx_tray_HDZero")      vtx_tray_hdz();
else if (part == "belly_scoop")          belly_scoop();
else if (part == "nose_rib")             nose_rib();          // v5.25 MD
else if (part == "nose_frame")           nose_frame();        // v5.30 RA
else if (part == "nose_plate")           nose_plate();        // v5.25 MD
else if (part == "battery_floor")        battery_floor();     // v5.24 LC
else if (part == "antenna_stalk_R")      antenna_stalk(1);
else if (part == "antenna_stalk_L")      antenna_stalk(-1);
else if (part == "antenna_stalk_HDZero") antenna_stalk(1, hdz_coax_d);
else if (part == "antenna_blank_L")      antenna_blank(-1);
else if (part == "gear_preview")         gear_preview();
else for (c = CELLS) if (c[0] == part) intersection() { body_core(); cell(c); }