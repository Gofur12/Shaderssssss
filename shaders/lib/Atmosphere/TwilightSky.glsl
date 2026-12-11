// Langit senja "kataware-doki" gaya Your Name / Kimi no Na wa, berubah menurut tahap waktu.
//
// Palet disamakan dengan tahap-tahap pada gambar referensi:
//  - jam biru / pra-fajar : navy dengan horizon lilac pucat
//  - fajar (pagi)         : lilac -> pink -> peach krem, pastel
//  - senja (sore)         : oranye -> magenta -> plum (lebih gelap dan lebih jenuh), lalu ungu-indigo
// Pagi dan sore dibedakan dari sisi matahari: terbit di timur (+x) = pagi, terbenam di barat = sore.
// Kecerahan (luminans) langit asli dipertahankan, jadi eksposur tidak berubah; hanya warnanya yang diarahkan.
// Siang bolong dan malam pekat tidak tersentuh.

vec3 TwilightSky(in vec3 sky, in vec3 worldDir) {
	float sunY = worldSunVector.y;

	float deep = smoothstep(0.0, 0.16, -sunY);        // 0 = matahari di horizon, 1 = jauh di bawah horizon
	float blueHour = smoothstep(0.10, 0.24, -sunY);   // jam biru

	// puncak saat matahari tepat di sekitar horizon (sedikit di bawahnya); jam biru diperpanjang sampai langit gelap
	float tw = exp(-sqr((sunY + 0.03) / 0.20));
	tw = max(tw, blueHour * (1.0 - smoothstep(0.22, 0.34, -sunY)) * 0.9) * TWILIGHT_STRENGTH;
	if (tw < 1e-3) return sky;

	float morning = smoothstep(-0.10, 0.10, worldSunVector.x);
	tw *= mix(SUNSET_INTENSITY, 1.0, morning);   // sunset (sore) mengikuti SUNSET_INTENSITY
	if (tw < 1e-3) return sky;

	float e = max(worldDir.y, 0.0);

	// 1 = menghadap sisi matahari, 0 = sisi berlawanan
	vec3 sunH = normalize(vec3(worldSunVector.x, 0.0, worldSunVector.z) + vec3(1e-5, 0.0, 0.0));
	vec3 dirH = normalize(vec3(worldDir.x, 0.0, worldDir.z) + vec3(1e-5, 0.0, 0.0));
	float toward = dot(dirH, sunH) * 0.5 + 0.5;

	const vec3 lumaW = vec3(0.2126, 0.7152, 0.0722);

	// palet saat matahari di horizon (sama untuk pagi dan sore), lalu mendalam menurut tahap
	vec3 cSunHorizon  = mix(vec3(1.00, 0.42, 0.16), mix(vec3(0.95, 0.36, 0.30), vec3(0.80, 0.62, 0.84), morning), deep);
	vec3 cAntiHorizon = mix(vec3(0.82, 0.44, 0.74), mix(vec3(0.70, 0.40, 0.66), vec3(0.62, 0.58, 0.80), morning), deep);
	vec3 cMagenta     = mix(vec3(0.96, 0.32, 0.56), mix(vec3(0.72, 0.24, 0.50), vec3(0.34, 0.34, 0.66), morning), deep);
	vec3 cPurple      = mix(vec3(0.50, 0.30, 0.86), mix(vec3(0.40, 0.20, 0.55), vec3(0.22, 0.26, 0.58), morning), deep);
	vec3 cZenith      = mix(vec3(0.10, 0.24, 0.82), mix(vec3(0.30, 0.18, 0.42), vec3(0.10, 0.17, 0.40), morning), deep);

	vec3 horizon = mix(cAntiHorizon, cSunHorizon, toward * toward);
	vec3 col = mix(horizon, cMagenta, smoothstep(0.02, 0.28, e));
	col = mix(col, cPurple, smoothstep(0.18, 0.55, e));
	col = mix(col, cZenith, smoothstep(0.45, 1.00, e));

	// jam biru: seluruh langit menjadi navy dengan horizon lilac pucat
	vec3 bh = mix(vec3(0.55, 0.55, 0.75), vec3(0.18, 0.25, 0.52), smoothstep(0.0, 0.35, e));
	bh = mix(bh, vec3(0.09, 0.15, 0.34), smoothstep(0.25, 0.90, e));
	col = mix(col, bh, blueHour);

	// cahaya menyala di horizon sisi matahari (hilang saat jam biru)
	float glow = toward * toward * toward * exp(-e / 0.12) * oneMinus(blueHour);

	float lum = dot(sky, lumaW);
	vec3 target = col / dot(col, lumaW) * lum * (1.0 + 1.2 * SHINKAI_SKY_GLOW * glow);

	// SUNSET_INTENSITY juga menggeser kejenuhan warna sore (di atas 1 lebih pekat, di bawah 1 lebih pucat)
	float eveSat = mix(1.0 + 0.4 * (SUNSET_INTENSITY - 1.0), 1.0, morning);
	target = max(mix(vec3(dot(target, lumaW)), target, eveSat), vec3(0.0));

	return mix(sky, target, saturate(tw * 0.9));
}
