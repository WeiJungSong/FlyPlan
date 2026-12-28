-- desktop test of x40s27.lua: builds CRSF frames, runs the script, records what it says
local T0, clock, q, said = 0, 0, {}, {}
PLAY_NOW = 1
function getTime() return clock * 100 end
function playHaptic() end
function playTone(f) said[#said + 1] = { clock, 'tone' .. f } end
function playFile(f) said[#said + 1] = { clock, f:match('x40%a+') } end
function crossfireTelemetryPop() local x = table.remove(q, 1); if x then return x[1], x[2] end end
local real = io.open; io.open = function(f, m) if f:match('^/SOUNDS') then return real(arg[0], 'r') end return real(f, m) end
local M = dofile(arg[1])
local function prep(num, digits, power)  -- AP_Frsky_SPort::prep_number
  local a, r = math.abs(math.floor(num + .5)), 0
  if digits == 2 and power == 1 then if a < 100 then r = a * 2 elseif a < 990 then r = math.floor(a / 10 + .5) * 2 + 1 else r = 0xFF end; if num < 0 then r = r + 256 end
  elseif digits == 3 and power == 1 then if a < 1000 then r = a * 2 elseif a < 10240 then r = math.floor(a / 10 + .5) * 2 + 1 else r = 2047 end
  elseif digits == 3 and power == 2 then
    if a < 1000 then r = a * 4 elseif a < 10000 then r = math.floor(a / 10 + .5) * 4 + 1 elseif a < 100000 then r = math.floor(a / 100 + .5) * 4 + 2 else r = math.floor(a / 1000 + .5) * 4 + 3 end
    if num < 0 then r = r + 4096 end end
  return r end
local function pt(id, v) local d = { 0xF0, id % 256, id // 256 }; for i = 0, 3 do d[#d + 1] = (v // 256 ^ i) % 256 // 1 end; q[#q + 1] = { 0x80, d } end
local function be(v, n) local o = {}; v = v % (256 ^ n) // 1; for i = n - 1, 0, -1 do o[#o + 1] = v // (256 ^ i) % 256 // 1 end; return o end
local function cat(...) local o = {}; for _, t in ipairs({ ... }) do for _, x in ipairs(t) do o[#o + 1] = x end end; return o end
local function frame(s)
  pt(0x5001, (s.mode or 5) + 1 + 256 * (s.arm and 1 or 0) + 2 ^ 13 * (s.fence and 1 or 0) + 2 ^ 19 * math.floor((s.thr or 50) * .63))
  pt(0x5005, 2 ^ 28 + prep(s.asp * 10, 2, 1) * 512 + prep((s.vz or 0) * 10, 2, 1)); pt(0x5006, math.floor(((s.roll or 0) + 180) / .2 + .5) + math.floor(((s.pitch or 3) + 90) / .2 + .5) * 2048 + prep(math.floor((s.rng or 0) * 100 + .5), 3, 1) * 2097152)
  pt(0x5004, prep(s.h * 10, 3, 2) * 4096)
  if s.gps ~= false then q[#q + 1] = { 0x02, cat(be(math.floor((25.01 + (s.n or 0) / 111320) * 1e7), 4), be(math.floor((121.46 + (s.e or 0) / 100880) * 1e7), 4), be(math.floor(s.gs * 36), 2), be(math.floor((s.crs or 0) * 100), 2), be(math.floor((s.galt or s.h) + 12.5) + 1000, 2), { s.sats or 14 }) } end
end
local fails = 0
local function case(name, f, want, tmax, forbid)
  M._S.g0 = nil; M._S.b0 = nil; M._S.last = { baro = -99, gps = -99, fence = -99, far = -99, high = -99 }; M._S.busy = -99; M._T.armed = false; M._T.jump = 0; M._T.lat = nil; said = {}; clock = clock + 100; M.run(0); local t0 = clock
  for i = 0, 400 do local t = i * .1; clock = t0 + t; local s = f(t); s.arm = t > 1; if i % 2 == 0 then frame(s) end; for _ = 1, 3 do M.run(0) end end
  local hit; local bad = false
  for _, x in ipairs(said) do if x[2] == want and not hit then hit = x[1] - t0 end; if forbid and x[2]:match(forbid) then bad = true end end
  local ok = (want == nil or (hit and hit <= tmax)) and not bad; if not ok then fails = fails + 1 end
  print(string.format('%-44s %s  first %s at %s s', name, ok and 'PASS' or 'FAIL', tostring(want), hit and string.format('%.1f', hit) or '-'))
end
local function base(t) local h = t < 5 and 0 or math.min(30, (t - 5) * 5); return { asp = t < 4 and 0 or 17, gs = t < 4 and 0 or 17, h = h, n = math.max(0, t - 4) * 17 % 200, fence = true } end
local function mk(g) return function(t) local s = base(t); s.n = 60 * math.sin(math.max(0, t - 4) * .28); s.e = 60 * math.cos(math.max(0, t - 4) * .28); s.crs = (360 - math.deg(math.max(0, t - 4) * .28)) % 360; g(s, t); return s end end
case('normal flight: silent', mk(function() end), nil, 0, 'x40')
case('barometer frozen in climb', mk(function(s, t) s.galt = s.h; if t > 7 then s.h = 10 end end), 'x40baro', 13)
case('barometer drift +15 m', mk(function(s, t) s.galt = s.h; if t > 20 then s.h = s.h + 15 end end), 'x40baro', 24)
case('GPS satellites drop to 4', mk(function(s, t) if t > 20 then s.sats = 4 end end), 'x40gps', 23)
case('GPS position jump 100 m', mk(function(s, t) if t > 20 then s.n = s.n + 100 end end), 'x40gps', 21)
case('GPS frames stop', mk(function(s, t) if t > 20 then s.gps = false end end), 'x40gps', 26.5)
case('fence off in the air', mk(function(s, t) s.fence = false end), 'x40fnc', 9)
case('fence off on the ground: silent', function(t) return { asp = 0, gs = 0, h = 0, fence = false } end, nil, 0, 'x40')
case('stall 10.5 m/s', mk(function(s, t) if t > 20 then s.asp = 10.5 end end), 'tone2400', 21)
case('pitot reads zero in the air', mk(function(s, t) if t > 20 then s.asp = 0 end end), 'tone800', 21)
case('overspeed 29 m/s', mk(function(s, t) if t > 20 then s.asp = 29 end end), 'tone3000', 21)
local function line(lim, v, m) return function(t) local s = base(t); v = v or 17; s.n = math.min(lim, math.max(0, t - 4) * v); s.gs = t < 4 and 0 or v; s.e = 0; s.crs = 0; s.mode = m; return s end end
case('17 m/s outward: turn back at 150 m', line(400), 'x40far', 13.4)
case('27 m/s outward: turn back before 90 m', line(900, 27), "x40far", 7.6)
case('130 m out at 17 m/s: silent', function(t) local s = line(400)(t); if t > 11.6 then s.n = 129; s.crs = 90 end; return s end, nil, 0, 'x40')
case('200 m out but flying back: silent', function(t) local s = base(t); s.e = 0; s.n = t < 4 and 0 or (t < 15 and (t - 4) * 17 or 187 - (t - 15) * 8); s.crs = (t < 12.2) and 0 or 180; return s end, nil, 0, 'x40')
case('AUTOLAND circuit 250 m: silent', line(250, 17, 26), nil, 0, 'x40')
case('TAKEOFF circle 153 m: silent', line(153, 17, 13), nil, 0, 'x40')
case('38 m high: descend', mk(function(s, t) if t > 15 then s.h = 30 + math.min(8, t - 15) end end), 'x40high', 23)
case('34 m high: silent', mk(function(s, t) if t > 15 then s.h = 30 + math.min(4, t - 15) end end), nil, 0, 'x40')
case('GPS lost while far: only the GPS voice', mk(function(s, t) s.n = 0; s.e = 0; if t > 5 then s.n = math.min(300, (t - 5) * 17) end; if t > 9 then s.sats = 4 end end), 'x40gps', 12, 'x40far')
case('beyond 180 m', line(400), 'x40far', 15); local a, b = {}, true
for _, x in ipairs(said) do if x[2] == 'x40far' then a[#a + 1] = x[1] end end
for i = 4, #a do if a[i] - a[i - 1] > 2.8 or a[i] - a[i - 1] < 2.1 then b = false end end
if not b or #a < 8 then fails = fails + 1 end; print(string.format('repeats beyond the fence: %d voices, last gap %.1f s  %s', #a, a[#a] - a[#a - 1], b and 'PASS' or 'FAIL'))
-- brake lock: GV8 (index 7)
local gv = {}; model = { setGlobalVariable = function(i, fm, v) gv[i] = v end }
local function lock(name, rng, want, stop)
  M._BK.gv = nil; gv[7] = nil; clock = clock + 100; local t0 = clock; M._T.n_low = 0
  for i = 0, 30 do clock = t0 + i * .1; if i % 2 == 0 and not (stop and i > stop) then frame({ asp = 12, gs = 12, h = 0, arm = true, fence = true, rng = type(rng) == 'function' and rng(i) or rng }) end; for _ = 1, 3 do M.run(0) end end
  local ok = gv[7] == want; if not ok then fails = fails + 1 end; print(string.format('brake lock: %-32s %s  GV8 %s', name, ok and 'PASS' or 'FAIL', tostring(gv[7])))
end
lock('on the wheels, 0.10 m', .10, 1); lock('0.30 m', .30, 1); lock('0.31 m', .31, 0); lock('0.5 m', .5, 0); lock('2 m', 2, 0); lock('6 m', 6, 0); lock('12 m (power of ten)', 12, 0); lock('no reading (0)', 0, 0)
lock('telemetry stops on the ground', .10, 0, 14); lock('single low reading in the air', function(i) return i == 30 and .1 or 1.5 end, 0)
print(fails == 0 and 'ALL PASS' or fails .. ' FAILED'); os.exit(fails == 0 and 0 or 1)
