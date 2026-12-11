// Tint air: turquoise di perairan dangkal -> biru laut dalam (kecerahan dipertahankan)
const vec3 WATER_SHALLOW_TINT = vec3(0.30, 1.00, 0.92);
const vec3 WATER_DEEP_TINT    = vec3(0.10, 0.42, 1.00);

vec3 WaterDepthTint(in float depthFactor) {
	vec3 tint = mix(WATER_SHALLOW_TINT, WATER_DEEP_TINT, depthFactor);
	return tint * (1.0 / GetLuminance(tint));
}

// Dilihat dari atas permukaan air.
//   waterDepth    : panjang lintasan pandang di dalam air (kamera -> dasar), menentukan ekstingsi
//   verticalDepth : kedalaman vertikal dasar di bawah permukaan, menentukan cahaya yang tiba & warna
void WaterFog(inout vec3 color, in TranslucentMask mask, in float waterSkylight, in float LdotV, in float waterDepth, in float verticalDepth) {
	float fogDensity = mix(WATER_FOG_DENSITY * fma(0.1, wetnessCustom * eyeSkylightFix, 0.16), 0.5, mask.ice) * waterDepth / WATER_TRANSPARENCY;

	vec3 sigma = waterAbsorption * (8.0 * WATER_ABSORPTION) + 0.03;

	#if defined IS_OVERWORLD
		vec3 waterFogColor = mix(skyIlluminance * 0.4, vec3(GetLuminance(skyIlluminance) * 0.1), 0.8 * wetnessCustom * eyeSkylightFix) * rPI;
		float scatter = HenyeyGreensteinPhase(LdotV, 0.65) + 0.1 * rPI;
		waterFogColor *= 1.0 + 28.0 * oneMinus(wetnessCustom * 0.8) * directIlluminance * scatter;
	#else
		vec3 waterFogColor = vec3(0.035, 0.5, 0.7) * rPI;
	#endif

	// Beer-Lambert pada kedalaman vertikal: cahaya yang sampai ke kedalaman D (merah hilang lebih dulu),
	// dan warna hamburan bergeser mulus dari turquoise ke biru dalam. Tanpa batas lapisan.
	float depthFactor = 1.0 - exp(-verticalDepth * 0.1);
	vec3 depthLight = max(expf(-sigma * (0.06 * verticalDepth)), vec3(0.035));
	vec3 depthTint = max(mix(vec3(1.0), WaterDepthTint(depthFactor), WATER_COLOR_STRENGTH), vec3(0.0));
	waterFogColor *= depthLight * depthTint;

	// Ekstingsi pada panjang lintasan pandang
	vec3 transmittance = expf(-sigma * fogDensity);

	color *= transmittance;
	color += waterFogColor * waterSkylight * oneMinus(transmittance);
}

// Kamera di dalam air.
void UnderwaterFog(inout vec3 color, in TranslucentMask mask, in float waterDepth) {
	float fogDensity = mix(WATER_FOG_DENSITY * UW_FOG * fma(0.05, wetnessCustom * eyeSkylightFix, 0.1), 0.5, mask.ice) * waterDepth / WATER_TRANSPARENCY;

	// penyerapan ke arah teal: merah paling cepat hilang, hijau-sian paling lama bertahan (air tropis)
	vec3 uwAbsorption = mix(waterAbsorption, vec3(0.45, 0.11, 0.13), saturate(UW_TEAL_TINT * 0.7)) * WATER_ABSORPTION;
	vec3 sigma = uwAbsorption * 8.0 + 0.03;

	// Perkiraan kedalaman kamera dari skylight: Minecraft mengurangi skylight 1 level per blok air.
	float skyFrac = pow(saturate(eyeSkylightFix), 1.0 / 6.0);
	float camDepth = (1.0 - skyFrac) * 15.0;
	float camDepthFactor = 1.0 - exp(-camDepth * 0.15);

	#if defined IS_OVERWORLD
		vec3 waterFogColor = mix(skyIlluminance * 0.4, vec3(GetLuminance(skyIlluminance) * 0.1), 0.8 * wetnessCustom * eyeSkylightFix) * rPI;
		// warna hamburan air mengikuti warna yang lolos dari penyerapan, kecerahan tetap
		waterFogColor = mix(waterFogColor, vec3(GetLuminance(waterFogColor)) * normalize(expf(-uwAbsorption * 4.0)) * 1.7320508, saturate(UW_TEAL_TINT * 0.8));
	#else
		vec3 waterFogColor = vec3(0.035, 0.5, 0.7) * rPI;
	#endif

	// makin dalam: cahaya melemah (Beer-Lambert) dan warna bergeser ke biru gelap
	waterFogColor *= max(expf(-sigma * (0.07 * camDepth)), vec3(0.05));
	waterFogColor = mix(waterFogColor, vec3(GetLuminance(waterFogColor)) * WaterDepthTint(camDepthFactor), camDepthFactor * 0.6 * saturate(WATER_COLOR_STRENGTH));

	// ekstingsi kontinu berdasarkan jarak (tanpa lantai kepadatan tetap)
	vec3 transmittance = expf(-sigma * max(fogDensity, 0.25));

	color *= transmittance;
	color += waterFogColor * UW_SCATTERING * oneMinus(transmittance);
}

/*
void WaterFog(inout vec3 color, in TranslucentMask mask, in float waterSkylight, in vec3 viewDir, in float opaqueDepth, in float waterDepth)
{
	if (mask.water + mask.ice + isEyeInWater < 0.5 || isEyeInWater > 1) return;

	if (isEyeInWater == 0) waterDepth = opaqueDepth - waterDepth;		

	float fogDensity = mix(WATER_FOG_DENSITY * fma(0.1, wetnessCustom * eyeSkylightFix, 0.14), 0.7, mask.ice);

	vec3 waterFogColor = vec3(0.05, 0.7, 1.0) * (1.0 + mask.ice);
	waterFogColor = mix(waterFogColor, vec3(0.5), 0.7 * wetnessCustom * eyeSkylightFix);
	waterFogColor *= 0.02 * dot(vec3(0.33333), skyIlluminance);

	vec3 waterSunlightVector = refract(-mat3(gbufferModelView) * worldLightVector, gbufferModelView[1].xyz, 1.0 / WATER_REFRACT_IOR);
	float scatter = 1.0 / (fma(saturate(fma(dot(waterSunlightVector, viewDir), 0.5, 0.5)), 10.0, 0.1));

	if (isEyeInWater == 0) {
		waterFogColor *= waterSkylight;
		waterFogColor += waterFogColor * directIlluminance * 8.0 * scatter;
	}else{
		waterFogColor *= oneMinus(wetnessCustom * 0.4);
		fogDensity *= 0.5;
		vec3 waterSunlightScatter = directIlluminance * scatter * waterFogColor * 2.0;

		float eyeWaterDepth = saturate(eyeBrightnessSmooth.y / 120.0 - 0.8);

		waterFogColor *= fma(dot(viewDir, gbufferModelView[1].xyz), 0.4, 0.6);
		waterFogColor += waterSunlightScatter * eyeWaterDepth;
	}

	float visibility = expf(-waterDepth * fogDensity);
		
	visibility = clamp(visibility, 0.35 * mask.ice, 1.0);

	color *= expf(-(waterAbsorption * 8.0 + 0.03) * fogDensity * waterDepth + 0.3 + isEyeInWater * 1.2);

	color = mix(waterFogColor * 12.0, color, visibility);
}
*/