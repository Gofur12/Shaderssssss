// ============================================================
// SUMBER : shaders/Lib/IndividualFounctions/EndSky.glsl
// ISI    : Noise FBM bernama 'Cloud' di End, dipakai untuk piringan akresi black hole, BUKAN awan langit
// Potongan kode (bukan file utuh). Nomor baris = baris asli.
// ============================================================

// ---------- baris 269-313 ----------
float Calculate3DNoise(vec3 position){
	vec3 p = floor(position);
	vec3 b = curve(fract(position));

	vec2 uv = 17.0 * p.z + p.xy + b.xy;
	vec2 rg = textureLod(noisetex, (uv + 0.5) / 64.0, 0.0).zx;

	return mix(rg.x, rg.y, b.z);
}

float CalculateCloudFBM(vec3 position, vec3 shift){
	const int octaves = 4;
	const float octAlpha = 0.87;
	const float octScale = 2.5;
	const float octShift = (octAlpha / octScale) / octaves;

	float accum = 0.0;
	float alpha = 0.5;

	for (int i = 0; i < octaves; i++) {
		accum += alpha * Calculate3DNoise(position);
		position = (position + shift) * octScale;
		alpha *= octAlpha;
	}

	return accum + octShift;
}

float CalculateCloudFBM_LQ(vec3 position, vec3 shift){
	const int octaves = 3;
	const float octAlpha = 0.9;
	const float octScale = 2.0;
	const float octShift = (octAlpha / octScale) / octaves;

	float accum = 0.0;
	float alpha = 0.5;

	for (int i = 0; i < octaves; i++) {
		accum += alpha * Calculate3DNoise(position);
		position = (position + shift) * octScale;
		alpha *= octAlpha;
	}

	return accum + octShift;
}
