// X-40 v5.27-HDZero parametric airframe (same model as x40_rc_airframe_v5_27_parametric.scad) = v5.26 with a wider wing, a sturdier landing gear and the Raspberry Pi back on board. One airframe for both video systems (v5.27 DJI, v5.27-HDZero).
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
/* [Landing gear] */
gear_wire_d   = 4.5;     // v5.27 PB: 4.5 mm SWP-B with one coil per side again (limit 168 N on one wheel, v5.26 4.0 mm without a coil 113 N); contact 8 mm lower. // v5.26 NC: 4.0 mm SWP-B without a coil at 1.6 kg: 1100 MPa at 2.0 m/s on one wheel, 91 N (v5.25: 975 MPa, 107 N), 42 g instead of 73 g // v5.25 MB: 4.5 mm SWP-B (v5.24: 4.0): elastic up to 2.0 m/s on one wheel instead of 1.8, 20 % less travel at the same sink rate = more propeller clearance
gear_y_main   = -53.0;     // v5.27 PB: main wheel plane, 45 mm behind the CG (v5.26: -46)
gear_slot_y   = -48.0;     // plane of the centre run (the coils walk 5 mm aft to the wheel plane)
gear_run_z    = -10;     // centre run of the wire, straight from side to side inside the belly slot
gear_xr       = 90;      // the wire bends down here and leaves the belly
gear_bend_r   = 7;       // bend radius (wire centre line)
gear_coil_n   = 1.1; gear_coil_d = 24.5; gear_coil_z = -44;   // v5.27 PB (as v5.25): one coil below the belly, axis fore-aft, wound so that the landing load closes it
gear_xw       = 160;     // wheel centre (v5.23: 112): wider track, softer leg, does not tip over when one motor stops on the ground
gear_rib_p    = 1.2;     // rib plate in the C3 / I3 joint
gear_rib_t    = 1.2;     // wall of the wire saddle
gear_rib_b    = 1.2;     // belly plate, flush with the skin
gear_cap_t    = 2.0;     // screwed cap, stands 2 mm proud of the belly
gear_rib_c    = 0.15;    // glue gap
gear_cap_screws = [[72.5, gear_slot_y - 7.9], [72.5, gear_slot_y + 7.9]];
nose_pivot    = [0, 202];  // v5.5 X: shifted 3 mm aft for 8.0 mm hub/wrench drop-in access through steer hatch (y=148..210)
steer_servo_pos = [12, 165, 14]; // v5.17 rev3: shifted +3 mm forward so 32 mm ES08MA II ears (y=149..181) clear steer hatch rear wall (y=148)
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
eservo_x = 410; eservo2_x = 525;   // v5.22 JA: inner / outer elevon servo (horn plane = servo x + 13)
eservo_y = -228; eservo_w = 32; eservo_l = 34; eservo_h = 17.4; eservo_z = 3.7;   // v5.22 JB: bay top z 12.4 (v5.21 8.0): 12.4 mm clear above the 2.5 mm cover for the 11.5 mm wide servo
//    // v4.5: 9 g servo on its side, shaft outboard
eservo_shaft_y = -233;   // horn slot centre in bottom cover
rudder_tube_d = 3.2;      // Bowden outer tube OD
rudder_tube_bore = 3.8;   // v4.7: channel bore (0.3 mm radial clearance on the curve)
main_spar_d = 6.2;  aft_spar_d = 5.2;   // v5.26 NF: CF tubes 6 x 4 and 5 x 3 mm (v5.25: 8 x 6 and 6 x 4)
main_spar_len = 460;  aft_spar_len = 1200;  aft_spar_z = 1;   // v5.27 PA: 1100 -> 1200 (x +-600)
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
        hull() {
            for (p = [[0,0], [-fin_c_root*0.35, 4.5], [-fin_c_root*0.35, -4.5], [-fin_c_root, 0]])
                translate(root + [p[1], p[0], 0]) cube([0.1, 0.1, 0.1], center = true);
            for (p = [[0,0], [-fin_c_tip*0.35, 2.75], [-fin_c_tip*0.35, -2.75], [-fin_c_tip, 0]])
                translate(root + tipd + [p[1], p[0], 0]) cube([0.1, 0.1, 0.1], center = true);
        }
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
module prism(x, y, w, l, z0 = -300, z1 = 300) { translate([x - w/2, y - l/2, z0]) cube([w, l, z1 - z0]); }


// Hatch list: [x, y, w, l, z_floor, top(1)/bottom(-1), name]
HATCHES = [   // [x, y, w, l, z_floor, side, name, ledge_x, ledge_y]  (v4.6: 7 mm ledge for 5x1.5 mm magnets)
  [0,       399.5, 46, 141,  25,  1, "nose",            7, 3],   // v5.2: opening y 329..470 = battery bay rear wall .. nose (pack drops straight in)
  [0,       286,   42,  66,  20,  1, "avionics",       7, 3],   // v5.26 ND: y 253..319, over the battery leads; a Raspberry Pi Zero 2 W (65 x 30 mm, optional) fits here on top of the pack (v5.25: 220..319)
  [gps_pos[0], gps_pos[1], 26.6, 26.6, gps_pos[2], 1, "gps", 3, 3],   // v5.26 NE: GPS / compass in the tail, cover held by clear tape (no magnets)
  [5,       179,   30,  62,  18,  1, "steer",          7, 3],   // v5.3: y 148..210 -> 4.0 mm skin bridge to avionics hatch (y=217)
  [0,       -76.5, 73,  33,  18,  1, "pi",              5.5, 3],   // v5.27 PD: Raspberry Pi Zero 2 W (65 x 30 mm, also fits a Radxa Zero 3W) across the aircraft, component side up, on pi_tray
  [0,       56,    50,  72,  20,  1, "fc",              7, 3],   // v5.3: enlarged 50x72 mm for full-size SpeedyBee F405 Wing + side plugs
  [ nacelle_x, 100, 30, 60,  26,  1, "esc_R",           7, 3],
  [-nacelle_x, 100, 30, 60,  26,  1, "esc_L",           7, 3],
  [0, rudder_servo_y, 13, 34, 7.5, 1, "servo",          7, 3], // v5.17 rev3: 34 mm slot lets 32 mm ES08MA II ears seat at z=7.5 (horn at z=17 Bowden height)
  [ eservo_x, eservo_y, eservo_w, eservo_l, eservo_z, -1, "elevon_servo_R", 7, 3],
  [-eservo_x, eservo_y, eservo_w, eservo_l, eservo_z, -1, "elevon_servo_L", 7, 3],
  [ eservo2_x, eservo_y, eservo_w, eservo_l, eservo_z, -1, "elevon_servo2_R", 7, 3],   // v5.22 JA: outer panel servos
  [-eservo2_x, eservo_y, eservo_w, eservo_l, eservo_z, -1, "elevon_servo2_L", 7, 3],
  [356, -239, 52, 26, 14, 1, "rx", 7, 3]                    // v5.13 AY: ELRS receiver (right only); v5.26 NF: no ballast bay on the left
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
        // ledge recess (cover seat)
        intersection() { skin_band(h[5], h[4]); prism(h[0], h[1], h[2] + 2*h[7], h[3] + 2*h[8], -300, (h[6] == "rx" || h[6] == "rx_L") ? 30 : 300); }
    }
}


// v5.6 AC: airframe skin around the nose cover front lip (v5.4 U swept trim: only the lip under the overhang is cut)
module nose_overhang() { render() intersection() { full_airframe_v5_15(); translate([-8, 464, 24]) cube([16, 12, 16]); } }   // v5.8 AJ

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
                // v5.7 AF: 40 deg aft-facing VTX exhaust louvres, 4 x (20 x 2.4 mm normal = 192 mm2) at y 413..431 (CFD Cp -0.32 / -0.16 at 12 / 26 m/s)
                if (name == "nose") for (ly = [413, 419, 425, 431]) translate([0, ly, 58.2]) rotate([40, 0, 0]) cube([20, 2.4, 24], center = true);
                // ESC cover: outlets only (v5.24 LD; v5.23 had two slots at each end, all at the same pressure, so no air went through)
                if (name == "esc_R" || name == "esc_L")
                    for (dy = [-24, -19]) translate([h[0], h[1] + dy, 0]) cube([18, 2.5, 600], center = true);
                if (name == "pi") for (dy = [-12.5, -7.5]) translate([0, h[1] + dy, 0]) cube([40, 2.5, 600], center = true);   // v5.27 PD: air out
                // elevon servo horn slot (servo shaft outboard)
                if (name == "elevon_servo_R" || name == "elevon_servo_L" || name == "elevon_servo2_R" || name == "elevon_servo2_L")
                    { translate([h[0] + sign(h[0])*13.5, eservo_shaft_y, 0]) cube([5, 20, 600], center = true); rod_slots(); }   // v5.22 JC: rod; 2026-12-23 slot 11..16 mm (was 11..15) for the bent wire end
            }
            if (name == "nose") nose_tray_stop();   // v5.9 AN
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
MAGNETS = [
  [ 26.5, 335, 1], [-26.5, 335, 1],                                         // v5.2: nose cover rear pair (opening now starts at y 329)
  [ 26.5, 360, 1], [-26.5, 360, 1], [ 26.5, 405, 1], [-26.5, 405, 1],      // nose canopy (3 positions per side, 12x N52 5x1.5 mm magnets)
  [ 24.5, 312, 1], [-24.5, 312, 1], [ 24.5, 262, 1], [-24.5, 262, 1],      // avionics (4x); the compass is in the tail now
  [ 23.5, 162, 1], [-13.5, 162, 1], [ 23.5, 200, 1], [-13.5, 200, 1],      // steer hatch (4x)
  [ 39.3, -86.5, 1], [-39.3, -86.5, 1], [ 39.3, -66.5, 1], [-39.3, -66.5, 1],      // v5.27 PD: Pi hatch (4x)
  [ 28.5,  36, 1], [-28.5,  36, 1], [ 28.5,  66, 1], [-28.5,  66, 1],      // v5.3: FC (4x, all inside C3 >= 12 mm from y=78 seam)
  [ 101.5, 82, 1], [ 138.5, 82, 1], [ 101.5, 118, 1], [ 138.5, 118, 1],    // ESC_R (4x)
  [-101.5, 82, 1], [-138.5, 82, 1], [-101.5, 118, 1], [-138.5, 118, 1],    // ESC_L (4x)
  [ 10.0, rudder_servo_y, 1], [-10.0, rudder_servo_y, 1],                 // v5.17 rev3: rudder servo magnets on 7 mm side ledges (clears 34 mm ear slot & C3/C4 seam)
  [ eservo_x - 19.5, eservo_y, -1], [ eservo_x + 19.5, eservo_y, -1], [-eservo_x + 19.5, eservo_y, -1], [-eservo_x - 19.5, eservo_y, -1], // elevon servo (bottom)
  [ eservo2_x - 19.5, eservo_y, -1], [ eservo2_x + 19.5, eservo_y, -1], [-eservo2_x + 19.5, eservo_y, -1], [-eservo2_x - 19.5, eservo_y, -1], // v5.22 JA
  [326.5, -231, 1], [326.5, -247, 1], [385.5, -231, 1], [385.5, -247, 1]   // v5.13 AY: rx hatch (4x); ANT1/ANT2 coax pass between them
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
    zr = gear_run_z + gear_wire_d/2 + 0.2 + 1.6 + c; w = gear_wire_d/2 + 0.2 + gear_rib_t + c;
    mirror([s < 0 ? 1 : 0, 0, 0]) {
        translate([80 - gear_rib_p - c, 0, 0]) rotate([90, 0, 90]) linear_extrude(height = gear_rib_p + c) gear_rib_2d(c);
        translate([67 - c, gear_slot_y - w, -60]) cube([27 + 2*c, 2*w, 60 + zr]);
        for (p = gear_cap_screws) translate([p[0], p[1], -60]) cylinder(h = 60 - 17 + c, d = 7.6 + 2*c, $fn = 32);      // screw bosses
        intersection() { depth_band(-1, -1, gear_rib_b + c); union() { gear_belt(62, 99, 15, c); gear_belt(75, 80, 30, c); } translate([0, -700, -300]) cube([140, 1400, 300]); }   // belly plate
    }
}
module gear_wire_slot() { w = gear_wire_d/2 + 0.45; translate([-70, gear_slot_y - w, -60]) cube([140, 2*w, 60 + gear_run_z + gear_wire_d/2 + 0.3]); }   // free space of the centre run, close it with clear tape
module main_gear_cuts(s) { gear_rib_env(s, gear_rib_c); gear_wire_slot(); }
module gear_rib(s) {   // PETG, print on the belly plate with a brim
    m = s < 0 ? 1 : 0;
    difference() {
        intersection() { gear_rib_env(s); outer(); }
        mirror([m, 0, 0]) translate([60, gear_slot_y - gear_wire_d/2 - 0.2, -60]) cube([gear_xr + gear_wire_d/2 + 0.2 - 60, gear_wire_d + 0.4, 60 + gear_run_z + gear_wire_d/2 + 0.2]);
        for (p = gear_cap_screws) translate([s*p[0], p[1], -60]) cylinder(h = 60 - 18.5, d = 4.0, $fn = 24);          // M3 heat-set insert, 5 mm long, opens at the belly
    }
}
module gear_cap(s) {   // PETG, two M3 x 8; the tongue holds the wire up against the saddle
    difference() {
        union() {
            intersection() { depth_band(-1, -gear_cap_t, 0); mirror([s < 0 ? 1 : 0, 0, 0]) gear_belt(66.5, 78.5, 12, 0); }
            intersection() { mirror([s < 0 ? 1 : 0, 0, 0]) translate([67.5, gear_slot_y - gear_wire_d/2, -60]) cube([11, gear_wire_d, 60 + gear_run_z - gear_wire_d/2 - 0.1]); outer(); }
        }
        for (p = gear_cap_screws) translate([s*p[0], p[1], -60]) { cylinder(h = 60, d = 3.4, $fn = 20); }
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
module nose_rib() {   // PETG 100 %, print upside down (flat top on the bed), no support
    difference() {
        intersection() { nose_rib_env(); outer(); }
        translate([nose_pivot[0], nose_pivot[1], -80]) cylinder(h = 90, d = nose_tube_d, $fn = 24);
        hull() { translate([14, 333, -10]) sphere(d = 10.6, $fn = 16); translate([14, 250, -13]) sphere(d = 10.6, $fn = 16); }      // battery leads pass through
        hull() { translate([14, 250, -13]) sphere(d = 10.6, $fn = 16); translate([14, 86, -2]) sphere(d = 10.6, $fn = 16); }
        translate([-24.3, 190, 0.7]) cube([12.6, 24, 12]);      // signal tunnel
    }
}
module nose_bump() {   // v5.27 PC: TPU 95A pad on the belly: the nose wheel runs against it at the end of its travel (45 mm)
    intersection() { depth_band(-1, -2.5, 0); translate([-11, 153, -300]) cube([22, 32, 300]); }
}
module nose_plate() { difference() { translate([-6.7, nose_pivot[1] - 9.7, 2]) cube([24.4, 19.4, 1.2]); translate([0, nose_pivot[1], -5]) cylinder(h = 20, d = nose_tube_d, $fn = 24); } }   // v5.25 MD: PETG, glued on the pocket floor and on the top of nose_rib (goes in through the steering hatch)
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
module bays() {
    // nose: battery, ballast pocket, airspeed sensor (all open into the nose hatch)
    translate([0, batt_y, batt_z]) cube([batt_w, batt_l, batt_h], center = true);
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
    hull() { translate([0, gps_pos[1] + 11, gps_pos[2] + 4]) sphere(d = 8, $fn = 16); translate([0, -198, 8.6]) sphere(d = 8, $fn = 16); }      // v5.26 NE: GPS cable over the aft spar to the rudder servo bay
    hull() { translate([0, -198, 8.6]) sphere(d = 8, $fn = 16); translate([0, -131, 3]) sphere(d = 8, $fn = 16); }
    // v5.18 DA: battery-lead riser groove in the rear wall (two 12 AWG leads from the XT60 on the pack top to the tunnel mouth)
    translate([8, 253.4, -15]) cube([12, 4.7, 44.5]);   // v5.26 ND: at the new rear wall
    translate([-20, 318, 29]) cube([14, 12, 5]);         // v5.26 ND: signal wires pass between the pack and the skin bridge at y 319..329
    // v5.0: battery power tunnel to the FC/PDB, kept 27 mm below the GPS (x = 14)
    hull() { translate([14, 260, -10]) sphere(d = 10, $fn = 16); translate([14, 250, -12.7]) sphere(d = 10, $fn = 16); }
    hull() { translate([14, 250, -12.7]) sphere(d = 10, $fn = 16); translate([14, 86, -2]) sphere(d = 10, $fn = 16); }
    // v5.5 X: steerable nose gear at y=202 (brass-tube bore + single-arm steering pocket x=-7..18, y=192..212 + EMAX ES08MA II)
    translate([nose_pivot[0], nose_pivot[1], -80]) cylinder(h = 82, d = nose_tube_d, $fn = 20);
    translate([5.5, nose_pivot[1], 12]) cube([25, 20, 20], center = true);             // v5.5 X: +-38.7 deg sweep, 8.0 mm to GPS bay
    translate(steer_servo_pos) cube([13, 24, 24], center = true);                      // 4th EMAX ES08MA II upright
    translate([12, 182, 16]) cube([6, 30, 8], center = true);                          // straight pushrod slot servo (162) -> arm (202)
    // v5.0: main gear grooves, flush clamp seats, insert pockets
    for (s = [-1,1]) main_gear_cuts(s);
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
    translate([-34, pi_y - 11, 8.5]) cube([46, 20, 10]);                                       // 5 V 3 A UBEC under the tray, next to the wiring tunnel
    translate([vent_pi[0] - vent_pi[2]/2, vent_pi[1] - vent_pi[3]/2, -60]) cube([vent_pi[2], vent_pi[3], 60 + 18.1]);
    translate([cam_down[0] - cam_down[2]/2, cam_down[1] - cam_down[3]/2, -60]) cube([cam_down[2], cam_down[3], 60 + cam_down[4]]);
    translate([-9, pi_y - 16.5, cam_down[4] - 6]) cube([18, 5, 18 - cam_down[4] + 7]);         // flat cable of the camera
    // rudder servo
    translate([0, rudder_servo_y, 4]) cube([13, 24, 24], center = true);
    // elevon servos (bottom access)
    for (s = [-1,1], ex = [eservo_x, eservo2_x]) translate([s*ex, eservo_y, eservo_z]) cube([eservo_w, eservo_l, eservo_h], center = true);
    for (s = [-1,1]) hull() for (ex = [eservo_x, eservo2_x]) translate([s*ex, eservo_y - 6, 7]) sphere(d = 7, $fn = 12);   // v5.22 JA: outer servo lead -> inner bay
    horn_slots(); rod_slots();


    // internal wiring tunnels (closed top)
    translate([-18, 221, 6]) cube([12, 262, 10], center = true);          // v5.1: shifted to x=-18 (clears nose gear & 22.8 mm from power tunnel)
    translate([0, -33, 4]) cube([12, 162, 10], center = true);            // rudder servo -> FC
    for (s = [-1,1]) {
        // elevon servo -> rudder servo bay, routed over the aft spar (v4.4 tunnel ran through it)
        hull() { translate([s*eservo_x, eservo_y, eservo_z + 1.5]) sphere(d = 7, $fn = 12);
                 translate([s*286, -195, 11]) sphere(d = 7, $fn = 12); }
        hull() { translate([s*286, -195, 11]) sphere(d = 7, $fn = 12);
                 translate([0, rudder_servo_y, 2]) sphere(d = 7, $fn = 12); }
        hull() { translate([s*nacelle_x, 64, 10]) sphere(d = 8, $fn = 12);
                 translate([s*20, 64, 10]) sphere(d = 8, $fn = 12); }      // ESC -> FC
        // motor wires: ESC bay -> nacelle front -> along thrust axis to motor
        hull() { translate([s*nacelle_x, 85, 20]) sphere(d = motor_wire_d, $fn = 12);
                 translate([s*nacelle_x, nacelle_front_y, nacelle_front_z]) sphere(d = motor_wire_d, $fn = 12); }
        hull() { translate([s*nacelle_x, nacelle_front_y, nacelle_front_z]) sphere(d = motor_wire_d, $fn = 12);
                 translate([s*nacelle_x, motor_face_y - 1, axis_z(motor_face_y - 1)]) sphere(d = motor_wire_d, $fn = 12); }
    }
    // v4.5: motor mount face holes (cross pattern) + centre hole
    for (s = [-1,1]) motor_mount_holes(s);
    // v4.7: smooth Bowden channels (min bend radius 66.9 mm), 3.8 mm bore for the 3.2 mm tube,
    // servo-horn height start heading aft, exit aimed at the rudder horn (+-305, -368, 26)
    BOWDEN_PTS = [
        [4.00, -132.00, 17.00], [4.17, -138.08, 17.00], [4.72, -144.14, 16.99], [5.68, -150.15, 16.97],
        [7.09, -156.07, 16.92], [8.98, -161.85, 16.85], [11.36, -167.45, 16.75], [14.23, -172.82, 16.62],
        [17.57, -177.90, 16.45], [21.35, -182.66, 16.25], [25.52, -187.08, 16.01], [30.03, -191.16, 15.73],
        [34.82, -194.90, 15.41], [39.84, -198.32, 15.06], [45.04, -201.45, 14.67], [50.40, -204.30, 14.26],
        [55.88, -206.91, 13.81], [61.46, -209.30, 13.33], [67.11, -211.49, 12.83], [72.83, -213.52, 12.31],
        [78.59, -215.39, 11.77], [84.40, -217.13, 11.22], [90.24, -218.76, 10.67], [96.10, -220.29, 10.10],
        [101.98, -221.74, 9.54], [107.89, -223.11, 8.98], [113.80, -224.43, 8.42], [119.73, -225.70, 7.88],
        [125.67, -226.93, 7.36], [131.61, -228.13, 6.85], [137.56, -229.31, 6.36], [143.52, -230.49, 5.90],
        [149.47, -231.66, 5.47], [155.43, -232.85, 5.08], [161.38, -234.05, 4.71], [167.33, -235.28, 4.38],
        [173.28, -236.55, 4.09], [179.22, -237.86, 3.84], [185.14, -239.23, 3.62], [191.05, -240.66, 3.44],
        [196.95, -242.17, 3.29], [202.82, -243.77, 3.18], [208.66, -245.47, 3.10], [214.47, -247.28, 3.05],
        [220.24, -249.23, 3.02], [225.96, -251.31, 3.00], [231.61, -253.55, 3.00], [237.20, -255.97, 3.00],
        [242.69, -258.59, 2.95], [248.08, -261.41, 2.82], [253.34, -264.47, 2.60], [258.44, -267.77, 2.30],
        [263.36, -271.34, 1.98], [268.07, -275.18, 1.67], [272.53, -279.31, 1.46], [276.72, -283.73, 1.40],
        [280.58, -288.42, 1.56], [284.10, -293.37, 2.00], [287.22, -298.53, 2.77], [289.95, -303.86, 3.86],
        [292.27, -309.31, 5.27], [294.20, -314.82, 6.96], [295.77, -320.39, 8.85], [297.00, -326.00, 10.86],
        [297.71, -329.70, 12.20], [298.45, -333.70, 13.65], [299.20, -338.00, 15.25]   // v5.22 JI: exit through the thicker wing
    ];
    for (s = [-1,1]) for (i = [0:len(BOWDEN_PTS)-2]) {
        pA = [s*BOWDEN_PTS[i][0],   BOWDEN_PTS[i][1],   BOWDEN_PTS[i][2]];
        pB = [s*BOWDEN_PTS[i+1][0], BOWDEN_PTS[i+1][1], BOWDEN_PTS[i+1][2]];
        hull() { translate(pA) sphere(d = rudder_tube_bore, $fn = 16);
                 translate(pB) sphere(d = rudder_tube_bore, $fn = 16); }
    }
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
        translate([2.2 - rod_in, 0, 0]) rod_slot(k, 2.6);
        for (e = [-1, 1]) translate([x - 3.6, guide_y + (e > 0 ? guide_t/2 : -20), -30]) cube([7.2, 20 - (e > 0 ? guide_t/2 : guide_t/2), 60]); } }   // room for the collars
module elevon_horn(k) {
    x = horn_x(k); zh = hinge_zc(x);
    difference() {
        union() { horn_plate(k);
            intersection() { translate([x - 6, elevon_hinge_y - 22, -40]) cube([12, 15.5, 80]); difference() { translate([0, 0, -1.4]) main_body(); main_body(); } } }   // 1.4 mm flange glued on the lower skin
        translate([x - 10, elevon_hinge_y, zh - horn_arm]) rotate([0, 90, 0]) cylinder(h = 20, d = horn_hole_d, $fn = 20);
    }
}
// v5.22 JC: push rod (1.5 mm music wire, hole to hole 63.9 mm) runs 2.8 mm inboard of the horn plane (slots below are centred at 2.2 mm, checked for 2.8); envelope for -24 .. +15 deg with 1 mm clearance
rod_env = [[-25.5, -51.5], [-15, -22.8], [-5, 0], [7, 27.4], [15, 48.5]];   // [elevon deg, servo arm deg]
module rod_slot(k, dr = 3.5) { x = horn_x(k) - 2.2; zh = hinge_zc(x); zs = 6.55;
    for (e = rod_env) hull() {
        translate([x, elevon_hinge_y + horn_arm*sin(e[0]), zh - horn_arm*cos(e[0])]) sphere(d = dr, $fn = 12);
        translate([x, eservo_shaft_y + 8*sin(e[1]), zs - 8*cos(e[1])]) sphere(d = dr, $fn = 12); } }
module collar_pocket(k) { x = horn_x(k) - 2.2; translate([x - 3.6, -283, -30]) cube([7.2, 31.5, 30 + 2.0]); }   // wheel collars, 5.2 mm diameter at most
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
module airspeed_mount() {
    // v5.9 AL/AO: PETG mount glued on the nose-hatch floor (z = 25) between the battery drop opening (y <= 411) and the VTX vent
    //             (x +-10, y 416..430). Glue footprint 155 mm2. Tray slot x +-10.0, y 411.0..413.6, z 31.8..34.0.
    difference() {
        union() {
            translate([-12.2, 413.6, 25]) cube([24.4, 2.0, 11.2]);                  // back plate x +-12.2, y 413.6..415.6, z 25..36.2
            for (s = [-1, 1]) translate([s > 0 ? 8.3 : -12.2, 411.2, 25]) cube([3.9, 2.4, 11.2]);   // rails x +-8.3..12.2, floor to z 36.2
            translate([-12.2, 411.2, 25]) cube([24.4, 2.4, 2.0]);                   // U-foot front strip y 411.2..413.6
            for (s = [-1, 1]) translate([s > 0 ? 10.5 : -13.5, 415.6, 25]) cube([3.0, 8.4, 2.0]);   // U-foot wings beside the vent
        }
        translate([-10.0, 411.0, 31.8]) cube([20.0, 2.6, 2.2]);                     // tongue slot (1.5 mm ledges at x +-8.3..10.0)
        translate([-6.5, 413.4, 33.8]) cube([13.0, 2.4, 3.0]);                      // AO: port / tube notch
    }
}
module airspeed_tray() {
    // v5.9 AM: slide-in PETG tray for Matek ASPD-4525 / Holybro MS4525DO (20 x 20 mm board, 15 mm M2.5 holes; a flat
    //          platform, so foam tape also works). Platform y 391.0..411.0, z 32.0..33.8; tongue x +-9.8, y 411.0..413.4.
    //          Put a 3 mm EVA pad under the platform rear (y 391..399): it rests on the pack top (z 28.4).
    difference() {
        union() {
            translate([-11.25, 391.0, 32.0]) cube([22.5, 20.0, 1.8]);              // platform
            translate([-9.8, 411.0, 32.0]) cube([19.6, 2.4, 1.8]);                 // tongue: 0.2 mm side / top / bottom / front clearance
            for (s = [-1, 1]) translate([s > 0 ? 10.25 : -11.25, 391.0, 33.8]) cube([1.0, 20.0, 1.4]);   // lips, 20.5 mm apart
        }
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * 7.5, 401.0 + sy * 7.5, 32.9]) cylinder(h = 6, d = 2.6, center = true, $fn = 16);
    }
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
ant_el_bore = 3.8;  ant_coax_bore = 1.8;  crsf_d = 6.8;  // v5.14 BF: 6.8 mm clears JST-GH 4-pin plug without de-pinning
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
    hull() { translate([338, -227, 8.2]) sphere(d = crsf_d, $fn = 16); translate([338, -208.3, 8.0]) sphere(d = crsf_d, $fn = 16); }   // v5.14 BD+BF
}
module full_airframe_v5_15() {
    difference() {
        outer();
        if (include_bays) { bays(); hatch_cuts(); magnet_pockets_airframe(); rx_features(); }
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
function gear_leg_pts(s) = let(R = gear_coil_d/2, cx = gear_xr + R, n = round(24*gear_coil_n), tot = 360*gear_coil_n, ax = gear_xw - 14, az = z_axle_main + 4, p = gear_wire_d + 0.3) concat(
    [[0, gear_slot_y, gear_run_z], [s*(gear_xr - gear_bend_r), gear_slot_y, gear_run_z]],
    [for (a = [15:15:90]) [s*(gear_xr - gear_bend_r + gear_bend_r*sin(a)), gear_slot_y, gear_run_z - gear_bend_r + gear_bend_r*cos(a)]],
    [for (k = [0:n]) let(a = 180 + tot*k/n) [s*(cx + R*cos(a)), gear_slot_y - p*(tot*k/n)/360, gear_coil_z + R*sin(a)]],
    [[s*ax, gear_slot_y - p*gear_coil_n, az], [s*(gear_xw - 8), gear_slot_y - p*gear_coil_n, z_axle_main], [s*(gear_xw + 11), gear_slot_y - p*gear_coil_n, z_axle_main]]);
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
    gear_wire_path([[0, nose_pivot[1], 18], [0, nose_pivot[1], -61]], 4);                    // v5.27 PC: 4 mm Ti-6Al-4V steering shaft, 79 mm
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
  ["C1", -80,  80,  298,  BIG], ["C2", -80, 80,  78, 298], ["C3", -80, 80, -142, 78],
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
else if (part == "cover_pi")             cover("pi");       // v5.27 PD
else if (part == "pi_tray")              pi_tray();         // v5.27 PD
else if (part == "nose_bump")            nose_bump();       // v5.27 PC
else if (part == "nose_yoke")            nose_yoke();       // v5.27 PC
else if (part == "nose_arm_R")           nose_arm();        // v5.27 PC
else if (part == "nose_arm_L")           mirror([1, 0, 0]) nose_arm();
else if (part == "nose_cap")             nose_cap();        // v5.27 PC
else if (part == "cover_esc_R")          cover("esc_R");
else if (part == "cover_servo")          cover("servo");
else if (part == "cover_elevon_servo_R") cover("elevon_servo_R");
else if (part == "cover_elevon_servo2_R") cover("elevon_servo2_R");   // v5.22 JA
else if (part == "cover_steer")          cover("steer");
else if (part == "cover_rx")             cover("rx");
else if (part == "cover_gps")            cover("gps");    // v5.26 NE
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
else if (part == "gear_cap_R")           gear_cap(1);
else if (part == "gear_wire_form")       gear_wire_form();   // reference: not printed
else if (part == "camera_seat" || part == "camera_seat_DJI") camera_seat(cam_dji);
else if (part == "camera_seat_HDZero")   camera_seat(cam_hdz);
else if (part == "vtx_tray_HDZero")      vtx_tray_hdz();
else if (part == "belly_scoop")          belly_scoop();
else if (part == "nose_rib")             nose_rib();          // v5.25 MD
else if (part == "nose_plate")           nose_plate();        // v5.25 MD
else if (part == "battery_floor")        battery_floor();     // v5.24 LC
else if (part == "antenna_stalk_R")      antenna_stalk(1);
else if (part == "antenna_stalk_L")      antenna_stalk(-1);
else if (part == "antenna_stalk_HDZero") antenna_stalk(1, hdz_coax_d);
else if (part == "antenna_blank_L")      antenna_blank(-1);
else if (part == "gear_preview")         gear_preview();
else if (part == "gear_cap_L")           gear_cap(-1);
else for (c = CELLS) if (c[0] == part) intersection() { body_core(); cell(c); }