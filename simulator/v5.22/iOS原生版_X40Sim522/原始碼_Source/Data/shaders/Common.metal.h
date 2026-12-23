#pragma once
#include <metal_stdlib>
#include "SharedTypes.h"
using namespace metal;
constexpr sampler sLin(filter::linear, mip_filter::linear, address::clamp_to_edge, max_anisotropy(8));
constexpr sampler sRep(filter::linear, mip_filter::linear, address::repeat, max_anisotropy(8));
constexpr sampler sRep2(filter::linear, mip_filter::linear, address::repeat);
constexpr sampler sPan(filter::linear, mip_filter::linear, s_address::repeat, t_address::clamp_to_edge);
constexpr sampler sCmp(filter::linear, address::clamp_to_edge, compare_func::less_equal);
constant float PI = 3.14159265f;
inline float hash1(float2 p) { float3 q = fract(float3(p.xyx) * .1031f); q += dot(q, q.yzx + 33.33f); return fract((q.x + q.y) * q.z); }
inline float2 hash2(float2 p) { float3 q = fract(float3(p.xyx) * float3(.1031f, .1030f, .0973f)); q += dot(q, q.yzx + 33.33f); return fract((q.xx + q.yz) * q.zy); }
inline uint uhash(uint x) { x ^= x >> 16; x *= 0x7feb352du; x ^= x >> 15; x *= 0x846ca68bu; x ^= x >> 16; return x; }
inline float4 rnd4(uint a, uint b, uint c) { uint h = uhash(a * 73856093u ^ b * 19349663u ^ c * 83492791u); uint k = uhash(h + 0x9e3779b9u); return float4(h & 0xffffu, h >> 16, k & 0xffffu, k >> 16) / 65535.f; }
inline float3 octDec(float2 e) { float3 v = float3(e, 1 - abs(e.x) - abs(e.y)); if (v.z < 0) v.xy = (1 - abs(v.yx)) * select(float2(-1), float2(1), v.xy >= 0); return normalize(v); }
inline float2 panUV(float3 d) { float el = asin(clamp(d.z, -1.f, 1.f)); return float2(atan2(d.x, d.y) / (2 * PI), 1 - sqrt(saturate(el / (PI * .5f)))); }
inline float heightAt(float2 p, constant FrameU &f, texture2d<float> hn, texture2d<float> hf) {
    float2 a = abs(p); float m = max(a.x, a.y); float far = hf.sample(sLin, (p + 13010) / 26020, level(0)).r * f.hgt.w + f.hgt.z; if (m > 1535) return far;
    float n = hn.sample(sLin, (p + 1537) / 3074, level(0)).r * f.hgt.y + f.hgt.x; return mix(n, far, smoothstep(1440.f, 1534.f, m)); }
inline float3 skyCol(float3 d, constant FrameU &f, texture2d<float> s0, texture2d<float> s1, float lod) { float2 uv = panUV(float3(d.xy, max(d.z, .004f))); return mix(s0.sample(sPan, uv, level(lod)).rgb, s1.sample(sPan, uv, level(lod)).rgb, f.sky.x); }
/* aerial perspective: haze thins out with height; its colour is the clear-sky colour just above the horizon in the same direction */
inline float3 applyFog(float3 c, float3 rel, constant FrameU &f, texture2d<float> hz) {
    float d = length(rel); float3 v = rel / max(d, 1e-3f); float k = f.fog.y, z0 = max(f.cam.z, 0.f), dz = v.z * k; float od = f.fog.x * exp(-z0 * k) * (abs(dz * d) > 1e-3f ? (1 - exp(-dz * d)) / dz : d); float3 T = exp(-od * float3(.86f, 1.f, 1.22f));
    float3 h = hz.sample(sPan, float2(atan2(v.x, v.y) / (2 * PI), .5f), level(0)).rgb; return c * T + h * (1 - T); }
inline float cloudShadow(float3 wp, constant FrameU &f, texture3d<float> cn) { float t = max(0.f, f.sky.y + 250 - wp.z) / max(f.sun.z, .08f); float2 q = (wp.xy + f.sun.xy * t + f.cloudOff.xy) / 8200.f; float n = cn.sample(sRep2, float3(q, .32f), level(1)).r; float th = mix(.95f, .36f, f.wind.w); float d = smoothstep(th + .08f, th + .27f, n); return 1 - .78f * d * f.sunCol.w; }
inline float shTap(depth2d_array<float> sm, float3 p, uint l, float r) {
    float s = 0; const float2 o[5] = {{0, 0}, {.72f, .31f}, {-.31f, .72f}, {-.72f, -.31f}, {.31f, -.72f}}; for (int i = 0; i < 5; i++) s += sm.sample_compare(sCmp, p.xy + o[i] * r, l, p.z, level(0)); return s / 5; }
/* rel: camera-relative position; cascades 1..3, cascade 0 holds only the aircraft (sharp shadow wherever it falls) */
inline float shadow(float3 rel, float3 n, constant FrameU &f, depth2d_array<float> sm, depth2d<float> sa, bool self) {
    float s = 1; for (uint i = 1; i < 4; i++) { float4 q = f.shPar[i]; float3 p = (f.sh[i] * float4(rel + n * q.w, 1)).xyz; float2 e = abs(p.xy - .5f); if (max(e.x, e.y) < .485f) { if (p.z < 1) s = shTap(sm, p, i - 1, q.y * 1.4f); float w = smoothstep(.44f, .485f, max(e.x, e.y)); if (w > 0 && i < 3) { float4 q2 = f.shPar[i + 1]; float3 p2 = (f.sh[i + 1] * float4(rel + n * q2.w, 1)).xyz; s = mix(s, shTap(sm, p2, i, q2.y * 1.4f), w); } else if (w > 0) s = mix(s, 1.f, w); break; } }
    if (f.ac.w > 0) { float3 p = (f.sh[0] * float4(rel + n * f.shPar[0].w, 1)).xyz; float2 e = abs(p.xy - .5f); if (max(e.x, e.y) < .49f && p.z < 1) { float h = self ? 0 : max(0.f, dot(f.ac.xyz - (rel + f.cam.xyz), f.sun.xyz)); float r = max(f.shPar[0].y * 1.2f, h * .0042f / f.shPar[0].x); float a = 0; const float2 o[8] = {{.9f, 0}, {-.9f, 0}, {0, .9f}, {0, -.9f}, {.45f, .45f}, {-.45f, .45f}, {.45f, -.45f}, {-.45f, -.45f}}; for (int i = 0; i < 8; i++) a += sa.sample_compare(sCmp, p.xy + o[i] * r, p.z, level(0)); s = min(s, a / 8); } }
    return s; }
inline float3 ambient(float3 n, constant FrameU &f) { float u = n.z * .5f + .5f; return mix(f.ambGnd.rgb, mix(f.ambHor.rgb, f.ambUp.rgb, saturate(n.z * .75f + .25f)), smoothstep(0.f, .75f, u)); }
inline float ggx(float3 n, float3 v, float3 l, float rough, float f0, thread float &fr) { float3 h = normalize(v + l); float a = rough * rough, a2 = a * a, nh = saturate(dot(n, h)), nv = abs(dot(n, v)) + 1e-4f, nl = saturate(dot(n, l)), vh = saturate(dot(v, h)); float d = nh * nh * (a2 - 1) + 1, D = a2 / (PI * d * d), k = a * .5f, G = 1 / ((nv * (1 - k) + k) * (nl * (1 - k) + k) * 4 + 1e-4f); fr = f0 + (1 - f0) * pow(1 - vh, 5.f); return D * G * fr * nl; }
