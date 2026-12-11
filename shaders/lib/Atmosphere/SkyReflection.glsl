// Detail langit TAJAM untuk pantulan di air, kaca, dan permukaan mengilap.
//
// Sky capture hanya beresolusi 255x256 (~1.4 derajat per texel), jadi bintang,
// bulan, garis meteor, dan kilau matahari hilang / buram di pantulan -> permukaan terlihat flat.
// Di sini objek-objek itu dihitung ulang per-piksel memakai arah pantulan yang sudah
// terganggu normal gelombang, sehingga bintang jadi kilau-kilau kecil dan garis komet
// meliuk mengikuti riak air.
//

vec3 SkyReflectionDetails(in vec3 worldDir) {
	if (worldDir.y < 0.02) return vec3(0.0);

	vec3 skyDetail = RenderStars(worldDir) * 3.0;
	#ifdef METEOR
		skyDetail += RenderMeteors(worldDir);
	#endif
	#ifdef ANIME_STARS
		skyDetail += StarSparkles(worldDir) * 2.0 + MilkyWay(worldDir) * 2.0;
	#endif

	vec3 col = skyDetail;
	col += RenderMoonReflection(worldDir, worldSunVector);
	#ifdef ANIME_STARS
		col += MoonGlow(worldDir);
	#endif
	#ifdef SUN_STARBURST
		col += SunStarburst(worldDir);
	#endif

	// kilau matahari rendah (pagi / senja): kolom oranye di air; siang bolong tidak diubah
	float sunLow = (1.0 - smoothstep(0.12, 0.45, worldSunVector.y)) * smoothstep(-0.03, 0.06, worldSunVector.y);
	if (sunLow > 1e-3) {
		vec3 sunCol = texture(colortex5, ProjectSky(worldSunVector) + vec2(0.0, skyCaptureRes.y * screenPixelSize.y)).rgb;
		sunCol /= max(max(sunCol.r, max(sunCol.g, sunCol.b)), 1e-3);
		col += sunCol * RenderSunReflection(worldDir, worldSunVector).g * 0.012 * sunLow;
	}

	return col * WATER_SKY_DETAILS_STRENGTH;
}
