-- x40s21.lua  X-40 v5.21 stall / overspeed / airspeed-fault alert on the radio (EdgeTX function script)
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
-- Install: copy to /SCRIPTS/FUNCTIONS/x40s21.lua on the RadioMaster Pocket SD card (replaces x40s20 in the model).
-- Model > Special Functions: switch ON (always), function "Lua Script", value x40s21, repeat ON.
-- Needs ArduPilot CRSF passthrough (RC_OPTIONS bit 8) and FRSKY_OPTIONS 1 (airspeed flag in 0x5005).
-- Do not run another script that also calls crossfireTelemetryPop() (e.g. Yaapu) at the same time.

local VS1G, VMIN = 12.0, 14.0            -- m/s, must match AIRSPEED_STALL / AIRSPEED_MIN
local VFAST, VMAX = 24.0, 26.0           -- m/s, rev3 overspeed: early warning / AIRSPEED_MAX
local HYST, STALE = 0.5, 2.0             -- m/s, s
local UP_M, DOWN_M, SIG_M = 3.0, 1.5, 4.0
local FAULT_ALT_M = 5.0                  -- m above arming ref where aspd < 2 m/s is an airborne pitot fault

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
            hrel = nil, thr = nil, fence = false }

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
  elseif id == 0x5001 then
    T.armed = bits(v, 8, 1) == 1; T.fence = bits(v, 14, 1) == 1
    local th = bits(v, 19, 7); local m = th % 64; if th >= 64 then m = -m end
    T.thr = m / 0.63
  elseif id == 0x5004 then
    T.hrel = dec32(bits(v, 12, 13)) / 10.0
  end
end

local function u32le(d, i) return d[i] + d[i + 1] * 256 + d[i + 2] * 65536 + d[i + 3] * 16777216 end

local function pump(t)
  for _ = 1, 16 do
    local cmd, d = crossfireTelemetryPop()
    if cmd == nil then return end
    if cmd == 0x02 and d ~= nil and #d >= 10 then
      -- CRSF GPS frame: bytes 9..10 big-endian groundspeed in 0.1 km/h -> / 36.0 = m/s
      T.gspd = (d[9] * 256 + d[10]) / 36.0; T.t_gspd = t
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

local function run(event)
  local t = now()
  pump(t)
  latch(t)
  local s = state(t)
  alert(t, s)
  prev = s
  return 0
end

-- exported for the desktop test harness (x40_lua_test.lua / ovs_test.lua); EdgeTX ignores extra fields
return { run = run, _T = T, _L = L, _state = state, _latch = latch, _on_did = on_did, _pump = pump }
