X-40 v5.16 (2026-12-20) = v5.15 airframe and fixed landing gear (no geometry change) + flight-control requirement list.
Print, assemble and wire exactly as v5.15 (use the v5.15 folder: SCAD, x40_v5_15_print_parts.zip, outer-mold STL).

Files in this folder
  x40_v5_16_arduplane_baseline.param   load in Mission Planner (Config > Full Parameter List > Load from file), then reboot
  x40_ground_telemetry.py              ground app: fence map, nearest-edge distance, stall warning, CSV log
                                       python3 x40_ground_telemetry.py --selftest
                                       python3 x40_ground_telemetry.py --port <EdgeTX USB serial> --fence site.waypoints
                                       (radio: EdgeTX USB mode "Telem Mirror"; needs pyserial and matplotlib)
  x40_v5_16_simulation_results.json    parameter checks, ground-app self test, retract-gear study results
  X40_v5.16飛控需求整合報告.pdf          report (requirement mapping, parameter changes, retract-gear study)
  x40_v5_16_retract_gear_study_NOT_ADOPTED.zip   retract-gear study files, NOT for building or flight

Only wiring addition: join the two ESC TLM pads to the UART2 RX pad (through the existing ESC-to-FC channel).
If the HAKRC 35A has no telemetry output, set SERIAL2_PROTOCOL -1 and remove the SERVO_BLH_* lines.
Bench first (props off): DShot on S3/S4, ESC telemetry in the OSD, fence enable on arming, OSD fields on the N3 goggles.
Estimated take-off mass about 1466 g (not weighed).
