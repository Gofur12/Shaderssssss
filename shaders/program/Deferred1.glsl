
#define PRECOMPUTED_ATMOSPHERIC_SCATTERING

out vec4 overlayData; // RGB = cahaya tambahan, A = transmitansi. Awan horizon prosedural Yugure.

/* DRAWBUFFERS:2 */

//in vec2 screenCoord;

flat in vec3 sunIlluminance;
flat in vec3 moonIlluminance;
flat in vec3 skyIlluminance;

#include "/lib/Head/Common.inc"

//----------------------------------------------------------------------------//

uniform sampler2D noisetex;

uniform sampler3D colortex4;
uniform sampler2D colortex5;

uniform sampler2D depthtex0;

#if defined DISTANT_HORIZONS
	uniform sampler2D dhDepthTex0;
#endif

uniform float nightVision;
uniform float viewWidth;
uniform float viewHeight;
uniform float wetness;
uniform float eyeAltitude;
uniform float isLightningFlashing;
uniform float worldTimeCounter;
uniform float frameTimeCounter;

uniform vec3 cameraPosition;
uniform vec3 worldSunVector;
uniform vec3 worldLightVector;

uniform int frameCounter;
uniform int moonPhase;

uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelViewInverse;

uniform vec2 screenSize;
uniform vec2 screenPixelSize;

//----// FUNCTIONS //-----------------------------------------------------------------------------//

#define GetDepth(texel) texelFetch(depthtex0, texel, 0).x

vec3 ScreenToViewSpaceRaw(in vec3 screenPos) {	
	vec3 NDCPos = screenPos * 2.0 - 1.0;
	vec3 viewPos = projMAD(gbufferProjectionInverse, NDCPos);
	viewPos /= gbufferProjectionInverse[2].w * NDCPos.z + gbufferProjectionInverse[3].w;

	return viewPos;
}

#include "/lib/Head/Noise.inc"

#include "/lib/Atmosphere/Atmosphere.glsl"
#ifdef TWILIGHT_SKY
	#include "/lib/Atmosphere/TwilightSky.glsl"
#endif
#ifdef SUNRISE_LOOK
	#include "/lib/Atmosphere/SunriseLook.glsl"
#endif
#ifdef DAY_LOOK
	#include "/lib/Atmosphere/DayLook.glsl"
#endif
#ifdef AURORA
	#include "/lib/Atmosphere/Aurora.glsl"
#endif
#if defined DISTANT_HORIZONS
	float depthMax4x4DH(in vec2 coord) {
		vec4 depthSamples0 = textureGather(dhDepthTex0, coord + vec2( 2.0,  2.0) * screenPixelSize);
		vec4 depthSamples1 = textureGather(dhDepthTex0, coord + vec2(-2.0,  2.0) * screenPixelSize);
		vec4 depthSamples2 = textureGather(dhDepthTex0, coord + vec2( 2.0, -2.0) * screenPixelSize);
		vec4 depthSamples3 = textureGather(dhDepthTex0, coord + vec2(-2.0, -2.0) * screenPixelSize);

		return max(
			max(maxOf(depthSamples0), maxOf(depthSamples1)),
			max(maxOf(depthSamples2), maxOf(depthSamples3))
		);
	}
#else
	float depthMax4x4(in vec2 coord) {
		vec4 depthSamples0 = textureGather(depthtex0, coord + vec2( 2.0,  2.0) * screenPixelSize);
		vec4 depthSamples1 = textureGather(depthtex0, coord + vec2(-2.0,  2.0) * screenPixelSize);
		vec4 depthSamples2 = textureGather(depthtex0, coord + vec2( 2.0, -2.0) * screenPixelSize);
		vec4 depthSamples3 = textureGather(depthtex0, coord + vec2(-2.0, -2.0) * screenPixelSize);

		return max(
			max(maxOf(depthSamples0), maxOf(depthSamples1)),
			max(maxOf(depthSamples2), maxOf(depthSamples3))
		);
	}
#endif

#if TEMPORAL_UPSCALING == 2
	const ivec2[4] checkerboardOffset = ivec2[4](
		ivec2(0, 0), ivec2(1, 1),
		ivec2(1, 0), ivec2(0, 1)
	);
#elif TEMPORAL_UPSCALING == 3
	const ivec2[9] checkerboardOffset = ivec2[9](
		ivec2(0, 0), ivec2(2, 0), ivec2(0, 2),
		ivec2(2, 2), ivec2(1, 1), ivec2(1, 0),
		ivec2(1, 2), ivec2(0, 1), ivec2(2, 1)
	);
#elif TEMPORAL_UPSCALING == 4
	const ivec2[16] checkerboardOffset = ivec2[16](
		ivec2(0, 0), ivec2(2, 0), ivec2(0, 2), ivec2(2, 2),
		ivec2(1, 1), ivec2(3, 1), ivec2(1, 3), ivec2(3, 3),
		ivec2(1, 0), ivec2(3, 0), ivec2(1, 2), ivec2(3, 2),
		ivec2(0, 1), ivec2(2, 1), ivec2(0, 3), ivec2(2, 3)
	);
#endif

const int overlayRenderFactor = TEMPORAL_UPSCALING * TEMPORAL_UPSCALING;


// float InterleavedGradientNoiseCheckerboard(in vec2 coord) {
// 	return fract(52.9829189 * fract(0.06711056 * coord.x + 0.00583715 * coord.y + 0.00623715 * ((frameCounter / overlayRenderFactor) & 63)));
// }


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

vec2 overlayDither = vec2(0.5);

vec4 RenderOverlay(in vec3 worldDir) {
    vec4 outData = vec4(0.0, 0.0, 0.0, 1.0);

    #ifdef AURORA
        if (auroraAmount > 1e-2) outData.rgb += NightAurora(worldDir);
    #endif

    // Awan horizon saja. Tidak ada jalur cloud reflection terpisah.
    vec4 clouds = RenderYugureHorizonClouds(worldDir);
    outData.rgb = outData.rgb * (1.0 - clouds.a) + clouds.rgb;
    outData.a = 1.0 - clouds.a;

    return clamp16F(outData);
}

//----// MAIN //----------------------------------------------------------------------------------//
void main() {
	ivec2 texel = ivec2(gl_FragCoord.xy);

	ivec2 overlayTexel = texel * TEMPORAL_UPSCALING + checkerboardOffset[frameCounter % overlayRenderFactor];
	vec2 coord = overlayTexel * screenPixelSize;

	// blue noise + golden-ratio per frame, supaya sisa noise mudah dihaluskan akumulasi temporal
	vec4 overlayNoise = texelFetch(noisetex, overlayTexel & 255, 0);
	overlayDither = fract(vec2(overlayNoise.a, overlayNoise.g) + float(frameCounter) * vec2(0.61803398875, 0.7548776662));

	// Current overlay
	#if defined DISTANT_HORIZONS
		if (min(GetDepth(RawCoord(coord)), depthMax4x4DH(coord)) >= 1.0) {
	#else
		if (depthMax4x4(coord) >= 1.0) {
	#endif
		vec3 viewPos  = ScreenToViewSpaceRaw(vec3(coord, 1.0));
		vec3 worldDir = mat3(gbufferModelViewInverse) * normalize(viewPos);

		overlayData = RenderOverlay(worldDir);
	}
}
