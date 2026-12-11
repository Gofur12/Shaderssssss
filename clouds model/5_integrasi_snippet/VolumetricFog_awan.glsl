// ============================================================
// SUMBER : shaders/Lib/IndividualFounctions/VolumetricFog.glsl
// ISI    : Angin fog ikut CLOUD_SPEED + bayangan awan di dalam fog
// Potongan kode (bukan file utuh). Nomor baris = baris asli.
// ============================================================

// ---------- baris 69-69 ----------
void VolumetricFog(inout vec3 color, vec3 startPos, vec3 endPos, vec3 worldDir, float globalCloudShadow, float fogTimeFactor, out float transmittance){

// ---------- baris 118-121 ----------
	#if VFOG_NOISE_TYPE > 0
		float windTimer = (frameTimeCounter * CLOUD_SPEED + 10.0 * FTC_OFFSET) * 0.0025;
		vec3 wind = vec3(-1.0, -0.05, 0.6) * windTimer;
	#endif

// ---------- baris 203-221 ----------
		#ifdef VOLUMETRIC_CLOUDS
			#ifdef CLOUD_SHADOW
				#ifdef VFOG_CLOUD_SHADOW
					float cloudShadow = CloudShadowFromTex(fogPos - cameraPosition);
				#endif
			#endif
		#endif

		
		float integral = transmittance - absorption * transmittance;
		#ifdef VFOG_VOLUMETRIC_LIGHTING
			stepRayDensity *= integral;
		#else
			float stepRayDensity = integral * phases;
		#endif

		#if defined VOLUMETRIC_CLOUDS && defined CLOUD_SHADOW && defined VFOG_CLOUD_SHADOW
			stepRayDensity *= mix(cloudShadow, 1.0, wetness * 0.1 + 0.03);
			fogDensity += integral * mix(cloudShadow, 1.0, wetness * 0.3 + 0.7);

// ---------- baris 239-258 ----------
	vec3 skylight = colorSkylight;
	vec3 skySunLight = colorShadowlight * 0.03;
	skylight += skySunLight * (1.0 + (1.0 - globalCloudShadow) * (1.0 - wetness));

	skylight = mix(skylight, skySunLight, wetness * 0.7);

	vec3 fogColor = skylight         * fogDensity;
	vec3 rayColor = colorShadowlight * rayDensity;

	#ifdef MC_GL_VENDOR_NVIDIA
		#ifdef VFOG_STAINED
			rayColor += colorShadowlight * translucentColor;
		#endif
	#endif

	fogColor *= 0.32 * VFOG_FOG_DENSITY      * SKYLIGHT_INTENSITY;
	rayColor *= 0.7  * VFOG_SUNLIGHT_DENSITY * SUNLIGHT_INTENSITY;
	#if !defined VOLUMETRIC_CLOUDS || !defined CLOUD_SHADOW || !defined VFOG_CLOUD_SHADOW
		rayColor *= mix(globalCloudShadow, 1.0, wetness * 0.1);
	#endif
