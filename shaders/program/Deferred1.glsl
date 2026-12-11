
#define PRECOMPUTED_ATMOSPHERIC_SCATTERING

out vec4 overlayData; // RGB = cahaya tambahan, A = transmitansi.

/* DRAWBUFFERS:2 */

//in vec2 screenCoord;

flat in vec3 sunIlluminance;
flat in vec3 moonIlluminance;
flat in vec3 skyIlluminance;

#include "/lib/Head/Common.inc"

//----------------------------------------------------------------------------//

uniform sampler2D noisetex;

#ifdef IS_IRIS
	uniform sampler3D cloudBaseNoise;
	uniform sampler3D cloudDetailNoise;
#endif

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
#ifdef IS_IRIS
	#include "/lib/Atmosphere/NubisClouds.glsl"

#ifdef PLANAR_CLOUDS
// Density field adapted from the supplied PlanarClouds model.
// Bicubic sampling keeps the large cloud masses soft while preserving broken edges.
float PlanarBicubicNoise(vec2 coord) {
	coord = coord * (1.2e-4 * 64.0) - 0.5;
	vec2 p = floor(coord);
	vec2 f = coord - p;
	vec2 ff = f * f;
	vec4 w0;
	vec4 w1;
	w0.xz = 1.0 - f; w0.xz *= w0.xz * w0.xz;
	w1.yw = ff * f;
	w1.xz = 3.0 * w1.yw + 4.0 - 6.0 * ff;
	w0.yw = 6.0 - w1.xz - w1.yw - w0.xz;
	vec4 sumW = w0 + w1;
	vec4 c = p.xxyy + vec2(-0.5, 1.5).xyxy + w1 / sumW;
	c *= 1.0 / 64.0;
	vec2 m = sumW.xz / (sumW.xz + sumW.yw);
	return mix(
		mix(mix(textureLod(noisetex, c.yw, 0.0).w, textureLod(noisetex, c.xw, 0.0).w, m.x),
		     mix(textureLod(noisetex, c.yz, 0.0).w, textureLod(noisetex, c.xz, 0.0).w, m.x), m.y),
		0.0, 0.0);
}

float PlanarBilinearNoise(vec2 p) {
	return textureLod(noisetex, fract(p * 1.2e-4), 0.0).w;
}

float PlanarDistortion(vec2 p, vec2 wind) {
	float density = PlanarBilinearNoise(p - wind);
	float scale = 4.0;
	for (int i = 0; i < 3; ++i, scale *= 3.0) {
		density += PlanarBilinearNoise(scale * (p - wind * sqrt(scale))) * pow(scale, -1.3);
	}
	return density;
}

float PlanarDensity(vec2 p, vec2 wind) {
	p *= PC_NOISE_SCALE;
	float distortion = PlanarDistortion(p, wind);
	p += distortion * 50.0;
	const float octaveScale = 2.8;
	const mat2 rotateOctave = mat2(-2.064633, 1.891373, -1.891373, -2.064633);
	float density = PlanarBicubicNoise(p - wind);
	mat2 rotation = rotateOctave;
	float weights = 1.0;
	for (int i = 1; i <= 6; ++i) {
		float scale = sqrt(float(i));
		vec2 samplePos = rotation * (p - wind * scale);
		samplePos *= vec2(1.0 - 0.35 * scale, 1.0 + 0.05 * scale);
		float weight = pow(octaveScale, -0.85 * float(i));
		density += PlanarBicubicNoise(samplePos) * weight;
		weights += weight;
		rotation *= rotateOctave;
	}
	density /= weights;
	density = clamp(density + PC_COVERAGE - 1.0, 0.0, 1.0);
	density *= exp(-distortion);
	return density * density;
}

// Secondary high-altitude cloud sheet. NUBIS remains the main towering cumulus.
void PlanarCloudLayer(inout vec4 overlay, vec3 worldDir) {
	if (worldDir.y <= 0.015) return;
	float altitude = mix(PLANAR_CLOUD_ALTITUDE, PLANAR_CLOUD_RAIN_ALTITUDE, wetness);
	float rayDistance = (altitude - cameraPosition.y) / worldDir.y;
	if (rayDistance <= 0.0 || rayDistance > 180000.0) return;

	vec3 cloudWorldPos = cameraPosition + worldDir * rayDistance;
	float windAmount = 2.5 * frameTimeCounter * CLOUD_SPEED * 0.0001;
	vec2 windDirection = vec2(-windAmount, windAmount * 0.2);
	float density = PlanarDensity(cloudWorldPos.xz, windDirection);
	float cloudAlpha = clamp(density * PLANAR_CLOUD_OPACITY * 2.5, 0.0, 0.72);
	cloudAlpha *= smoothstep(0.015, 0.12, worldDir.y);
	if (cloudAlpha <= 1e-4) return;

	vec3 illumination = sunIlluminance * 0.72 + moonIlluminance * 0.48 + skyIlluminance * 0.18;
	vec3 cloudColor = mix(vec3(0.34, 0.37, 0.48), vec3(0.88, 0.84, 0.96),
		clamp(max(max(illumination.r, illumination.g), illumination.b), 0.0, 1.0));
	// Composite as cloud radiance + transmittance, matching the overlay buffer contract.
	overlay.rgb = overlay.rgb * (1.0 - cloudAlpha) + cloudColor * max(illumination, vec3(0.12)) * cloudAlpha;
	overlay.a *= 1.0 - cloudAlpha;
}
#endif


#endif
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


vec2 overlayDither = vec2(0.5);

vec4 RenderOverlay(in vec3 worldDir) {
	vec4 outData = vec4(0.0, 0.0, 0.0, 1.0);

	#ifdef IS_IRIS
		// NUBIS is rendered in the existing temporal sky-overlay pass. Keep its
		// noise samplers isolated from Yugure's atmosphere LUT (colortex4) and
		// material/albedo buffers. A zero background lets this pass output only
		// cloud radiance; alpha carries cloud transmittance to Deferred5.
		vec2 cloudAltitude = mix(
			vec2(CLOUD_CLEAR_ALTITUDE, CLOUD_CLEAR_ALTITUDE + CLOUD_CLEAR_THICKNESS),
			vec2(CLOUD_RAIN_ALTITUDE, CLOUD_RAIN_ALTITUDE + CLOUD_RAIN_THICKNESS),
			wetness
		);
		float cloudTransmittance = 1.0;
		float cloudWind = frameTimeCounter * 0.0005;
		vec3 cloudWindDirection = vec3(-cloudWind, 0.0, cloudWind * 0.2);
		vec3 cloudRadiance = vec3(0.0);
		NubisCumulus(cloudRadiance, worldDir, cloudAltitude, cloudWindDirection,
			vec3(0.0), overlayDither, cloudTransmittance);
		outData.rgb += cloudRadiance;
		outData.a *= cloudTransmittance;
	#endif

	#ifdef PLANAR_CLOUDS
		PlanarCloudLayer(outData, worldDir);
	#endif

	#ifdef AURORA
		if (auroraAmount > 1e-2) outData.rgb += NightAurora(worldDir);
	#endif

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
