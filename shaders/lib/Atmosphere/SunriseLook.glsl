// SUNRISE ala Your Name / Kimi no Na wa  (NEBULA REALISM)
//
// Acuan: gambar lautan awan saat matahari terbit --
//   - langit atas biru kobalt pekat, turun ke lilac -> pink mawar -> peach -> pita oranye-emas di horizon
//   - inti matahari putih-hangat dengan cahaya lebar, cincin halo tipis berwarna spektrum
//
// Cara kerja (sama dengan DayLook / TwilightSky): luminans langit asli DIPERTAHANKAN, hanya warnanya
// yang diarahkan, jadi eksposur otomatis tidak berubah. Aktif hanya pagi (matahari di timur, +x)
// saat matahari berada di sekitar horizon. SUNRISE_INTENSITY = 0 mengembalikan tampilan lama.

float SunriseAmount() {
	float sunY = worldSunVector.y;
	float east = smoothstep(-0.02, 0.12, worldSunVector.x);                                  // timur = pagi
	float rise = smoothstep(-0.16, -0.02, sunY) * (1.0 - smoothstep(0.12, 0.34, sunY));      // pra-fajar -> matahari naik
	return east * rise * SUNRISE_INTENSITY;
}

// t = 0 sisi dalam cincin (merah) ... 1 sisi luar (biru-ungu)
vec3 SunriseHaloSpectrum(in float t) {
	return vec3(
		1.0 - smoothstep(0.25, 0.65, t),
		smoothstep(0.0, 0.35, t) * (1.0 - smoothstep(0.55, 1.0, t)),
		smoothstep(0.35, 0.85, t)
	);
}

vec3 SunriseSky(in vec3 sky, in vec3 worldDir) {
	float sr = SunriseAmount();
	if (sr < 1e-3) return sky;

	const vec3 lumaW      = vec3(0.2126, 0.7152, 0.0722);
	const vec3 cGold      = vec3(1.00, 0.56, 0.18);
	const vec3 cPeach     = vec3(1.00, 0.69, 0.57);
	const vec3 cRose      = vec3(0.88, 0.54, 0.74);
	const vec3 cLilac     = vec3(0.55, 0.45, 0.88);
	const vec3 cCobalt    = vec3(0.09, 0.21, 0.78);
	const vec3 cCyan      = vec3(0.34, 0.70, 0.95);
	const vec3 cPaleLilac = vec3(0.78, 0.72, 0.90);

	float sunY = worldSunVector.y;
	float e = max(worldDir.y, 0.0);

	// 1 = pra-fajar (biru), 0 = matahari sudah di horizon atau naik
	float pre = 1.0 - smoothstep(-0.12, -0.01, sunY);

	// 1 = menghadap sisi matahari, 0 = sisi berlawanan
	vec3 sunH = normalize(vec3(worldSunVector.x, 0.0, worldSunVector.z) + vec3(1e-5, 0.0, 0.0));
	vec3 dirH = normalize(vec3(worldDir.x, 0.0, worldDir.z) + vec3(1e-5, 0.0, 0.0));
	float toward = dot(dirH, sunH) * 0.5 + 0.5;
	float tw2 = toward * toward;

	// sisi matahari: emas -> peach -> mawar -> lilac -> kobalt
	vec3 sunSide = mix(cGold, cPeach, smoothstep(0.00, 0.10, e));
	sunSide = mix(sunSide, cRose, smoothstep(0.06, 0.26, e));
	sunSide = mix(sunSide, cLilac, smoothstep(0.20, 0.50, e));
	sunSide = mix(sunSide, cCobalt, smoothstep(0.42, 0.95, e));
	// pra-fajar: emas belum muncul, horizon lilac pucat -> biru tua
	sunSide = mix(sunSide, mix(cPaleLilac, cCobalt, smoothstep(0.0, 0.50, e)), pre * 0.85);

	// sisi berlawanan: pastel lilac -> sian -> kobalt
	vec3 anti = mix(cPaleLilac, cCyan, smoothstep(0.0, 0.22, e));
	anti = mix(anti, cCobalt, smoothstep(0.30, 0.95, e));

	vec3 col = mix(anti, sunSide, tw2);

	// dekat inti matahari: putih hangat
	float cs = max(dot(worldDir, worldSunVector), 0.0);
	col = mix(col, vec3(1.0, 0.93, 0.74), pow(cs, 40.0) * 0.60 * oneMinus(pre));

	// pita cahaya di horizon sisi matahari
	float glow = tw2 * tw2 * exp(-e / 0.10) * oneMinus(pre) * SHINKAI_SKY_GLOW;

	float lum = dot(sky, lumaW) * (1.0 + 0.9 * glow);
	vec3 target = col / dot(col, lumaW) * lum;

	// cincin halo spektrum di sekitar matahari (~21 derajat), hanya di atas horizon
	float ang = degrees(acos(clamp(dot(worldDir, worldSunVector), -1.0, 1.0)));
	float u = (ang - 20.5) / 3.5;
	float band = smoothstep(0.0, 0.25, u) * (1.0 - smoothstep(0.75, 1.0, u));
	float haloVis = smoothstep(-0.01, 0.05, worldDir.y) * oneMinus(pre) * (1.0 - smoothstep(0.10, 0.30, sunY));
	target += SunriseHaloSpectrum(saturate(u)) * dot(sky, lumaW) * band * haloVis * 0.35;

	return mix(sky, target, saturate(sr * 0.9));
}
