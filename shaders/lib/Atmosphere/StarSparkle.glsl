// Bintang berkilau ala ilustrasi anime + glow lembut di sekitar bulan.
//
//  - StarSparkles: bintang pastel (putih/biru/pink/kuning) dengan kilau silang 4 ujung
//                  yang berkelip pelan, tersebar jarang di langit malam. Dihitung per-piksel
//                  pada grid (azimut, elevasi) tanpa tekstur.
//  - MoonGlow:     halo lembut kebiruan di sekitar bulan.

float SparkHash(in float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

vec3 SparkPalette(in float h) {
	float a = h * 6.2831853;
	vec3 pastel = vec3(0.70 + 0.30 * cos(a), 0.70 + 0.30 * cos(a + 2.094), 0.70 + 0.30 * cos(a + 4.189));
	return mix(vec3(1.0), pastel, 0.65);
}

vec3 StarSparkles(in vec3 worldDir) {
	float night = 1.0 - smoothstep(-0.25, -0.05, worldSunVector.y);
	if (night < 1e-3 || worldDir.y < 0.02 || worldDir.y > 0.985) return vec3(0.0);

	const float cellSize = 6.2831853 / 140.0;      // 140 kolom -> tanpa sambungan di azimut
	float el = asin(worldDir.y);
	float az = atan(worldDir.z, worldDir.x);
	vec2 g = vec2(az, el) / cellSize;
	vec2 cell = floor(g);
	vec2 f = g - cell;

	float h0 = SparkHash(cell.x * 57.0 + cell.y * 131.0 + 17.0);
	if (h0 > 0.06) return vec3(0.0);

	float h1 = SparkHash(h0 * 913.0 + 1.0);
	float h2 = SparkHash(h0 * 577.0 + 2.0);
	float h3 = SparkHash(h0 * 331.0 + 3.0);

	vec2 jit = vec2(0.30 + 0.40 * h1, 0.30 + 0.40 * h2);
	vec2 d = vec2((f.x - jit.x) * cellSize * cos(el), (f.y - jit.y) * cellSize);

	float twinkle = 0.65 + 0.35 * sin(worldTimeCounter * (1.5 + 2.0 * h3) + h1 * 40.0);
	float size = mix(0.5, 1.0, h2);

	float core = exp(-dot(d, d) / sqr(0.0012 * size));
	float spikes = exp(-abs(d.x) / (0.0007 * size)) * exp(-abs(d.y) / (0.010 * size))
	            + exp(-abs(d.y) / (0.0007 * size)) * exp(-abs(d.x) / (0.010 * size));

	return SparkPalette(h3) * (core * 0.35 + spikes * 0.18) * twinkle * size * night * ANIME_STARS_STRENGTH;
}

vec3 MoonGlow(in vec3 worldDir) {
	vec3 moonDir = -worldSunVector;
	float up = smoothstep(-0.05, 0.15, moonDir.y);
	float night = 1.0 - smoothstep(-0.10, 0.20, worldSunVector.y);
	float cosT = dot(worldDir, moonDir);
	if (up * night < 1e-3 || cosT < 0.8) return vec3(0.0);

	float ang = sqrt(max(2.0 * (1.0 - cosT), 0.0));
	float glow = exp(-ang / 0.05) * 0.5 + exp(-ang / 0.25) * 0.06;
	return vec3(0.75, 0.86, 1.0) * glow * 0.35 * up * night * ANIME_STARS_STRENGTH;
}

// Bima Sakti: pita galaksi biru-violet dengan inti hangat, jalur debu gelap, dan awan nebula pink (gaya panel malam referensi).
float MwHash(in vec3 p) {
	return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

float MwNoise(in vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	float n000 = MwHash(i);
	float n100 = MwHash(i + vec3(1.0, 0.0, 0.0));
	float n010 = MwHash(i + vec3(0.0, 1.0, 0.0));
	float n110 = MwHash(i + vec3(1.0, 1.0, 0.0));
	float n001 = MwHash(i + vec3(0.0, 0.0, 1.0));
	float n101 = MwHash(i + vec3(1.0, 0.0, 1.0));
	float n011 = MwHash(i + vec3(0.0, 1.0, 1.0));
	float n111 = MwHash(i + vec3(1.0, 1.0, 1.0));
	return mix(mix(mix(n000, n100, f.x), mix(n010, n110, f.x), f.y),
	           mix(mix(n001, n101, f.x), mix(n011, n111, f.x), f.y), f.z);
}

float MwFbm(in vec3 p) {
	float a = 0.5, s = 0.0;
	for (int i = 0; i < 4; ++i) {
		s += a * MwNoise(p);
		p = p * 2.07 + vec3(11.3, 7.1, 3.7);
		a *= 0.5;
	}
	return s; // 0 .. ~0.94
}

vec3 MilkyWay(in vec3 worldDir) {
	float night = 1.0 - smoothstep(-0.25, -0.05, worldSunVector.y);
	float up = smoothstep(0.0, 0.14, worldDir.y);
	if (MILKY_WAY < 1e-3 || night * up < 1e-3) return vec3(0.0);

	// bidang galaksi: lingkaran besar yang miring terhadap langit
	const vec3 mwNormal = vec3(0.36, 0.80, 0.48) * 1.0;
	const vec3 mwCenter = vec3(0.82, -0.12, -0.56);   // arah inti (tegak lurus normal, kira-kira)
	float s = dot(worldDir, normalize(mwNormal));
	float band = exp(-s * s / (2.0 * 0.16 * 0.16));
	if (band < 0.01) return vec3(0.0);

	float core = pow(max(dot(worldDir, normalize(mwCenter)), 0.0), 2.5);

	float cloud = MwFbm(worldDir * 7.0);
	float fine = MwFbm(worldDir * 26.0 + 5.0);

	// jalur debu gelap di sepanjang bidang
	float lane = exp(-sqr(s - 0.02 * (cloud - 0.5) * 6.0) / (2.0 * 0.028 * 0.028)) * smoothstep(0.35, 0.75, cloud);

	float density = band * (0.35 + 0.95 * core) * (0.45 + 1.10 * cloud) * (1.0 - 0.70 * lane);
	density *= 0.75 + 0.50 * fine;

	// biru-violet utama, inti hangat, nebula pink
	vec3 col = mix(vec3(0.42, 0.52, 1.00), vec3(0.62, 0.50, 0.95), cloud);
	col = mix(col, vec3(1.00, 0.84, 0.66), core * 0.55);
	col = mix(col, vec3(1.00, 0.52, 0.80), smoothstep(0.55, 0.80, MwFbm(worldDir * 4.0 + 20.0)) * 0.55 * band);

	return col * density * 0.10 * up * night * MILKY_WAY;
}
