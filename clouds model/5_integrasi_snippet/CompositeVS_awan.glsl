// ============================================================
// SUMBER : shaders/Lib/Programs/CompositeVS.glsl
// ISI    : cloudVisibility (awan nutup matahari -> lens flare/glare) + kamera khusus pencahayaan awan
// Potongan kode (bukan file utuh). Nomor baris = baris asli.
// ============================================================

// ---------- baris 86-94 ----------

	#if (defined VS_SUN_VISIBILITY && !defined CAVE_MODE && (defined LENS_GLARE || defined LENS_FLARE)) || defined VS_SHADOW_HIGHLIGHT
		float tileSize = min(SKY_IMAGE_RESOLUTION, floor(min(screenSize.x / 3.3, screenSize.y * 0.45)));
		vec2 skyImageCoord = ProjectSky(worldShadowVector, tileSize);

		float cloudVisibility = saturate(textureLod(colortex2, skyImageCoord, 0.0).a * 1.5 - 0.5);
		cloudVisibility = mix(cloudVisibility, 1.0, curve(saturate((1.0 - saturate(SdotU)) * 12.0 - 11.0)) * saturate(1.0 - wetness * 1.5));
		cloudVisibility = mix(1.0, cloudVisibility, RAIN_SHADOW);
	#endif

// ---------- baris 135-145 ----------
	#ifdef VS_CLOUD_LIGHTING
		vec3 camera = vec3(0.0, 500.0 * 0.001 + atmosphereModel_bottom_radius, 0.0);
	#else
		#ifdef ATMO_HORIZON
			vec3 camera = vec3(0.0, max(cameraPosition.y, ATMO_MIN_ALTITUDE) * 0.001 + atmosphereModel_bottom_radius, 0.0);
		#else
			vec3 camera = vec3(0.0, max(cameraPosition.y, 63.0) * 0.001 + atmosphereModel_bottom_radius, 0.0);
		#endif
	#endif

	colorSunlight = GetSunAndSkyIrradiance(camera, worldSunVector, -worldSunVector, colorMoonlight, colorSunSkylight, colorMoonSkylight);
