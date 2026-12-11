// ============================================================
// SUMBER : shaders/composite2.fsh
// ISI    : Bayangan awan global ke volumetric fog di pantulan
// Potongan kode (bukan file utuh). Nomor baris = baris asli.
// ============================================================

// ---------- baris 58-58 ----------
#include "/Lib/IndividualFounctions/CloudShadow.glsl"

// ---------- baris 201-219 ----------
				#ifdef VFOG
					#ifdef VFOG_REFLECTION
						float globalCloudShadow = GetSmoothCloudShadow();

						#ifdef UNDERWATER_VFOG
							if (isEyeInWater == 1) volumetricReflection += UnderwaterVolumetricFog(worldPos, endPos, rayWorldDir, globalCloudShadow);
						#endif

						float fogTimeFactor = 1.0;
						#ifndef VFOG_IGNORE_WORLDTIME
							#ifndef DISABLE_LOCAL_PRECIPITATION
								fogTimeFactor *= mix(1.0 - timeNoon, 1.0, wetness * (1.0 - eyeNoPrecipitationSmooth * 0.7));
							#else
								fogTimeFactor *= mix(1.0 - timeNoon, 1.0, wetness);
							#endif
						#endif
						
						float fogTransmittance = 1.0;
						if (fogTimeFactor > 0.01 && isEyeInWater == 0) VolumetricFog(volumetricReflection, worldPos, endPos, rayWorldDir, globalCloudShadow, fogTimeFactor, fogTransmittance);
