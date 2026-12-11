#version 450 compatibility

#define IS_OVERWORLD


layout(location = 0) out vec2 specularData;
layout(location = 1) out vec3 sceneData;

in vec2 screenCoord;

flat in vec3 directIlluminance;
flat in vec3 skyIlluminance;
flat in vec3 blocklightColor;

flat in vec4 skySHR;
flat in vec4 skySHG;
flat in vec4 skySHB;

//----------------------------------------------------------------------------//

uniform sampler2DShadow shadowtex1;
uniform sampler2D shadowtex0;
uniform sampler2D shadowcolor0;
uniform sampler2D shadowcolor1;

#include "/lib/Head/Common.inc"
#include "/lib/Head/Uniforms.inc"

#include "/lib/Atmosphere/Atmosphere.glsl"
#ifdef IS_IRIS
	uniform sampler3D cloudBaseNoise;
	uniform sampler3D cloudDetailNoise;
	#define sunIlluminance directIlluminance
	#include "/lib/Atmosphere/NubisClouds.glsl"
	#undef sunIlluminance
#endif
#ifdef METEOR
	#include "/lib/Atmosphere/Meteor.glsl"
#endif
#ifdef SUN_STARBURST
	#include "/lib/Atmosphere/SunStarburst.glsl"
#endif
#ifdef DAY_LOOK
	#include "/lib/Atmosphere/DayLook.glsl"
#endif
#ifdef ANIME_STARS
	#include "/lib/Atmosphere/StarSparkle.glsl"
#endif

//----// STRUCTS //-------------------------------------------------------------------------------//

#include "/lib/Head/Mask.inc"
#include "/lib/Head/Material.inc"

//----// FUNCTIONS //-----------------------------------------------------------------------------//

#include "/lib/Head/Functions.inc"

#include "/lib/Lighting/SunLighting.glsl"
#include "/lib/Lighting/ColoredBlocklight.glsl"

//#include "/lib/Water/WaterFog.glsl"

#ifdef GI_ENABLED
	vec4 SpatialFilter(in vec3 normal, in float dist, in float NdotV) {
		ivec2 texel = ivec2(gl_FragCoord.xy) / 2;

		float sumWeight = 0.1;
		vec4 light = texelFetch(colortex0, texel, 0) * sumWeight;

		for (uint i = 0u; i < 16u; ++i) {
			ivec2 offset = offset4x4[i];
			ivec2 sampleTexel = texel + offset * 2;
			if (clamp(sampleTexel, ivec2(1), ivec2(screenSize * 0.5) - 1) != sampleTexel) continue;

			vec4 prevData = texelFetch(colortex0, sampleTexel + ivec2(viewWidth * 0.5, 0), 0);

			float weight = exp2(-dotSelf(offset) * 0.1);
			weight *= exp2(-distance(prevData.w, dist) * 4.0 * NdotV); // Dist
			weight *= pow16(max0(dot(prevData.xyz, normal))); // Normal

			light += texelFetch(colortex0, sampleTexel, 0) * weight;
			sumWeight += weight;
		}

		light /= max(1e-6, sumWeight);
		//light.rgb = SRGBtoLinear(light.rgb);

		return light;
	}
#endif

//----// MAIN //----------------------------------------------------------------------------------//
void main() {
	ivec2 texel = ivec2(gl_FragCoord.xy);

	vec3 albedoRaw = texelFetch(colortex6, texel, 0).rgb;
	vec3 albedo = SRGBtoLinear(albedoRaw);

	float depth = GetDepthFix(texel);

	vec3 viewPos = ScreenToViewSpace(vec3(screenCoord, depth));

	#if defined DISTANT_HORIZONS
		bool dhRange = depth >= 1.0;
		if (dhRange) {
			depth = GetDepthDH(texel);
			viewPos = ScreenToViewSpaceDH(vec3(screenCoord, depth));
		}
	#endif

	vec3 worldPos = mat3(gbufferModelViewInverse) * viewPos;
	vec3 worldDir = normalize(worldPos);
	// worldPos += gbufferModelViewInverse[3].xyz;
	vec4 gbuffer7 = texelFetch(colortex7, texel, 0);

	int materialID = int(gbuffer7.z * 255.0);

	if (depth >= 1.0 && materialID != 36) {
		// Sky & overlay
		vec2 skyCaptureCoord = ProjectSky(worldDir);
		sceneData = textureBicubic(colortex5, skyCaptureCoord).rgb;
		#ifdef SKY_OVERLAY
			// vec4 skyOverlay = textureBicubic(colortex1, screenCoord);
			vec4 skyOverlay = texelFetch(colortex1, texel, 0);
			sceneData = sceneData * skyOverlay.a + skyOverlay.rgb;
		#endif

		#ifdef DAY_LOOK
			sceneData = DaySunGlow(sceneData, worldDir);
		#endif

		// Sun & Moon
		vec3 transmittance = texture(colortex4, skyCaptureCoord).rgb;
		if (maxOf(transmittance) > 1e-4) {
			vec3 sunmoon = RenderSun(worldDir, worldSunVector);
			sunmoon += albedo * 2.0 * step(0.06, albedo.g) * (0.2 + nightVision);
			sunmoon += RenderStars(worldDir);
			#ifdef METEOR
				sunmoon += RenderMeteors(worldDir);
			#endif
			#ifdef SUN_STARBURST
				sunmoon += SunStarburst(worldDir);
			#endif
			#ifdef ANIME_STARS
				sunmoon += StarSparkles(worldDir) + MoonGlow(worldDir) + MilkyWay(worldDir);
			#endif

			#ifdef SKY_OVERLAY
				sunmoon *= skyOverlay.a;
			#endif

			sceneData += sunmoon * transmittance;
		}

		specularData = vec2(1.0, 0.0);
	} else {
		sceneData = vec3(0.0);

		vec4 gbuffer3 = texelFetch(colortex3, texel, 0);

		#ifdef VOXY_FALLBACK
			// LOD Voxy tanpa kontrak shader: albedo (colortex6) terisi tapi normal dan lightmap kosong, sehingga terrain jauh menjadi hitam.
			// Pada piksel seperti itu normal direkonstruksi dari depth dan cahaya langit diberi penuh.
			if (dot(gbuffer3, vec4(1.0)) < 1e-4 && -viewPos.z > 24.0) {
				vec3 lodR = ScreenToViewSpace(vec3((vec2(texel + ivec2( 1, 0)) + 0.5) * screenPixelSize, GetDepthFix(texel + ivec2( 1, 0))));
				vec3 lodL = ScreenToViewSpace(vec3((vec2(texel + ivec2(-1, 0)) + 0.5) * screenPixelSize, GetDepthFix(texel + ivec2(-1, 0))));
				vec3 lodU = ScreenToViewSpace(vec3((vec2(texel + ivec2( 0, 1)) + 0.5) * screenPixelSize, GetDepthFix(texel + ivec2( 0, 1))));
				vec3 lodD = ScreenToViewSpace(vec3((vec2(texel + ivec2( 0,-1)) + 0.5) * screenPixelSize, GetDepthFix(texel + ivec2( 0,-1))));
				vec3 lodDx = abs(lodR.z - viewPos.z) < abs(viewPos.z - lodL.z) ? lodR - viewPos : viewPos - lodL;
				vec3 lodDy = abs(lodU.z - viewPos.z) < abs(viewPos.z - lodD.z) ? lodU - viewPos : viewPos - lodD;
				vec3 lodNormal = normalize(cross(lodDx, lodDy) + vec3(0.0, 0.0, 1e-6));
				if (dot(lodNormal, viewPos) > 0.0) lodNormal = -lodNormal; // hadapkan ke kamera
				gbuffer3.xy = EncodeNormal(lodNormal);
				gbuffer7.rg = vec2(0.0, 1.0);
			}
		#endif
		//int materialIDT = int(texelFetch(colortex1, texel, 0).b * 255.0);

		//MaterialMask materialMask = CalculateMasks(materialID);
		bool isGrass = materialID == 6 || materialID == 27 || materialID == 28 || materialID == 33;

		vec2 mcLightmap = gbuffer7.rg;
		mcLightmap.g = isEyeInWater == 1 ? 0.75 : cube(mcLightmap.g);

		vec3 normal = DecodeNormal(gbuffer3.xy);
		vec3 worldNormal = mat3(gbufferModelViewInverse) * normal;

		vec4 specTex = vec4(UnpackUnorm2x8(gbuffer3.z), UnpackUnorm2x8(gbuffer3.w));
		Material material = GetMaterialData(specTex);
		specTex.x = sqr(oneMinus(specTex.x) * oneMinus(wetnessCustom * 0.3));
		specularData = specTex.xy;

		float rawNdotL = dot(worldNormal, worldLightVector);

		// Grass points up
		if (isGrass) worldNormal = vec3(0.0, 1.0, 0.0);

		float opaqueDepth = -viewPos.z;
		//float waterDepth = ScreenToViewSpace(depthT);
		float LdotV = dot(worldLightVector, -worldDir);
		
		//vec3 halfWay = normalize(worldLightVector - worldDir);
		float NdotV = saturate(dot(worldNormal, -worldDir));
		float NdotL = dot(worldNormal, worldLightVector);
		float halfwayNorm = inversesqrt(2.0 * LdotV + 2.0);
		float NdotH = (NdotL + NdotV) * halfwayNorm;
		float LdotH = LdotV * halfwayNorm + halfwayNorm;

		worldPos += gbufferModelViewInverse[3].xyz;

		// Redup cahaya matahari saat hujan
		float rainDim = mix(1.0, 0.03, wetness);

		// Sunlight
		vec3 waterTint = isEyeInWater == 1 ? vec3(0.6, 0.9, 1.2) / max(3.0, opaqueDepth * 0.1 * WATER_FOG_DENSITY) : vec3(1.0);	
		vec3 sunlightMult = 64.0 * waterTint * SUNLIGHT_INTENSITY * directIlluminance * rainDim;
		#ifdef ANIME_SHADING
			sunlightMult *= 1.0 + 0.25 * ANIME_SHADING_STRENGTH;
		#endif
		vec3 diffuse = vec3(1.0);

		#ifdef TAA_ENABLED
			float dither = BlueNoiseTemporal();
		#else
			float dither = InterleavedGradientNoise(gl_FragCoord.xy);
		#endif

		//float sssDepth;

		float distortFactor;
		vec3 normalOffset = worldNormal * (dotSelf(worldPos) * 4e-5 + 2e-2) * (2.0 - saturate(NdotL));

		vec3 shadowProjPos = WorldPosToShadowProjPosBias(worldPos + normalOffset, distortFactor);	

		float distanceFade = saturate(pow16(rcp(shadowDistance * shadowDistance) * dotSelf(worldPos)));

		vec2 blockerSearch = BlockerSearch(shadowProjPos, dither);

		if (materialID == 35 || materialID == 36) specTex.ba += 0.2;

		#if TEXTURE_FORMAT == 0 && defined MC_SPECULAR_MAP
			float hasSSScattering = step(64.5 / 255.0, specTex.b);
			float sssAmount = oneMinus(distanceFade) * remap(64.0 / 255.0, 1.0, specTex.b * hasSSScattering) * SUBSERFACE_SCATTERING_STRENTGH;
		#else
			float sssAmount = oneMinus(distanceFade) * remap(64.0 / 255.0, 1.0, specTex.a) * SUBSERFACE_SCATTERING_STRENTGH;
		#endif
		if (sssAmount > 1e-4) {
			vec3 subsurfaceScattering = CalculateSubsurfaceScattering(albedo, sssAmount, blockerSearch.y, LdotV);
			subsurfaceScattering *= eyeSkylightFix;
			sunlightMult *= 1.0 - sssAmount * 0.5;
			sceneData += subsurfaceScattering * sunlightMult;
		}

		vec3 shadow = vec3(0.0);
		vec3 specular = vec3(0.0);
		if (NdotL > 1e-3) {
			float penumbraScale = max(blockerSearch.x / distortFactor, 2.0 / realShadowMapRes);
			if (distanceFade < 1.0) shadow = PercentageCloserFilter(shadowProjPos, dither, penumbraScale);
			shadow = mix(shadow, vec3(1.0), distanceFade);

			#ifdef IS_IRIS
				// Reuse NUBIS base-volume density for world-space cloud shadows.
				// Convert absolute worldPos back to camera-relative coordinates; CloudShadowTex restores cameraPosition.
				if (worldLightVector.y > 0.08) {
					vec2 cloudAltitude = mix(
						vec2(CLOUD_CLEAR_ALTITUDE, CLOUD_CLEAR_ALTITUDE + CLOUD_CLEAR_THICKNESS),
						vec2(CLOUD_RAIN_ALTITUDE, CLOUD_RAIN_ALTITUDE + CLOUD_RAIN_THICKNESS),
						wetness
					);
					float cloudWind = frameTimeCounter * 0.0005 * CLOUD_SPEED;
					vec3 cloudWindDirection = vec3(-cloudWind, 0.0, cloudWind * 0.2);
					vec2 cloudShadowCoord = (worldPos.xz - cameraPosition.xz) / CLOUD_SHADOW_RANGE + 0.5;
					float cloudShadow = CloudShadowTex(cloudShadowCoord, cloudAltitude, cloudWindDirection);
					shadow *= mix(1.0, cloudShadow, CLOUD_SHADOW_STRENGTH);
				}
			#endif

			#ifdef WATER_CAUSTICS
				// Cahaya matahari yang menembus air melemah menurut kedalaman (merah hilang lebih dulu),
				// sehingga caustics di dasar laut dalam redup dan kebiruan.
				if (distanceFade < 1.0) {
					ivec2 causticTexel = ivec2(shadowProjPos.xy * realShadowMapRes);
					if (step(shadowProjPos.z, texelFetch(shadowtex0, causticTexel, 0).x) < 0.5) {
						float surfaceMark = texelFetch(shadowcolor1, causticTexel, 0).w;
						if (surfaceMark > 0.1) {
							float lightDepth = max0(surfaceMark * 512.0 - 128.0 - (worldPos.y + cameraPosition.y));
							shadow *= expf(-(waterAbsorption * (8.0 * WATER_ABSORPTION) + 0.03) * (0.035 * lightDepth));
						}
					}
				}
			#endif

			if (maxOf(shadow) > 1e-6) {
				#ifdef SCREEN_SPACE_SHADOWS
					#if defined DISTANT_HORIZONS
						if (dhRange) shadow *= ScreenSpaceShadowDH(viewPos, vec3(screenCoord, depth), dither, sssAmount);		
						else shadow *= ScreenSpaceShadow(viewPos, vec3(screenCoord, depth), dither, sssAmount);
					#else
						shadow *= ScreenSpaceShadow(viewPos, vec3(screenCoord, depth), dither, sssAmount);
					#endif
				#endif
				diffuse *= DiffuseHammon(LdotV, NdotV, NdotL, NdotH, material.roughness, albedo);

				#ifdef PARALLAX_SHADOW
					shadow *= oneMinus(gbuffer7.a);
				#endif

				specular = SpecularBRDF(LdotH, NdotV, rawNdotL, NdotH, sqr(material.roughness), material.f0) * mix(vec3(1.0), albedo, material.isMetal);
				specular *= SPECULAR_HIGHLIGHT_BRIGHTNESS + wetnessCustom;

				#ifdef ANIME_SHADING
					// terminator cahaya lebih tegas: sisi yang hampir membelakangi matahari cepat menggelap
					shadow *= mix(1.0, smoothstep(0.0, 0.45, NdotL), 0.6 * min(ANIME_SHADING_STRENGTH, 1.5));
				#endif

				shadow *= saturate(mcLightmap.g * 1e6);
				shadow *= sunlightMult;
			}
		}

		// Skylight
		if (mcLightmap.g > 1e-5) {
			vec3 skylight = FromSH(skySHR, skySHG, skySHB, worldNormal);
			// skylight *= dot(worldNormal, normalize(worldLightVector + vec3(0.0, 1.0, 0.0))) * 3.0 + 4.5;
			skylight *= worldNormal.y * 2.0 + 3.0;

			vec3 skySunLight = (worldNormal.y * 0.24 + 0.4) * directIlluminance;
			//skylight += skySunLight;

			skylight = mix(skylight, skySunLight, wetness * 0.7);

			// lightning
			skylight = skylight * (0.8 - wetness * 0.2) + lightningColor * 1.2;

			#ifdef ANIME_SHADING
				// bayangan sedikit lebih dalam di siang hari + tepi benda disinari cahaya langit (rim)
				float rimFres = pow(1.0 - NdotV, 3.0);
				float dayW = smoothstep(0.0, 0.3, worldSunVector.y);
				skylight *= (1.0 - 0.18 * ANIME_SHADING_STRENGTH * dayW) * (1.0 + 1.2 * ANIME_SHADING_STRENGTH * rimFres);
			#endif

			#ifdef AURORA
				skylight *= 1.0 + vec3(0.0, 3.0, 1.5) * auroraAmount;
			#endif

			sceneData += skylight * mcLightmap.g * SKYLIGHT_INTENSITY;
		}

		// Basic light
		sceneData += BASIC_BRIGHTNESS + nightVision * 0.1;

		// GI AO
		#ifdef GI_ENABLED
			vec4 indirectData = SpatialFilter(normal, opaqueDepth, NdotV);
			float ao = indirectData.a;
		#elif defined SSAO_ENABLED
			float ao = texelFetch(colortex0, texel / 2, 0).a;
		#else
			float ao = 1.0;
		#endif

		#if defined GI_ENABLED
			if (distanceFade > 1e-3) indirectData.rgb = indirectData.rgb * oneMinus(distanceFade) + 0.04 * oneMinus(saturate(NdotL * 1e2)) * distanceFade;
			if (isEyeInWater == 0) indirectData.rgb *= saturate(mcLightmap.g * 5.0);
			sceneData += indirectData.rgb * GI_BRIGHTNESS * sunlightMult * 0.25;
		#else
			float bounce = CalculateFakeBouncedLight(worldNormal);
			sceneData += bounce * sqr(mcLightmap.g) * sunlightMult;
		#endif

		sceneData *= ao;

		// Block light
		#include "/lib/Lighting/BlockLighting.glsl"

		sceneData += shadow * diffuse;
		sceneData *= albedo;

		if (isEyeInWater == 0) material.isMetal *= 0.2 * smoothstep(0.3, 0.8, mcLightmap.g) + 0.8;
		sceneData *= oneMinus(material.isMetal);
		sceneData += shadow * specular;
	}

	sceneData = clamp16F(sceneData);
}

/* DRAWBUFFERS:04 */