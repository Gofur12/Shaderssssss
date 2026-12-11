// Lens flare ala ilustrasi anime: gelembung transparan (oranye, teal, biru) + cincin pelangi.
// Sumber: matahari (siang) dan kepala komet utama (malam). Dihitung di ruang layar.
// Diterapkan sebelum tonemap, setelah eksposur, jadi nilainya relatif ke tampilan layar.

// xy = posisi layar (0..1), z = 1 jika arah ada di depan kamera
vec3 FlareProject(in vec3 worldDir) {
	vec3 v = mat3(gbufferModelView) * worldDir;
	float inFront = v.z < -0.05 ? 1.0 : 0.0;
	vec4 clip = gbufferProjection * vec4(v, 1.0);
	return vec3(clip.xy / max(abs(clip.w), 1e-4) * 0.5 + 0.5, inFront);
}

// seberapa terbuka sumber cahaya ke langit (0..1); memudar halus saat di luar layar
float FlareVisibility(in vec2 uv) {
	vec2 off = max(abs(uv - 0.5) - 0.5, vec2(0.0));
	float offFade = 1.0 - smoothstep(0.0, 0.35, max(off.x, off.y));
	if (offFade < 1e-3) return 0.0;

	vec2 c = clamp(uv, vec2(0.001), vec2(0.999));
	float sky = 0.0;
	for (int i = 0; i < 8; ++i) {
		float a = float(i) * 0.7853982;
		vec2 p = clamp(c + vec2(cos(a) / aspectRatio, sin(a)) * 0.02, vec2(0.001), vec2(0.999));
		ivec2 texel = ivec2(p * screenSize);
		bool isOpen = texelFetch(depthtex1, texel, 0).x >= 1.0;
		#if defined DISTANT_HORIZONS
			isOpen = isOpen && texelFetch(dhDepthTex1, texel, 0).x >= 1.0;
		#endif
		sky += isOpen ? 1.0 : 0.0;
	}
	return sky * 0.125 * offFade;
}

vec3 FlareDisc(in vec2 uv, in vec2 pos, in float radius, in vec3 tint, in float ringness) {
	float d = length((uv - pos) * vec2(aspectRatio, 1.0)) / radius;
	if (d > 1.4) return vec3(0.0);
	float fill = (1.0 - smoothstep(0.80, 1.0, d)) * (0.30 + 0.70 * exp(-d * d * 1.5));
	float ring = exp(-sqr((d - 0.92) / 0.10)) * ringness;
	return tint * (fill * 0.70 + ring);
}

vec3 FlareGhosts(in vec2 uv, in vec2 srcUV) {
	vec2 axis = srcUV - 0.5;
	vec3 col = FlareDisc(uv, 0.5 - axis * 0.55, 0.045, vec3(1.00, 0.55, 0.30), 0.35);
	col += FlareDisc(uv, 0.5 - axis * 1.00, 0.100, vec3(0.20, 0.70, 0.65), 0.45);
	col += FlareDisc(uv, 0.5 - axis * 1.60, 0.170, vec3(0.85, 0.55, 0.45), 0.25);
	col += FlareDisc(uv, 0.5 - axis * 2.20, 0.060, vec3(0.35, 0.45, 1.00), 0.40);

	// cincin pelangi tipis di sekitar sumber
	float dist = length((uv - srcUV) * vec2(aspectRatio, 1.0));
	col += vec3(exp(-sqr((dist - 0.200) / 0.006)),
	            exp(-sqr((dist - 0.212) / 0.006)),
	            exp(-sqr((dist - 0.224) / 0.006))) * 0.18;
	return col;
}

vec3 LensFlares(in vec2 uv) {
	vec3 result = vec3(0.0);

	// ---- matahari ----
	float sunK = smoothstep(-0.02, 0.15, worldSunVector.y);
	if (sunK > 1e-3) {
		vec3 sp = FlareProject(worldSunVector);
		if (sp.z > 0.5) {
			vec3 g = FlareGhosts(uv, sp.xy);
			if (max(g.x, max(g.y, g.z)) > 1e-3) {
				result += g * FlareVisibility(sp.xy) * sunK * 0.30;
			}
		}
	}

	// ---- kepala komet utama ----
	#ifdef METEOR
		vec4 mh = MeteorHead();
		if (mh.w > 1e-3) {
			vec3 mp = FlareProject(mh.xyz);
			if (mp.z > 0.5) {
				vec3 g = FlareGhosts(uv, mp.xy);
				if (max(g.x, max(g.y, g.z)) > 1e-3) {
					result += g * vec3(0.55, 0.75, 1.0) * FlareVisibility(mp.xy) * mh.w * 0.14;
				}
			}
		}
	#endif

	return result * LENS_FLARE_STRENGTH;
}
