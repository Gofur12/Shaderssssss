// Tampilan SIANG ala Your Name / Kimi no Na wa
//
//  - DaySky:        langit biru lebih pekat & jenuh (kobalt di atas -> cyan pucat di horizon),
//                   luminans langit asli dipertahankan sehingga eksposur tidak berubah.
//  - DaySunGlow:    silau matahari yang lebar dan lembut (mengalikan warna langit).
//
// Hanya aktif saat matahari tinggi; transisi ke senja ditangani TwilightSky.

float DayAmount() {
	return smoothstep(0.08, 0.40, worldSunVector.y);
}

uniform float postRainAmount; // fase "hujan baru reda" (0..1), uniform kustom dari shaders.properties

vec3 RainbowSpectrum(in float t) { // t = 0 ungu ... 1 merah
	return vec3(
		smoothstep(0.50, 0.95, t) + 0.45 * (1.0 - smoothstep(0.0, 0.30, t)),
		smoothstep(0.15, 0.45, t) * (1.0 - smoothstep(0.55, 0.90, t)),
		1.0 - smoothstep(0.20, 0.60, t)
	);
}

// Pelangi: muncul di sekitar titik berlawanan matahari saat hujan baru reda.
// Utama: ungu 39.5 deg sampai merah 43 deg. Sekunder (lebih redup, urutan warna terbalik): merah 50 deg sampai ungu 54.5 deg.
// Busur terlihat di atas horizon hanya jika matahari lebih rendah dari ~42 deg. Kecerahan relatif terhadap langit di arah yang sama.
vec3 AddRainbow(in vec3 sky, in vec3 worldDir) {
	float amount = RAINBOW * postRainAmount;
	float sunY = worldSunVector.y;
	if (amount < 1e-3 || sunY < 0.0) return sky;

	float vis = smoothstep(0.0, 0.08, sunY) * (1.0 - smoothstep(0.62, 0.75, sunY)) * smoothstep(-0.04, 0.04, worldDir.y);
	if (vis < 1e-3) return sky;

	float ang = degrees(acos(clamp(dot(worldDir, -worldSunVector), -1.0, 1.0)));
	float u1 = (ang - 39.5) / 3.5;
	float u2 = (ang - 50.0) / 4.5;
	float band1 = smoothstep(0.0, 0.15, u1) * (1.0 - smoothstep(0.85, 1.0, u1));
	float band2 = smoothstep(0.0, 0.15, u2) * (1.0 - smoothstep(0.85, 1.0, u2));
	vec3 bow = RainbowSpectrum(saturate(u1)) * band1 + RainbowSpectrum(saturate(1.0 - u2)) * band2 * 0.3;

	float lum = dot(sky, vec3(0.2126, 0.7152, 0.0722));
	return sky + bow * lum * 0.55 * amount * vis;
}

vec3 DaySky(in vec3 sky, in vec3 worldDir) {
	float day = DayAmount();
	if (day < 1e-3) return AddRainbow(sky, worldDir);

	float e = max(worldDir.y, 0.0);

	const vec3 lumaW    = vec3(0.2126, 0.7152, 0.0722);
	const vec3 cHorizon = vec3(0.76, 0.91, 1.00);
	const vec3 cLow     = vec3(0.40, 0.68, 1.00);
	const vec3 cMid     = vec3(0.13, 0.38, 1.00);
	const vec3 cZenith  = vec3(0.04, 0.17, 1.00);

	vec3 col = mix(cHorizon, cLow, smoothstep(0.0, 0.18, e));
	col = mix(col, cMid, smoothstep(0.12, 0.50, e));
	col = mix(col, cZenith, smoothstep(0.40, 1.00, e));

	// sore (golden hour): peach di bawah -> lavender -> biru-violet di atas
	vec3 colGold = mix(vec3(1.00, 0.72, 0.52), vec3(0.66, 0.52, 0.90), smoothstep(0.0, 0.25, e));
	colGold = mix(colGold, vec3(0.25, 0.30, 0.92), smoothstep(0.25, 0.90, e));
	// sore hari (matahari di barat): krem keemasan di bawah -> krem abu -> biru slate di atas (panel "golden" referensi);
	// pagi tetap memakai peach -> lavender di atas
	vec3 colGoldEve = mix(vec3(1.00, 0.80, 0.46), vec3(0.78, 0.74, 0.64), smoothstep(0.0, 0.25, e));
	colGoldEve = mix(colGoldEve, vec3(0.40, 0.55, 0.72), smoothstep(0.25, 0.90, e));
	colGold = mix(colGoldEve, colGold, smoothstep(-0.10, 0.10, worldSunVector.x));
	float goldSky = 1.0 - smoothstep(0.20, 0.55, worldSunVector.y);
	float eveScale = mix(SUNSET_INTENSITY, 1.0, smoothstep(-0.10, 0.10, worldSunVector.x));
	col = mix(col, colGold, saturate(goldSky * 0.75 * eveScale));

	// dekat matahari: putih hangat
	float cs = max(dot(worldDir, worldSunVector), 0.0);
	col = mix(col, vec3(1.0, 0.97, 0.90), pow(cs, 6.0) * 0.6);

	// air glow: horizon bercahaya putih-aqua, lebih kuat di sisi matahari (ciri langit Shinkai)
	vec3 sunHd = normalize(vec3(worldSunVector.x, 0.0, worldSunVector.z) + vec3(1e-5, 0.0, 0.0));
	vec3 dirHd = normalize(vec3(worldDir.x, 0.0, worldDir.z) + vec3(1e-5, 0.0, 0.0));
	float towardD = dot(dirHd, sunHd) * 0.5 + 0.5;
	float airGlow = exp(-e / 0.09) * mix(0.45, 1.0, towardD * towardD) * SHINKAI_SKY_GLOW;
	col = mix(col, vec3(0.92, 0.97, 1.00), saturate(airGlow * 0.25));

	float lum = dot(sky, lumaW) * (1.0 + 0.45 * airGlow * day) * (1.0 + 0.18 * day);
	vec3 target = col / dot(col, lumaW) * lum;
	return AddRainbow(mix(sky, target, saturate(day * DAY_LOOK_STRENGTH * 0.85)), worldDir);
}

vec3 DaySunGlow(in vec3 sky, in vec3 worldDir) {
	float day = smoothstep(0.05, 0.35, worldSunVector.y) * DAY_LOOK_STRENGTH;
	float cosT = dot(worldDir, worldSunVector);
	if (day < 1e-3 || cosT < 0.5) return sky;

	float ang = sqrt(max(2.0 * (1.0 - cosT), 0.0));
	float g = exp(-ang / 0.18) * 0.6 + exp(-ang / 0.04) * 0.9;
	return sky * (1.0 + vec3(1.0, 0.93, 0.78) * g * day);
}
