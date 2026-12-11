// ============================================================
// SUMBER : shaders/Lib/IndividualFounctions/MotionBlur.glsl
// ISI    : Simpan nilai bayangan awan global (smooth) ke piksel colortex2 (40, layar.y-1)
// Potongan kode (bukan file utuh). Nomor baris = baris asli.
// ============================================================

// ---------- baris 30-30 ----------
#include "/Lib/IndividualFounctions/CloudShadow.glsl"

// ---------- baris 304-308 ----------
	#if defined VOLUMETRIC_CLOUDS && defined CLOUD_SHADOW
		if (texel == vec2(40.0, screenSize.y - 1.0)){
			data2.a = mix(data2.a, CloudShadowFromTex(vec3(0.0)), 2.0 * frameTime);
		}
	#endif
