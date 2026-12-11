// ============================================================
// SUMBER : shaders/composite.fsh
// ISI    : Skylight dipengaruhi coverage awan + bayangan awan ke terrain (CloudShadowFromTex)
// Potongan kode (bukan file utuh). Nomor baris = baris asli.
// ============================================================

// ---------- baris 105-135 ----------
#include "/Lib/IndividualFounctions/CloudShadow.glsl"

vec3 SkyLighting(vec3 worldNormal, float lightmap, float cloudShadow){
	float lightmapFalloff = saturate(lightmap * 2.5 - 0.2);
	lightmapFalloff = curve(lightmapFalloff) * 0.6 + 0.4;

	float SdotN = dot(worldNormal, normalize(worldSunVector + vec3(0.0, 1.0, 0.0))) * lightmapFalloff;
	float MdotN = dot(worldNormal, normalize(worldMoonVector + vec3(0.0, 1.0, 0.0))) * lightmapFalloff;


	vec3 skylight = colorSunSkylight * (SdotN * 0.35 + 0.65);
	skylight += colorMoonSkylight * (MdotN * 0.35 + 0.65);

	vec3 skySunLight = (worldNormal.y * 0.4 * lightmapFalloff + 0.6) * colorShadowlight * 0.025;

	#ifdef GI_RSM
		skylight += skySunLight;
	#else
		skylight += skySunLight * 1.5;
	#endif

	#ifdef VOLUMETRIC_CLOUDS
		float coverage = mix(CLOUD_CLEAR_COVERY, CLOUD_RAIN_COVERY, wetness);
		skylight += skySunLight * ((1.0 - wetness) * saturate(coverage * 4.0 - 0.6));
		#ifdef CLOUD_SHADOW
			float LdotN = dot(worldNormal, worldShadowVector) * lightmapFalloff * 0.4 + 0.6;
			skylight += colorShadowlight * (LdotN * (0.05 - 0.05 * cloudShadow) * (1.0 - wetness));
		#endif
	#endif

	skylight = mix(skylight, colorShadowlight * (SdotN * 0.012 + 0.015), wetness * 0.8);

// ---------- baris 182-192 ----------
		#ifdef VOLUMETRIC_CLOUDS
			#ifdef CLOUD_SHADOW
				float cloudShadow = CloudShadowFromTex(worldPos);
			#else
				float cloudShadow = 1.0 - wetness * RAIN_SHADOW;
			#endif
		#else
			float cloudShadow = 1.0;
		#endif

		vec3 sunlightMult = colorShadowlight * (SUNLIGHT_INTENSITY * mix(cloudShadow, 1.0, 0.03 - wetness * 0.015));
