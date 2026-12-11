// Cahaya blok berwarna sesuai sumbernya (screen-space).
// Sebelumnya semua cahaya blok memakai satu warna global (suhu obor). Sekarang tiap piksel mencari sumber cahaya yang
// TERLIHAT di sekitarnya (lava, obor jiwa, glowstone, sea lantern, redstone, froglight, dst.) dan mewarnai cahaya
// yang jatuh ke permukaan dengan warna tekstur sumber itu. Luminans tetap sama dengan warna global; hanya rona yang berganti.
// Batasan: hanya sumber yang terlihat di layar yang dihitung; sumber di balik dinding / di luar layar memakai warna global.

#define COLORED_BLOCKLIGHT // Cahaya blok mengikuti warna sumbernya (lava oranye, obor jiwa biru, redstone merah, dst.), bukan satu warna global.
#define COLORED_BLOCKLIGHT_STRENGTH 1.0 // Seberapa kuat warna sumber menggantikan warna global. [0.25 0.5 0.75 1.0]
#define COLORED_BLOCKLIGHT_RANGE 8.0 // Jarak (blok) pencarian sumber cahaya di sekitar permukaan. [4.0 6.0 8.0 12.0 16.0]

#ifdef COLORED_BLOCKLIGHT

bool IsLightEmitterMaterial(in int id) {
	// 15 lava, 20/36 menyala penuh, 21 obor/lentera, 22 api, 23 glowstone dkk, 24 sea lantern, 25 redstone,
	// 26 api jiwa dkk, 28 glow berry, 29 rel/blok redstone, 30 beacon, 33 menyala sebagian
	return id == 15 || (id >= 20 && id <= 26) || id == 28 || id == 29 || id == 30 || id == 33 || id == 36;
}

vec3 LocalBlocklightColor(in ivec2 texel, in vec3 viewPos, in float blockLevel, in vec3 fallback) {
	// tidak ada cahaya blok di piksel ini -> tidak perlu mencari sumber
	if (blockLevel < 0.03) return fallback;

	float distZ = max(-viewPos.z, 0.5);
	float pxPerBlock = gbufferProjection[1][1] * 0.5 * screenSize.y / distZ;
	float radiusPx = clamp(COLORED_BLOCKLIGHT_RANGE * pxPerBlock, 4.0, 0.3 * screenSize.y);
	float radiusSq = COLORED_BLOCKLIGHT_RANGE * COLORED_BLOCKLIGHT_RANGE;

	// putaran acak per piksel (blue noise) + bergeser tiap frame; TAA merata-ratakan sisanya
	float rot = 6.28318530718 * fract(texelFetch(noisetex, texel & 255, 0).y + float(frameCounter) * 0.61803398875);

	vec3 sumColor = vec3(0.0);
	float sumWeight = 0.0;

	const int taps = 14;
	for (int i = 0; i < taps; ++i) {
		float fi = (float(i) + 0.5) / float(taps);
		float angle = rot + float(i) * 2.39996323;
		ivec2 sTexel = texel + ivec2(round(vec2(cos(angle), sin(angle)) * (radiusPx * sqrt(fi))));
		if (clamp(sTexel, ivec2(0), ivec2(screenSize) - 1) != sTexel) continue;

		int sId = int(texelFetch(colortex7, sTexel, 0).z * 255.0 + 0.5);
		if (!IsLightEmitterMaterial(sId)) continue;

		float sDepth = texelFetch(depthtex1, sTexel, 0).x;
		if (sDepth >= 1.0 || sDepth < 0.56) continue;

		vec3 sAlbedo = SRGBtoLinear(texelFetch(colortex6, sTexel, 0).rgb);
		float m = maxOf(sAlbedo);
		if (m < 0.12) continue; // bagian gelap tekstur (batang obor, rangka lentera) tidak bercahaya

		vec3 d = ScreenToViewSpace(vec3((vec2(sTexel) + 0.5) * screenPixelSize, sDepth)) - viewPos;
		float distSq = dot(d, d);
		if (distSq > radiusSq) continue;

		float weight = smoothstep(0.12, 0.5, m) / (1.0 + distSq * 0.5);
		sumColor += (sAlbedo / m) * weight; // rona murni (komponen terbesar = 1)
		sumWeight += weight;
	}

	if (sumWeight < 1e-4) return fallback;

	vec3 chroma = sumColor / sumWeight;
	// jaga luminans warna global; hanya rona yang diganti
	vec3 tinted = chroma * (GetLuminance(fallback) / max(GetLuminance(chroma), 1e-3));
	float amount = saturate(sumWeight * 1.5) * COLORED_BLOCKLIGHT_STRENGTH;
	return mix(fallback, tinted, amount);
}

#endif
