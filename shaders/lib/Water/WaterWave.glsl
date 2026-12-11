
#ifndef WATER_WAVE_INCLUDED
#define WATER_WAVE_INCLUDED

float textureSmooth(in vec2 coord) {
	coord += 0.5f;

	vec2 whole = floor(coord);
	vec2 part  = curve(coord - whole);

	coord = whole + part - 0.5f;

	return texture(noisetex, coord * rcp(256.0)).x;
}

// Skala waktu & kualitas bisa dioverride oleh program lain (mis. shadow pass untuk caustics)
#ifndef WATER_TIME_SCALE
	#define WATER_TIME_SCALE 1.0
#endif
#ifndef WATER_HEIGHT_QUALITY
	#define WATER_HEIGHT_QUALITY WATER_QUALITY
#endif

// ---------------------------------------------------------------------------------------------------------------------
// Gelombang laut: jumlah komponen gelombang berarah ("FFT-like" spektrum angin) yang dijumlahkan dalam banyak skala,
// tiap komponen berbentuk Gerstner (puncak runcing, lembah datar). Dihitung analitik: tinggi + gradien + ukuran puncak
// dari satu loop, jadi normal tidak butuh finite difference.
//   - k (bilangan gelombang) naik geometrik dari swell (panjang ~40 blok) sampai riak halus (~0.4 blok)
//   - arah: sebaran sempit di sekitar arah angin untuk swell, melebar untuk riak (directional spreading)
//   - frekuensi: relasi dispersi air dalam + kapiler, dikuantisasi agar periodenya habis membagi 3600 s
//     (frameTimeCounter melilit tiap 3600 s -> tidak ada lompatan fase saat melilit)
//   - amplitudo: spektrum miring ~ k^-0.25 per komponen, dikali bobot skala (swell / menengah / riak)
// ---------------------------------------------------------------------------------------------------------------------
#if WATER_HEIGHT_QUALITY >= 3
	#define WATER_WAVE_COUNT 20
#elif WATER_HEIGHT_QUALITY == 2
	#define WATER_WAVE_COUNT 14
#else
	#define WATER_WAVE_COUNT 8
#endif

// Konteks tubuh air; diatur pemanggil sebelum WaterWaves / GetWavesNormal.
float waterSwell     = 1.0;   // 0 = genangan / kolam / danau tenang, 1 = laut lepas
vec2  waterFlow      = vec2(0.0); // kecepatan aliran permukaan (blok/detik, world xz); sungai dan air mengalir
float waterWindBoost = 1.0;   // >1 saat hujan / badai: gelombang lebih tinggi dan lebih berbusa
float waterPixelSize = 0.0;   // ukuran satu piksel di world (blok); dipakai meredam riak yang lebih halus dari piksel

// Laut dalam = swell penuh; makin dangkal (danau, kolam, dekat pantai) gelombang besar mengecil sampai tenang.
float WaterSwellFromDepth(in float verticalDepth) {
	return smoothstep(4.0, 14.0, verticalDepth);
}

float waterHash(in float n) {
	return fract(sin(n * 127.1 + 311.7) * 43758.5453);
}

// keluaran: x = tinggi, yz = gradien (dh/dx, dh/dz), w = ukuran puncak (untuk whitecap dan subsurface scattering)
vec4 WaterWaves(in vec2 p, in int count) {
	float ratio = exp2(log2(111.0) / float(WATER_WAVE_COUNT - 1));
	float windAngle = radians(float(WATER_WAVE_DIRECTION));
	float omegaScale = 0.6 * WATER_WAVE_SPEED * WATER_TIME_SCALE;

	float height = 0.0, crest = 0.0;
	vec2 gradient = vec2(0.0);
	float k = 0.15;

	for (int i = 0; i < count; ++i, k *= ratio) {
		float fi = float(i);
		float band = fi / float(WATER_WAVE_COUNT - 1);
		float rnd1 = waterHash(fi);
		float rnd2 = waterHash(fi + 17.0);

		float angle = windAngle + (rnd1 * 2.0 - 1.0) * mix(0.35, 2.4, band);
		vec2 dir = vec2(cos(angle), sin(angle));

		float omega = sqrt(9.81 * k * (1.0 + sqr(k * (1.0 / 370.0)))) * omegaScale;
		omega = TAU / 3600.0 * floor(omega * (3600.0 / TAU) + 0.5);

		// bobot skala: swell hanya di laut dalam, gelombang menengah tersisa sedikit di air dangkal, riak selalu ada
		float midEdge = smoothstep(0.6, 1.2, k);
		float swellW  = 1.0 - midEdge;
		float rippleW = smoothstep(2.5, 4.5, k);
		float midW    = midEdge * (1.0 - rippleW);
		float weight  = (swellW * 1.4 * waterSwell + midW * mix(0.25, 1.0, waterSwell)) * WATER_LARGE_WAVES * waterWindBoost
		              + rippleW * mix(0.7, 1.0, waterSwell) * WATER_SMALL_WAVES;

		// redam komponen yang lebih halus dari ~2 piksel (anti-alias, hemat)
		weight *= saturate((1.8 - k * waterPixelSize) * (1.0 / 0.9));
		if (weight < 1e-4) continue;

		float slope = 0.3 * pow(k, -0.25) * weight;
		float a = slope / k;

		float x = k * dot(dir, p - waterFlow * frameTimeCounter) - omega * frameTimeCounter + rnd2 * TAU;
		float sharp = mix(2.4, 1.15, band); // Gerstner: puncak makin runcing untuk gelombang besar
		float u = 0.5 + 0.5 * sin(x) + 1e-4;
		float upm1 = exp2((sharp - 1.0) * log2(u));
		float up = upm1 * u;

		height += a * (2.0 * up - 1.0);
		gradient += dir * (slope * sharp * upm1 * cos(x));
		crest += slope * (swellW + midW) * up * u;
	}

	return vec4(height, gradient, crest);
}

vec4 WaterWaves(in vec2 p) {
	return WaterWaves(p, WATER_WAVE_COUNT);
}

// Hanya komponen besar (murah): dipakai loop parallax yang memanggilnya sampai 60 kali per piksel.
// Dipusatkan di sekitar 1.0 agar perilaku ray-march parallax sama dengan versi sebelumnya.
float WaterHeight(in vec2 p) {
	return 1.0 + 0.15 * WaterWaves(p, min(6, WATER_WAVE_COUNT)).x;
}

vec3 GetWavesNormal(in vec2 position) {
	waterPixelSize = max(length(dFdx(position)), length(dFdy(position)));

	vec4 waves = WaterWaves(position);
	vec2 wavesNormal = -waves.yz * 0.04;

	return normalize(vec3(wavesNormal * WATER_WAVE_HEIGHT, 0.5));
}

// ---------------------------------------------------------------------------------------------------------------------
// Efek permukaan (dipanggil di composite, saat permukaan air terlihat dari atas)
// ---------------------------------------------------------------------------------------------------------------------

// Busa 0..1: whitecap di puncak gelombang (hanya laut berangin) + garis ombak pecah dan busa tepi di pantai.
//   crest         = WaterWaves(p).w
//   verticalDepth = kedalaman air sampai dasar (blok)
float WaterFoam(in vec2 p, in float crest, in float verticalDepth) {
	float t = frameTimeCounter;

	// tekstur gelembung bergerak
	float bubbles = textureSmooth(p * 0.9 + vec2(t * 0.04, -t * 0.03)) * 0.6 + textureSmooth(p * 2.7 - vec2(t * 0.07, t * 0.02)) * 0.4;
	float foamTex = smoothstep(0.35, 0.7, bubbles);

	float foam = 0.0;

	#ifdef WATER_WHITECAPS
		// busa di puncak gelombang yang paling runcing; badai (windBoost) menurunkan ambang
		float threshold = mix(1.1, 0.6, saturate((waterWindBoost - 1.0) * (1.0 / 0.6)));
		float cap = smoothstep(threshold, threshold + 0.4, crest);
		foam += cap * (0.35 + 0.65 * foamTex) * WATER_WHITECAP_AMOUNT;
	#endif

	#ifdef WATER_SHORELINE
		// pantai: ombak mengecil (lihat WaterSwellFromDepth), lalu pecah menjadi pita busa yang bergerak ke darat
		// dan surut, ditambah busa tipis di garis air. Danau tenang hanya mendapat busa tepi tipis.
		float shoreAmount = mix(0.35, 1.0, waterSwell);
		float shoreZone = 1.0 - smoothstep(0.7, 2.8, verticalDepth);
		float surfPhase = verticalDepth * 2.4 - t * 0.9 + bubbles * 1.6;
		float surf = smoothstep(0.55, 0.95, 0.5 + 0.5 * sin(surfPhase));
		surf *= smoothstep(0.03, 0.3, verticalDepth); // pita menipis tepat di garis pantai
		float edge = 1.0 - smoothstep(0.04, 0.55, verticalDepth);
		foam += (shoreZone * surf * 0.85 + edge * (0.35 + 0.65 * foamTex)) * shoreAmount * WATER_SHORE_FOAM;
	#endif

	return saturate(foam);
}

#endif
