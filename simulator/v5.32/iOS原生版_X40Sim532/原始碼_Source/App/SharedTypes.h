// Data layouts shared by Swift and Metal.
#pragma once
#include <simd/simd.h>
#ifndef __METAL_VERSION__
#include <stdint.h>
typedef uint16_t ushort_t;
#else
typedef ushort ushort_t;
#endif
typedef struct {
    simd_float4x4 vp, invVP;            // camera-relative world (x east, y north, z up) <-> clip, reversed infinite depth
    simd_float4x4 sh[4];                // camera-relative world -> shadow map (xyz 0..1); 0 aircraft, 1..3 cascades
    simd_float4 shPar[4];               // x metres covered, y texel size (uv), z depth range m, w normal offset m
    simd_float4 cam;                    // xyz position, w time s
    simd_float4 sun, sunCol;            // direction to the sun; illuminance (rgb), w = cloud shadow strength
    simd_float4 ambUp, ambHor, ambGnd;  // sky radiance averages
    simd_float4 fog;                    // x extinction 1/m at ground, y 1/scale height, z exposure, w visibility m
    simd_float4 view;                   // x width y height (pixels) z pixels per radian w 1 = FPV camera
    simd_float4 hgt;                    // near raster: x offset m, y range m;  far raster: z offset, w range
    simd_float4 rw, rw2;                // runway: e, n, sin, cos;  half length, half width, paved, -
    simd_float4 wind;                   // x east y north m/s, z gust, w cloud coverage
    simd_float4 ac;                     // aircraft position, w = 1 when visible
    simd_float4 sky;                    // x blend between the two cloud panoramas, y cloud base m, z cloud top m, w sun disc
    simd_float4 pilot;                  // xyz pilot position (grass is trodden here), w grass quality
    simd_float4 cloudOff;               // xy drift of the cloud field, z shadow scale
} FrameU;
typedef struct { simd_float4 posSize; simd_float4 lod; } TerrainInst;                // corner e,n, cell size, level;  morph start, end
typedef struct { simd_float4x4 m; simd_float4 tint, crush; } NodeU;                  // aircraft part -> camera-relative world; tint.x highlight, tint.w 2 = wreck; crush: plane (n, d) that flattens the part
typedef struct { simd_float4 p, c; } PuffU;                                          // dust and chips of a crash: xyz relative to the camera, size; rgb, alpha (negative size = hard chip)
typedef struct { simd_float4 orgScale; } ChunkU;                                     // chunk origin (camera relative), scale
typedef struct { simd_float4 rgbRough; simd_float4 par; } MatU;
typedef struct { simd_float4 col; simd_float4 par; } ZoneU;                           // rgb a; x kind, y limit alt, z flash, w x-ray pass
typedef struct { simd_float4 c; simd_float4 r; } TreeTypeU;                           // impostor centre xyz (trunk foot = 0), radius; height, crown
typedef struct { simd_float4 p; simd_float4 q; } PatchU;                              // grass patch: e, n, size, seed; blades, height scale, width scale
typedef struct { simd_float4 a, b, c, d, e; } PostU;
/* hangar: fixed set of light directions, each with its own shadow map (the aircraft and the parts on the bench), and the baked room */
#define HANG_LIGHTS 32
typedef struct { simd_float4x4 m, m2; simd_float4 dir; simd_float4 pow; } HLightU;    // world -> shadow map (uv, depth) of the whole bench and of the part in close-up; direction to the light, w spread (tan); rgb power, w 1 = casts on the bench
typedef struct {
    simd_float4x4 vp; simd_float4 cam;                                                // world (m, origin on the floor below the bench) -> clip;  xyz, w time
    simd_float4 box0, box1, envc;                                                     // room box and centre of the environment map (parallax correction), w levels - 1
    simd_float4 bench;                                                                // top z, half width, half length, thickness of the mat
    simd_float4 par;                                                                  // x-ray, dimming of everything but the inspected part, selected highlight strength, shadow texel
    simd_float4 irr, sky;                                                             // irradiance / pi on the empty bench; sky seen through the door
} HangU;
