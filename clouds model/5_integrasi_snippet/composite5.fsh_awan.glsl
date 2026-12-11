// ============================================================
// SUMBER : shaders/composite5.fsh
// ISI    : Bayangan awan global ke fog & refraksi air
// Potongan kode (bukan file utuh). Nomor baris = baris asli.
// ============================================================

// ---------- baris 64-64 ----------
#include "/Lib/IndividualFounctions/CloudShadow.glsl"

// ---------- baris 71-71 ----------
void WaterRefractionLite(inout vec3 color, MaterialMask mask, vec3 normal, vec3 worldPos, vec3 viewPos, float waterDist, float opaqueDist, float fogTimeFactor, float cloudShadow){

// ---------- baris 231-231 ----------
	float globalCloudShadow	= GetSmoothCloudShadow();

// ---------- baris 238-238 ----------
		WaterRefractionLite(color, materialMask, gbuffer.normalW, worldPos, viewPos, waterDist, opaqueDist, fogTimeFactor, globalCloudShadow);

// ---------- baris 271-278 ----------
	#ifdef VFOG
		#ifdef UNDERWATER_VFOG
			if (isEyeInWater == 1) color += UnderwaterVolumetricFog(vec3(0.0), worldPos, worldDir, globalCloudShadow);
		#endif

		float fogTransmittance = 1.0;
		if (fogTimeFactor > 0.01 && isEyeInWater == 0) VolumetricFog(color, vec3(0.0), rayWorldPos, worldDir, globalCloudShadow, fogTimeFactor, fogTransmittance);
	#endif
