// Yugure Horizon Cumulus — cloud field prosedural mandiri.
// Tidak memakai NUBIS, volumetric raymarch, atau vanilla cloud layer.
// Awan ditempatkan sebagai bank cumulus jauh di ufuk; langit atas tetap lapang.
float YugureHash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float YugureNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = YugureHash(i);
    float b = YugureHash(i + vec2(1.0, 0.0));
    float c = YugureHash(i + vec2(0.0, 1.0));
    float d = YugureHash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float YugureFbm(vec2 p) {
    float v = 0.0;
    float a = 0.5;
    mat2 rot = mat2(1.62, 1.18, -1.18, 1.62);
    for (int i = 0; i < 4; ++i) {
        v += YugureNoise(p) * a;
        p = rot * p;
        a *= 0.5;
    }
    return v;
}

 // Lower-frequency domain warp does not need the finest octave.
float YugureFbmWarp(vec2 p) {
    float v = 0.0;
    float a = 0.5;
    mat2 rot = mat2(1.62, 1.18, -1.18, 1.62);
    for (int i = 0; i < 3; ++i) {
        v += YugureNoise(p) * a;
        p = rot * p;
        a *= 0.5;
    }
    return v;
}

vec4 RenderYugureHorizonClouds(vec3 worldDir) {
    vec3 dir = normalize(worldDir);
    float elevation = asin(clamp(dir.y, -1.0, 1.0));

    // Cloud bank: dasar dekat garis horizon, menara membulat naik ke langit.
    float horizonBand = smoothstep(-0.020, 0.018, elevation)
                      * (1.0 - smoothstep(0.255, 0.365, elevation));
    if (horizonBand < 0.001) return vec4(0.0);

    float azimuth = atan(dir.z, dir.x);
    vec2 p = vec2(azimuth * 5.4, elevation * 12.0);
    float wind = frameTimeCounter * mix(0.00030, 0.00068, wetness);
    p += vec2(wind, wind * 0.08);

    // Domain warp memecah tepian menjadi gumpalan besar, bukan noise datar.
    vec2 warp = vec2(YugureFbmWarp(p * 0.66 + 8.1),
                     YugureFbmWarp(p * 0.66 + 31.7));
    vec2 q = p + (warp - 0.5) * vec2(3.1, 1.9);

    float body = YugureFbm(q * vec2(0.92, 0.78));
    float billows = YugureFbm(q * vec2(2.15, 1.75) + 13.4);
    float fine = YugureFbm(q * vec2(4.6, 3.2) - 7.2);

    // Puncak-puncak bulat pada badan awan memberi siluet cumulus bertingkat.
    float roundedTops = 1.0 - abs(billows * 2.0 - 1.0);
    float cloudShape = body * 0.58 + roundedTops * 0.29 + fine * 0.13;
    float coverage = mix(0.535, 0.485, wetness);
    float density = smoothstep(coverage, coverage + 0.135, cloudShape);

    // Dasar relatif rata, sedangkan menara awan pecah naik secara organik.
    float baseMask = smoothstep(-0.028, 0.038, elevation);
    float towerMask = 1.0 - smoothstep(0.155, 0.325, elevation);
    float vertical = baseMask * towerMask;
    density *= vertical * horizonBand;
    density = clamp(density * mix(0.88, 1.12, wetness), 0.0, 0.97);
    if (density < 0.002) return vec4(0.0);

    // Pewarnaan volume palsu: dasar biru-abu, puncak terang, rim kena matahari.
    float underside = 1.0 - smoothstep(0.025, 0.205, elevation);
    float sunFacing = max(dot(dir, normalize(worldSunVector)), 0.0);
    float warmLight = pow(max(normalize(worldSunVector).y, 0.0), 1.35);
    vec3 cloudTop = mix(vec3(0.78, 0.87, 0.97),
                        vec3(1.0, 0.89, 0.75), warmLight * 0.78);
    vec3 cloudShade = mix(vec3(0.30, 0.43, 0.61),
                          vec3(0.53, 0.59, 0.68), wetness * 0.42);
    float rim = smoothstep(0.56, 0.82, billows)
              * (1.0 - underside) * sunFacing;
    float lobeShade = smoothstep(0.28, 0.78, roundedTops);
    vec3 cloudColor = mix(cloudShade, cloudTop,
                          clamp((1.0 - underside) * 0.72 + lobeShade * 0.22, 0.0, 1.0));
    cloudColor += vec3(0.15, 0.18, 0.22) * rim;
    cloudColor *= mix(0.88, 1.05, clamp(skyIlluminance.r, 0.0, 1.0));

    float alpha = density * mix(0.91, 0.98, wetness);
    // Premultiplied alpha: cocok untuk overlay dan sky-capture/reflection.
    return vec4(cloudColor * alpha, alpha);
}
