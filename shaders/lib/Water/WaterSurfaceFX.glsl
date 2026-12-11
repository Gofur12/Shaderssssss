// Efek permukaan air di composite: busa (whitecap + ombak pecah di pantai) dan subsurface scattering di ujung gelombang tipis.
#include "/lib/Water/WaterWave.glsl"

#if defined WATER_WHITECAPS || defined WATER_SHORELINE || defined WATER_SSS

// surfacePos = posisi world absolut titik permukaan air, verticalDepth = kedalaman sampai dasar (blok), skyLight = lightmap langit 0..1
void WaterSurfaceFX(inout vec3 sceneData, in vec3 surfacePos, in vec3 worldDir, in float verticalDepth, in float skyLight) {
	vec2 p = surfacePos.xz - surfacePos.y;

	// konteks sama dengan yang dipakai pass gbuffers_water supaya pola gelombang sinkron dengan normalnya
	waterSwell = WaterSwellFromDepth(verticalDepth);
	waterWindBoost = 1.0 + 0.6 * wetnessCustom;
	waterPixelSize = max(length(dFdx(p)), length(dFdy(p)));

	vec4 waves = WaterWaves(p);

	float lightUp = saturate(worldLightVector.y);
	float skyMask = cube(saturate(skyLight));

	// cahaya yang jatuh ke busa putih (langit + matahari/bulan)
	vec3 foamLight = skyIlluminance * (5.0 * rPI * SKYLIGHT_INTENSITY) * skyMask
	               + directIlluminance * (64.0 * SUNLIGHT_INTENSITY * 0.32) * lightUp * oneMinus(wetnessCustom * 0.7) * skyMask;

	float foam = 0.0;
	#if defined WATER_WHITECAPS || defined WATER_SHORELINE
		foam = WaterFoam(p, waves.w, verticalDepth);
		sceneData = mix(sceneData, vec3(0.9, 0.95, 1.0) * foamLight, foam * 0.9);
	#endif

	#ifdef WATER_SSS
		// cahaya menembus ujung gelombang yang tipis saat kita memandang ke arah matahari/bulan
		float toward = saturate(dot(worldDir, worldLightVector));
		float thin = smoothstep(0.25, 1.0, waves.w);
		float sss = pow4(toward) * thin * lightUp * skyMask * oneMinus(foam);
		sceneData += vec3(0.08, 0.75, 0.62) * directIlluminance * (64.0 * SUNLIGHT_INTENSITY * 0.05 * WATER_SSS_STRENGTH) * sss;
	#endif
}

#endif
