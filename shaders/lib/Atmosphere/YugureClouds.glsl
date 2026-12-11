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
    for (int i = 0; i < 5; ++i) {
        v += YugureNoise(p) * a;
        p = rot * p;
        a *= 0.5;
    }
    return v;
}

vec4 RenderYugureHorizonClouds(vec3 worldDir) {
    float elevation = asin(clamp(normalize(worldDir).y, -1.0, 1.0));
    // Hanya pita langit dekat ufuk; tidak ada awan overhead.
    float horizonBand = smoothstep(-0.018, 0.025, elevation)
                      * (1.0 - smoothstep(0.245, 0.355, elevation));
    if (horizonBand < 0.001) return vec4(0.0);

    float azimuth = atan(worldDir.z, worldDir.x);
    vec2 p = vec2(azimuth * 4.8, elevation * 10.5);
    float wind = frameTimeCounter * mix(0.00035, 0.00075, wetness);
    p += vec2(wind, wind * 0.10);

    // Domain warp membentuk tepi cumulus yang tidak berulang dan bertumpuk.
    vec2 warp = vec2(YugureFbm(p * 0.72 + 8.1), YugureFbm(p * 0.72 + 31.7));
    vec2 q = p + (warp - 0.5) * vec2(2.8, 1.7);
    float broad = YugureFbm(q * vec2(1.0, 0.82));
    float detail = YugureFbm(q * vec2(2.7, 2.15) + 13.4);
    float wisps = YugureFbm(q * vec2(5.2, 3.6) - 7.2);

    // Menara cumulus lebih tinggi di beberapa area, dasar awan tetap menyatu di ufuk.
    float vertical = smoothstep(-0.035, 0.045, elevation)
                   * (1.0 - smoothstep(0.16, 0.315, elevation));
    float cloudShape = broad * 0.68 + detail * 0.24 + wisps * 0.08;
    float weatherCoverage = mix(0.67, 0.49, wetness);
    float density = smoothstep(weatherCoverage, weatherCoverage + 0.105, cloudShape);
    density *= vertical * horizonBand;
    density = clamp(density * mix(0.82, 1.12, wetness), 0.0, 0.96);
    if (density < 0.002) return vec4(0.0);

    // Bentuk volume visual: highlight puncak, bayangan biru di dasar awan.
    float underside = 1.0 - smoothstep(0.015, 0.19, elevation);
    float sunFacing = max(dot(normalize(worldDir), normalize(worldSunVector)), 0.0);
    float warmLight = pow(max(dot(normalize(worldSunVector), vec3(0.0, 0.35, 1.0)), 0.0), 1.5);
    vec3 cloudTop = mix(vec3(0.79, 0.87, 0.96), vec3(1.0, 0.91, 0.78), warmLight * 0.72);
    vec3 cloudShade = mix(vec3(0.35, 0.49, 0.66), vec3(0.57, 0.62, 0.69), wetness * 0.45);
    float rim = smoothstep(0.48, 0.78, detail) * (1.0 - underside) * sunFacing;
    vec3 cloudColor = mix(cloudTop, cloudShade, underside * 0.72);
    cloudColor += vec3(0.16, 0.19, 0.23) * rim;
    cloudColor *= mix(0.90, 1.04, clamp(skyIlluminance.r, 0.0, 1.0));

    float alpha = density * mix(0.90, 0.98, wetness);
    return vec4(cloudColor * alpha, alpha);
}
