#version 450 compatibility

//out vec2 screenCoord;

flat out vec3 directIlluminance;
flat out vec3 skyIlluminance;

flat out vec3 sunIlluminance;
flat out vec3 moonIlluminance;

#include "/lib/Head/Common.inc"

uniform float eyeAltitude;
uniform float nightVision;
uniform float wetness;
uniform float isLightningFlashing;
uniform float BiomeGreenShift;

uniform vec3 worldSunVector;
uniform vec3 worldLightVector;

uniform int moonPhase;

uniform vec2 screenPixelSize;

uniform sampler3D colortex4;

#define PRECOMPUTED_ATMOSPHERIC_SCATTERING
#include "/lib/Atmosphere/Atmosphere.glsl"
#if defined METEOR_LIGHT && defined METEOR
	uniform float worldTimeCounter;
	#include "/lib/Atmosphere/Meteor.glsl"
#endif

uniform int worldDay;
uniform int worldTime;

float hash1(float p) {
    p = fract(p * 0.1031);
    p *= p + 33.33;
    p *= p + p;
    return fract(p);
}

uint triple32(uint x) {
    // https://nullprogram.com/blog/2018/07/31/
    x ^= x >> 17;
    x *= 0xed5ad4bbu;
    x ^= x >> 11;
    x *= 0xac4c1b51u;
    x ^= x >> 15;
    x *= 0x31848babu;
    x ^= x >> 14;
    return x;
}

void main() {
	gl_Position.xy = gl_Vertex.xy * vec2(skyCaptureRes + ivec2(1, skyCaptureRes.y)) * screenPixelSize;
	gl_Position = vec4(gl_Position.xy * 2.0 - 1.0, 0.0, 1.0);
	//screenCoord = gl_Vertex.xy;

	vec3 camera = vec3(0.0, planetRadius + eyeAltitude, 0.0);
	// vec3 camera = vec3(0.0, planetRadius + 800.0, 0.0);
	sunIlluminance = GetSunAndSkyIrradiance(atmosphereModel, camera, worldSunVector, skyIlluminance, moonIlluminance);

	#ifdef DAY_LOOK
	{
		// skrip warna cahaya ala anime (mengacu referensi pagi -> siang -> senja -> malam):
		//  siang bolong : sinar putih-hangat, bayangan biru tua jernih
		//  golden hour  : sinar oranye-emas, bayangan keunguan
		//  senja        : bayangan ungu-biru
		//  malam        : cahaya bulan & ambient biru dingin
		float sunY = worldSunVector.y;
		float dayK = smoothstep(0.08, 0.40, sunY) * DAY_LOOK_STRENGTH;
		float noonK = smoothstep(0.35, 0.75, sunY) * DAY_LOOK_STRENGTH;
		float goldK = (1.0 - smoothstep(0.20, 0.55, sunY)) * smoothstep(-0.05, 0.10, sunY) * DAY_LOOK_STRENGTH;
		float twK = exp(-sqr((sunY - 0.02) / 0.16)) * DAY_LOOK_STRENGTH;
		float nightK = (1.0 - smoothstep(-0.30, -0.06, sunY)) * DAY_LOOK_STRENGTH;

		sunIlluminance *= mix(vec3(1.0), vec3(1.06, 1.00, 0.90), dayK);
		sunIlluminance *= mix(vec3(1.0), vec3(1.16, 0.88, 0.62), goldK * 0.8);
		skyIlluminance *= mix(vec3(1.0), vec3(0.88, 0.94, 1.16) * 0.94, dayK);
		skyIlluminance *= mix(vec3(1.0), vec3(0.80, 0.92, 1.26), noonK);
		skyIlluminance *= mix(vec3(1.0), vec3(0.98, 0.84, 1.20), goldK);
		skyIlluminance *= mix(vec3(1.0), vec3(1.04, 0.88, 1.18), twK * 0.7);
		moonIlluminance *= mix(vec3(1.0), vec3(0.92, 1.00, 1.12), nightK * 0.7);
		skyIlluminance *= mix(vec3(1.0), vec3(0.86, 1.00, 1.24), nightK * 0.7);
	}
	#endif
	directIlluminance = sunIlluminance + moonIlluminance;
	skyIlluminance = skyIlluminance * oneMinus(BiomeGreenShift * 0.5) + maxOf(skyIlluminance) * vec3(0.3, 1.0, 0.24) * BiomeGreenShift;

	#if defined METEOR_LIGHT && defined METEOR
		// komet yang terang ikut menerangi dunia: cahaya langit sedikit lebih terang & kebiruan
		skyIlluminance += vec3(0.30, 0.55, 1.00) * maxOf(skyIlluminance) * 0.6 * MeteorEventAmount() * METEOR_LIGHT_STRENGTH;
	#endif
}
