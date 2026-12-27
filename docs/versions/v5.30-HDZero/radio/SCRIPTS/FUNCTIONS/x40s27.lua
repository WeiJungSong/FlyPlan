-- x40s27.lua  X-40 v5.27 stall / overspeed / sensor / fence alerts on the radio (EdgeTX function script)
-- x40s27 (v5.27, 1.82 kg): same speeds and alerts as x40s26. New: brake lock. GV8 is 1 only while the height sensor reads
--           0.02 .. 0.30 m in two telemetry frames in a row, the last one not older than 1 s; the radio logic lets the brake button through
--           only then. No height sensor or no telemetry: GV8 0, no brake. Remove x40s26 from Special Functions.
-- x40s26 (v5.26, 1.64 kg): speed limits 11 / 13 / 26 / 28 m/s (x40s23: 12 / 14 / 24 / 26). Nothing else changed. Remove x40s23 from Special Functions.
-- x40s23 (2026-12-23): the fence no longer switches to RTL (FENCE_ACTION 0), the pilot turns back. New spoken alerts:
--           "fence, turn back"  : flying away from the arming point and more than 150 m out, or earlier when the ground speed is so high that a
--                                 3 s reaction plus the turn would go past about 290 m (300 m visual ring). Every 4 s; beyond 180 m every 2.5 s
--                                 with a long haptic. Silent while flying back and in RTL, TAKEOFF and AUTOLAND (they fly their own path).
--           "too high, descend" : more than 36 m above the arming point (fence ceiling 41 m), every 4 s.
--           New sound files /SOUNDS/en/x40far.wav, x40high.wav. Everything else unchanged from x40s22. Remove x40s22 from Special Functions.
-- v5.22 targets 10, 11, 26: spoken alerts for sensor faults that the autopilot does not act on by itself:
--           "height sensor" : barometer height and GPS height differ by more than 10 m for 3 s in the air
--                             -> switch CH9 to GPS height. In AUTO switch to FBWA first.
--           "GPS"           : fewer than 6 satellites for 2 s, or the position jumps faster than 60 m/s
--                             -> switch to FBWA within 3 s and fly home by eye. Do not use RTL.
--                             GV9 is set to 1 while this alert is on; the CH7 logic then switches the fence off.
--           "fence off"     : airborne above 8 m with the fence disabled -> check the CH7 logic.
--           Sound files: /SOUNDS/en/x40baro.wav, x40gps.wav, x40fnc.wav (tones are used when a file is missing).
--           Stall / overspeed logic and thresholds unchanged from x40s21.
-- v5.21 HB: thresholds 12.0 / 14.0 m/s (= AIRSPEED_STALL / AIRSPEED_MIN of v5.21; stall alert below 13.2 m/s wings level).
--           Logic unchanged. Remove x40s20 from Special Functions.
-- v5.20 GF: renamed from x40st519.lua. EdgeTX Function scripts need a file name of 6 characters or less (without .lua);
--           the 8-character v5.19 name cannot be selected in Special Functions. Logic unchanged from v5.19.
-- v5.19 fixes on top of v5.18 rev3 x40st3.lua:
--   1. ASPD_FAULT detection: decodes ground speed from CRSF 0x02 GPS and 0x5005 (bit 28 = 0). If armed with
--      aspd < 2.0 m/s while (gspd >= 6.0 m/s) OR (relative altitude h >= 5.0 m), raises ASPD_FAULT (haptic +
--      distinct two-tone warble every 5 s) instead of staying silently stuck in GND on a blocked pitot tube.
--   2. Arming-before-0x5004 race fixed: L.href stays nil until the first 0x5004 frame arrives (previously locked
--      to 0, causing a false runway STALL alarm whenever baro offset > 3 m arrived after 0x5001 arming).
--   3. Dive recovery from STALL directly into FAST/OVSPD now clears in_stall cleanly.
-- Install: copy to /SCRIPTS/FUNCTIONS/x40s27.lua on the RadioMaster Pocket SD card (replaces x40s23 in the model).
-- Model > Special Functions: switch ON (always), function "Lua Script", value x40s27, repeat ON.
-- Needs ArduPilot CRSF passthrough (RC_OPTIONS bit 8) and FRSKY_OPTIONS 1 (airspeed flag in 0x5005).
-- Do not run another script that also calls crossfireTelemetryPop() (e.g. Yaapu) at the same time.

local VS1G, VMIN = 11.0, 13.0            -- m/s, must match AIRSPEED_STALL / AIRSPEED_MIN
local VFAST, VMAX = 26.0, 28.0           -- m/s, rev3 overspeed: early warning / AIRSPEED_MAX
local HYST, STALE = 0.5, 2.0             -- m/s, s
local UP_M, DOWN_M, SIG_M = 3.0, 1.5, 4.0
local FAULT_ALT_M = 5.0                  -- m above arming ref where aspd < 2 m/s is an airborne pitot fault

local BARO_M, BARO_S = 10.0, 3.0         -- m, s: barometer against GPS height
local SATS_MIN, SATS_S = 6, 2.0          -- satellites, s
local JUMP_MS = 60.0                     -- m/s implied by two GPS positions
local FENCE_M = 8.0                      -- m
local FAR_M, RADIUS_M = 150.0, 180.0     -- m from the arming point: warning = FENCE_RADIUS - FENCE_MARGIN_XY, fence = FENCE_RADIUS
local REACT_S, RING_M = 4.0, 270.0       -- s, m: warn when distance + v x 4 s + v^2 / 9 (turn) > 270 m, v = outward ground speed
local BRK_LO, BRK_HI, BRK_S = 0.02, 0.30, 1.0   -- m, m, s: brake lock (height sensor, on the wheels it reads about 0.10 m)
local HIGH_M = 36.0                      -- m above the arming point: FENCE_ALT_MAX - FENCE_MARGIN

local function now() return getTime() / 100.0 end           -- getTime(): 10 ms ticks

-- ---------- passthrough decoders (inverse of AP_Frsky_SPort::prep_number) ----------
local function bits(v, off, n) return math.floor(v / 2 ^ off) % (2 ^ n) end
local function dec21(raw)                                    -- 2 digits, power 1, sign at bit 8
  local m = bits(raw, 1, 7); if raw % 2 == 1 then m = m * 10 end
  if bits(raw, 8, 1) == 1 then m = -m end
  return m
end
local function dec32(raw)                                    -- 3 digits, power 2, sign at bit 12
  local m = bits(raw, 2, 10) * 10 ^ (raw % 4)
  if bits(raw, 12, 1) == 1 then m = -m end
  return m
end

local T = { armed = false, aspd = nil, t_aspd = -99, gspd = nil, t_gspd = -99,
            vspd = nil, roll = nil, pitch = nil, t_att = -99,
            hrel = nil, thr = nil, fence = false, fence_on = nil,
            galt = nil, sats = nil, lat = nil, lon = nil, t_pos = -99, jump = 0, crs = nil, mode = nil }

local function on_did(id, v, t)
  if id == 0x5005 then
    T.vspd = dec21(bits(v, 0, 9)) / 10.0
    if bits(v, 28, 1) == 1 then
      T.aspd = dec21(bits(v, 9, 8)) / 10.0; T.t_aspd = t
    else
      T.gspd = dec21(bits(v, 9, 8)) / 10.0; T.t_gspd = t
    end
  elseif id == 0x5006 then
    T.roll = bits(v, 0, 11) * 0.2 - 180.0; T.pitch = bits(v, 11, 10) * 0.2 - 90.0; T.t_att = t
    local rg = bits(v, 22, 10) * (bits(v, 21, 1) == 1 and 10 or 1) / 100.0          -- height sensor, m (0 = no reading)
    T.n_low = (rg >= BRK_LO and rg <= BRK_HI) and (T.n_low or 0) + 1 or 0; T.rng = rg
  elseif id == 0x5001 then
    T.mode = bits(v, 0, 5) - 1; T.armed = bits(v, 8, 1) == 1; T.fence = bits(v, 14, 1) == 1; T.fence_on = bits(v, 13, 1) == 1
    local th = bits(v, 19, 7); local m = th % 64; if th >= 64 then m = -m end
    T.thr = m / 0.63
  elseif id == 0x5004 then
    T.hrel = dec32(bits(v, 12, 13)) / 10.0
  end
end

local function u32le(d, i) return d[i] + d[i + 1] * 256 + d[i + 2] * 65536 + d[i + 3] * 16777216 end

local function i32be(d, i)
  local v = d[i] * 16777216 + d[i + 1] * 65536 + d[i + 2] * 256 + d[i + 3]
  if v >= 2147483648 then v = v - 4294967296 end
  return v / 1e7
end

-- CRSF GPS frame: lat, lon (1e-7 deg), ground speed (0.1 km/h), course, altitude (m + 1000), satellites; all big-endian
local function on_gps(d, t)
  T.gspd = (d[9] * 256 + d[10]) / 36.0; T.t_gspd = t
  if #d >= 12 then T.crs = (d[11] * 256 + d[12]) / 100.0 end                -- ground course, deg
  if #d < 15 then return end
  local lat, lon = i32be(d, 1), i32be(d, 5)
  if T.lat ~= nil and t - T.t_pos > 0.05 and t - T.t_pos < 3.0 then
    local dn, de = (lat - T.lat) * 111320.0, (lon - T.lon) * 111320.0 * math.cos(math.rad(lat))
    if math.sqrt(dn * dn + de * de) / (t - T.t_pos) > JUMP_MS and math.sqrt(dn * dn + de * de) > 15 then T.jump = t end
  end
  T.lat, T.lon, T.t_pos = lat, lon, t
  T.galt = d[13] * 256 + d[14] - 1000; T.sats = d[15]
end

local function pump(t)
  for _ = 1, 16 do
    local cmd, d = crossfireTelemetryPop()
    if cmd == nil then return end
    if cmd == 0x02 and d ~= nil and #d >= 10 then
      on_gps(d, t)
    elseif (cmd == 0x80 or cmd == 0x7F) and d ~= nil and #d >= 1 then
      if d[1] == 0xF0 and #d >= 7 then
        on_did(d[2] + d[3] * 256, u32le(d, 4), t)
      elseif d[1] == 0xF2 and #d >= 2 then
        for k = 0, d[2] - 1 do
          local o = 3 + 6 * k
          if o + 5 <= #d then on_did(d[o] + d[o + 1] * 256, u32le(d, o + 2), t) end
        end
      end
    end
  end
end

-- ---------- airborne latch (same rules as x40_pi_stall_logger_v5_19.py) ----------
local L = { in_air = false, href = nil, armed = false, t_low = nil, t_sig = nil, hist = {} }

local function latch(t)
  if not T.armed then L.in_air = false; L.armed = false; L.href = nil; L.t_low = nil; L.t_sig = nil; return false end
  if not L.armed then L.armed = true; L.href = T.hrel end
  if L.href == nil and T.hrel ~= nil then L.href = T.hrel end
  local h = (T.hrel ~= nil and L.href ~= nil) and (T.hrel - L.href) or nil
  local gfresh = T.gspd ~= nil and t - T.t_gspd <= STALE
  local slow = (not gfresh or T.gspd < 5.0) and (T.aspd == nil or T.aspd < 5.0)
  if not L.in_air then
    if h ~= nil and h >= UP_M and not slow then L.in_air = true; L.t_low = nil; L.t_sig = nil; L.hist = {} end
    return L.in_air
  end
  if T.hrel then L.hist[#L.hist + 1] = { t, T.hrel }; while #L.hist > 0 and t - L.hist[1][1] > 1.0 do table.remove(L.hist, 1) end end
  local function touchdown()
    L.in_air = false; L.t_low = nil; L.t_sig = nil
    if #L.hist > 0 then local s = 0; for _, x in ipairs(L.hist) do s = s + x[2] end; L.href = s / #L.hist end
  end
  if slow then touchdown(); return false end
  if h ~= nil and h < DOWN_M then L.t_low = L.t_low or t else L.t_low = nil end
  local sig = (h == nil or h < SIG_M) and T.vspd ~= nil and math.abs(T.vspd) < 0.7 and T.pitch ~= nil
              and T.pitch >= 1.5 and T.pitch <= 7.5 and T.roll ~= nil and math.abs(T.roll) < 4.0
              and T.thr ~= nil and T.thr <= 20
  if sig then L.t_sig = L.t_sig or t else L.t_sig = nil end
  if (L.t_low and t - L.t_low >= 0.3) or (L.t_sig and t - L.t_sig >= 0.4) then touchdown() end
  return L.in_air
end

local prev, in_stall, last_tx = nil, false, -99

local function state(t)
  if not T.armed then return 'DIS' end
  if T.aspd == nil or t - T.t_aspd > STALE then return 'NODATA' end
  local h = (T.hrel ~= nil and L.href ~= nil) and (T.hrel - L.href) or nil
  local gfresh = T.gspd ~= nil and t - T.t_gspd <= STALE
  if T.aspd < 2.0 and ((gfresh and T.gspd >= 6.0) or (h ~= nil and h >= FAULT_ALT_M)) then
    return 'ASPD_FAULT'
  end
  if not L.in_air then return 'GND' end
  local bank = 0
  if T.roll ~= nil and t - T.t_att <= STALE then bank = math.min(math.abs(T.roll), 75) end
  local vwarn = 1.1 * VS1G / math.sqrt(math.cos(math.rad(bank)))
  local sx = (prev == 'STALL') and vwarn + HYST or vwarn
  local lx = (prev == 'LOW' or prev == 'STALL') and VMIN + HYST or VMIN
  if T.aspd < sx then return 'STALL' end
  if T.aspd < lx then return 'LOW' end
  local ox = (prev == 'OVSPD') and VMAX - HYST or VMAX
  local fx = (prev == 'FAST' or prev == 'OVSPD') and VFAST - HYST or VFAST
  if T.aspd >= ox then return 'OVSPD' end
  if T.aspd >= fx then return 'FAST' end
  return 'OK'
end

local function alert(t, s)
  if s == 'STALL' then
    in_stall = true
    if prev ~= 'STALL' or t - last_tx >= 1.0 then
      playHaptic(300, 100, PLAY_NOW); playTone(2400, 250, 50, PLAY_NOW); playTone(2400, 250, 0, 0)
      last_tx = t
    end
  elseif s == 'LOW' then
    if (prev ~= 'LOW' and prev ~= 'STALL') or t - last_tx >= 3.0 then playTone(1600, 150, 0, PLAY_NOW); last_tx = t end
  elseif s == 'OVSPD' then
    in_stall = false
    if prev ~= 'OVSPD' or t - last_tx >= 1.0 then
      playHaptic(150, 80, PLAY_NOW); playTone(3000, 120, 40, PLAY_NOW); playTone(3000, 120, 0, 0); last_tx = t
    end
  elseif s == 'FAST' then
    in_stall = false
    if (prev ~= 'FAST' and prev ~= 'OVSPD') or t - last_tx >= 3.0 then playTone(2000, 100, 0, PLAY_NOW); last_tx = t end
  elseif s == 'ASPD_FAULT' then
    if prev ~= 'ASPD_FAULT' or t - last_tx >= 5.0 then
      playHaptic(150, 60, PLAY_NOW); playTone(800, 250, 50, PLAY_NOW); playTone(550, 250, 0, 0); last_tx = t
    end
  elseif s == 'NODATA' and L.in_air then
    if t - last_tx >= 5.0 then playTone(600, 400, 0, 0); last_tx = t end
  end
  if in_stall and (s == 'OK' or s == 'GND' or s == 'DIS') then
    in_stall = false; playTone(1200, 80, 60, 0); playTone(1800, 80, 0, 0); last_tx = t
  end
end

-- ---------- v5.22 sensor alerts, independent of the speed state ----------
local S = { gv = false, g0 = nil, b0 = nil, tb = nil, ts = nil, last = { baro = -99, gps = -99, fence = -99, far = -99, high = -99 }, on = { baro = false, gps = false, fence = false, far = false, high = false }, busy = -99, lat0 = nil, lon0 = nil, dist = 0, vout = 0 }

local function say(name, f1, f2, t, gap, hap)
  if t - S.last[name] < (gap or 6.0) or t < S.busy then return end      -- never two voices on top of each other
  S.last[name] = t; S.busy = t + ({ baro = 2.8, gps = 3.3, fence = 1.3, far = 2.1, high = 2.1 })[name]
  playHaptic(hap or 200, 80, PLAY_NOW)
  local fn = ({ baro = '/SOUNDS/en/x40baro.wav', gps = '/SOUNDS/en/x40gps.wav', fence = '/SOUNDS/en/x40fnc.wav',
               far = '/SOUNDS/en/x40far.wav', high = '/SOUNDS/en/x40high.wav' })[name]
  local h = io and io.open and io.open(fn, 'r') or nil
  if h ~= nil then io.close(h); playFile(fn) else playTone(f1, 200, 60, PLAY_NOW); playTone(f2, 200, 60, 0); playTone(f1, 200, 0, 0) end
end

local function sensors(t)
  local gfresh = T.galt ~= nil and t - T.t_pos <= STALE
  if not T.armed then S.g0 = nil; S.b0 = nil; S.tb = nil; S.ts = nil; S.on.baro = false; S.on.gps = false; S.on.fence = false; S.on.far = false; S.on.high = false; S.lat0 = nil; S.lon0 = nil; S.dist = 0; S.vout = 0; return end
  if S.g0 == nil and gfresh and T.hrel ~= nil and not L.in_air then S.g0 = T.galt; S.b0 = T.hrel end      -- both heights at arming
  -- barometer against GPS height
  local d = (S.g0 ~= nil and gfresh and T.hrel ~= nil) and math.abs((T.galt - S.g0) - (T.hrel - S.b0)) or 0
  if L.in_air and d > BARO_M then S.tb = S.tb or t elseif d < BARO_M - 3 then S.tb = nil end
  S.on.baro = S.tb ~= nil and t - S.tb >= BARO_S
  -- satellites and position jumps
  if T.sats ~= nil and T.sats < SATS_MIN then S.ts = S.ts or t else S.ts = nil end
  S.on.gps = L.in_air and ((S.ts ~= nil and t - S.ts >= SATS_S) or (T.t_pos > 0 and t - T.t_pos > 5.0 and t - T.t_att <= STALE) or t - T.jump < 6.0 and T.jump > 0)
  if S.on.gps ~= S.gv then   -- GV9 = 1 while the GPS alert is on: the CH7 logic switches the fence off (a wrong position must not trigger RTL)
    S.gv = S.on.gps; if model and model.setGlobalVariable then model.setGlobalVariable(8, 0, S.on.gps and 1 or 0) end
  end
  local h = (T.hrel ~= nil and S.b0 ~= nil) and T.hrel - S.b0 or 0
  S.on.fence = L.in_air and T.fence_on == false and h > FENCE_M
  -- distance and height from the arming point (FENCE_ACTION 0: nothing turns the aircraft back except the pilot)
  if S.lat0 == nil and gfresh and T.sats ~= nil and T.sats >= SATS_MIN then S.lat0 = T.lat; S.lon0 = T.lon end
  if S.lat0 ~= nil and gfresh then
    local dn, de = (T.lat - S.lat0) * 111320.0, (T.lon - S.lon0) * 111320.0 * math.cos(math.rad(S.lat0))
    S.dist = math.sqrt(dn * dn + de * de)
    -- outward ground speed: course against the direction from the arming point to the aircraft
    S.vout = (S.dist > 5 and T.crs ~= nil) and T.gspd * (dn * math.cos(math.rad(T.crs)) + de * math.sin(math.rad(T.crs))) / S.dist or 0
  end
  local own = T.mode == 11 or T.mode == 13 or T.mode == 26                 -- RTL, TAKEOFF, AUTOLAND
  local lim = S.on.far and 10 or 0                                         -- hysteresis, m
  S.on.far = L.in_air and not S.on.gps and not own and gfresh and S.vout > 1
             and (S.dist > FAR_M - lim or S.dist + S.vout * REACT_S + S.vout * S.vout / 9 > RING_M - lim)
  S.on.high = L.in_air and h > (S.on.high and HIGH_M - 2 or HIGH_M)
  if S.on.gps then say('gps', 1000, 500, t) end
  if S.on.far then if S.dist > RADIUS_M then say('far', 1800, 900, t, 2.5, 600) else say('far', 1800, 900, t, 4.0) end end
  if S.on.high then say('high', 1500, 1500, t, 4.0) end
  if S.on.baro then say('baro', 700, 1400, t) end
  if S.on.fence then say('fence', 900, 900, t) end
end

-- ---------- v5.27 brake lock ----------
local BK = { gv = nil }
local function brake(t)
  local on = (T.n_low or 0) >= 2 and t - T.t_att <= BRK_S
  if on ~= BK.gv then BK.gv = on; if model and model.setGlobalVariable then model.setGlobalVariable(7, 0, on and 1 or 0) end end
end

local function run(event)
  local t = now()
  pump(t)
  latch(t)
  local s = state(t)
  alert(t, s)
  sensors(t)
  brake(t)
  prev = s
  return 0
end

-- exported for the desktop test harness (x40_lua_test.lua / ovs_test.lua); EdgeTX ignores extra fields
return { run = run, _T = T, _L = L, _state = state, _latch = latch, _on_did = on_did, _pump = pump, _S = S, _sensors = sensors, _on_gps = on_gps, _BK = BK }
