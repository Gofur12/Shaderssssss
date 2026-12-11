
#define DEFERRED0
#define PRECOMPUTED_ATMOSPHERIC_SCATTERING

layout(location = 0) out vec3 transmittanceOut;
layout(location = 1) out vec3 colortex5Out;

/* DRAWBUFFERS:45 */

//in vec2 screenCoord;

flat in vec3 directIlluminance;
flat in vec3 skyIlluminance;

flat in vec3 sunIlluminance;
flat in vec3 moonIlluminance;

#include "/lib/Head/Common.inc"

//----------------------------------------------------------------------------//

uniform sampler2D noisetex;
uniform sampler3D colortex4;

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

uniform vec2 screenPixelSize;
uniform vec2 screenSize;

//----// FUNCTIONS //-----------------------------------------------------------------------------//

#include "/lib/Head/Noise.inc"

#include "/lib/Atmosphere/Atmosphere.glsl"
#include "/lib/Atmosphere/YugureClouds.glsl"
#ifdef TWILIGHT_SKY
	#include "/lib/Atmosphere/TwilightSky.glsl"
#endif
#ifdef SUNRISE_LOOK
	#include "/lib/Atmosphere/SunriseLook.glsl"
#endif
#ifdef DAY_LOOK
	#include "/lib/Atmosphere/DayLook.glsl"
#endif

vec3 RenderSkybox(in vec3 worldDir) {
	vec3 transmittance;
	vec3 skyRadiance = GetSkyRadiance(atmosphereModel, worldDir, worldSunVector, transmittance) * 20.0;

	vec3 skyShown = skyRadiance;
	#ifdef DAY_LOOK
		skyShown = DaySky(skyShown, worldDir);
	#endif
	#ifdef TWILIGHT_SKY
		skyShown = TwilightSky(skyShown, worldDir);
	#endif
	#ifdef SUNRISE_LOOK
		skyShown = SunriseSky(skyShown, worldDir);
	#endif
	// Keep the graded sky capture identical to the visible horizon-cloud field.
	vec4 clouds = RenderYugureHorizonClouds(worldDir);
	skyShown = skyShown * (1.0 - clouds.a) + clouds.rgb;

	vec3 skyboxData = skyShown;

	vec3 sunmoon = RenderSun(worldDir, worldSunVector);
	sunmoon += RenderMoonReflection(worldDir, worldSunVector);

	skyboxData += sunmoon * transmittance;

	return clamp16F(skyboxData);
}

//----// MAIN //----------------------------------------------------------------------------------//
void main() {
	if (int(gl_FragCoord.x) == skyCaptureRes.x) {
		switch (int(gl_FragCoord.y)) {
		case 0:
			colortex5Out = directIlluminance;
			break;

		case 1:
			colortex5Out = skyIlluminance;
			break;

		case 2:
			colortex5Out = sunIlluminance;
			break;

		case 3:
			colortex5Out = moonIlluminance;
			break;

		}
	} else if (gl_FragCoord.y < skyCaptureRes.y + 2.0) {
		// Raw sky map

		vec3 worldDir = UnprojectSky(gl_FragCoord.xy * rcp(skyCaptureRes));
		colortex5Out = GetSkyRadiance(atmosphereModel, worldDir, worldSunVector, transmittanceOut) * 20.0;
	} else {
		// Sky map (graded)

		vec3 worldDir = UnprojectSky(gl_FragCoord.xy * rcp(skyCaptureRes) - vec2(0.0, 1.0));
		colortex5Out = RenderSkybox(worldDir);
	}
}
