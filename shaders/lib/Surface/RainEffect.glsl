
vec2 GetRainAnimationTex(in sampler2D tex, in vec2 pos) {
	pos *= 0.6;
	pos.x = (pos.x + floor(fract(frameTimeCounter) * 64.0)) * rcp(64.0);

	vec2 normal = texture(tex, pos).rg * 2.0 - 1.0;
	return normal;
}

vec2 GetRainNormal(in vec3 position) {
	vec2 normal = GetRainAnimationTex(colortex7, position.xz);

	float lod = dot(abs(fwidth(position)), vec3(5.0));
	normal /= 1.0 + lod;

	return normal * 0.75;
}

float GetRainWetness(in vec2 position) {
	//vec3 p = position * vec3(0.7f, 0.2f, 0.7f);
	position -= frameTimeCounter * vec2(0.01, 0.006);
	position *= 0.01;

	//float n = Get3DNoise(p).y;
	//n += Get3DNoise(p * 0.5f).x * 2.0;
	//n += Get3DNoise(p * 0.25f).x * 4.0;
	float n = texture(noisetex, position).z;
	n += texture(noisetex, position * 0.6).x * 2.0;
	n += texture(noisetex, position * 0.2).y * 3.0;

	return saturate(n * 0.18) * wetnessCustom;
}

#define PUDDLE_CRACKS 1.0 // Genangan terkumpul di celah/nat/retakan tekstur (bagian gelap tekstur dianggap cekungan). [0.0 0.5 1.0 1.5 2.0]
#define WALL_STREAKS 1.0 // Alur air yang mengalir turun di dinding saat hujan. [0.0 0.5 1.0 1.5 2.0]

// Permukaan basah yang lebih realistis (dipakai Terrain.frag dan Block.frag).
//  damp    : lapisan air tipis di semua permukaan yang kena hujan -> lebih gelap dan lebih jenuh (albedo^k, bukan dipucatkan),
//            lebih licin, detail normal map meredup karena air mengisi relief mikro.
//  puddle  : genangan di permukaan datar -> air lebih dalam: lebih gelap lagi, hampir cermin, normal rata + riak hujan.
//            Menggenang dulu di bagian gelap tekstur (celah, nat, retakan) yang berperan sebagai cekungan.
//  streak  : alur air mengalir turun di dinding (bergerak ke bawah seiring waktu).
//  foliage : daun/tanaman basah merata dan berkilau lilin (tanpa genangan).
//  dryPhase / sunDir : pengeringan bertahap setelah hujan reda (GRADUAL_DRYING). Tiap piksel punya ambang kering:
//            permukaan terbuka dan menghadap matahari kering duluan, yang teduh menyusul, genangan paling lama.
void ApplyRainWetness(inout vec3 albedo, inout vec3 normalData, inout vec4 specularData, in vec3 minecraftPos, in vec3 worldNormal, in float skylight, in float dither, in float foliage, in float dryPhase, in vec3 sunDir) {
	float topness = remap(0.5, 0.9, worldNormal.y);
	float expose = saturate(skylight * 10.0 - 9.0);

	// relief palsu dari kecerahan tekstur: gelap = cekungan tempat air menggenang
	float lum = dot(albedo, vec3(0.299, 0.587, 0.114));
	float crack = (0.5 - lum) * 0.3 * PUDDLE_CRACKS;

	float rainField = GetRainWetness(minecraftPos.xz - minecraftPos.y);
	float noise = max(rainField + crack * wetnessCustom, 0.0) * topness * expose * PUDDLE_COVERAGE;
	float puddle = smoothstep(0.50, 0.66, noise) * smoothstep(0.30, 0.70, wetnessCustom) * oneMinus(foliage);

	// alur air di dinding: noise memanjang vertikal yang bergeser ke bawah
	float wall = oneMinus(remap(0.2, 0.6, worldNormal.y)) * smoothstep(-0.4, -0.1, worldNormal.y);
	float streakU = (minecraftPos.x + minecraftPos.z) * (1.7 / 256.0);
	float streakV = (minecraftPos.y * 0.08 + frameTimeCounter * 0.5) * (1.0 / 256.0);
	float streak = texture(noisetex, vec2(streakU, streakV)).x * 0.65
	             + texture(noisetex, vec2(streakU * 1.8 + 0.37, streakV * 1.9 + 0.11 + frameTimeCounter * (0.3 / 256.0))).x * 0.35;
	float wallWet = smoothstep(0.52, 0.75, streak) * wall * expose * smoothstep(0.10, 0.50, wetnessCustom) * WALL_STREAKS;

	// --- Mirror Ground: genangan 'penuh' yang selalu aktif (tidak ikut mengering) ---
	float mirror = 0.0;
	#ifdef MIRROR_GROUND
		mirror = topness * expose * oneMinus(foliage);
		if (MIRROR_GROUND_AMOUNT < 0.999) { // bercak genangan (konstanta: dibuang compiler kalau 1.0)
			float patchN = texture(noisetex, minecraftPos.xz * 0.012).z * 0.5 + texture(noisetex, minecraftPos.xz * 0.031 + 0.37).x * 0.5;
			mirror *= smoothstep(1.0 - MIRROR_GROUND_AMOUNT * 0.75, 1.0 - MIRROR_GROUND_AMOUNT * 0.75 + 0.12, patchN * 1.25);
		}
	#endif

	float leafWet = smoothstep(0.04, 0.40, wetnessCustom) * expose;

	float damp = smoothstep(0.04, 0.40, wetnessCustom) * expose * mix(0.55, 1.0, topness) * 0.85;
	damp = max(damp, smoothstep(0.28, 0.54, noise)); // tepi genangan lembap
	damp = max(damp, wallWet);
	damp = max(damp, puddle);
	damp = mix(damp, leafWet * 0.9, foliage); // daun basah merata

	#ifdef GRADUAL_DRYING
		// ambang kering per piksel (tinggi = kering lebih dulu); hanya berlaku setelah hujan reda (dryPhase > 0)
		float sunFacing = saturate(dot(worldNormal, sunDir));
		float dryTend = saturate(0.3 + 0.7 * sunFacing) * mix(0.5, 1.0, skylight);
		float rainFieldN = rainField / max(wetnessCustom, 1e-3);
		float thr = (0.10 + 0.60 * dryTend + 0.12 * (rainFieldN - 0.5)) * saturate(dryPhase * 4.0);
		puddle *= smoothstep(thr * 0.45 - 0.08, thr * 0.45 + 0.08, wetnessCustom); // genangan paling lama
		damp = max(damp * smoothstep(thr - 0.08, thr + 0.08, wetnessCustom), puddle);
	#endif

	float dampDark = damp, puddleDark = puddle;
	#ifdef MIRROR_GROUND
		dampDark = max(dampDark, mirror * MIRROR_GROUND_DARKEN);
		puddleDark = max(puddleDark, mirror * MIRROR_GROUND_DARKEN);
		damp = max(damp, mirror);
		puddle = max(puddle, mirror);
	#endif

	#ifdef POROSITY
		float porosity = specularData.b > 64.5 / 255.0 ? 0.0 : remap(specularData.b, 0.0, 64.0 / 255.0) * 0.7;
	#else
		float porosity = mix(0.55, 0.35, foliage);
	#endif

	// batu/tanah/kayu basah: albedo^k (lebih gelap dan lebih jenuh); genangan menambah kedalaman air
	float k = 1.0 + (0.8 * porosity * dampDark + 0.7 * puddleDark) * WET_DARKENING;
	albedo = pow(max(albedo, vec3(1e-4)), vec3(k));

	#ifdef FORCE_WET_EFFECT
		specularData.r = max(specularData.r, mix(specularData.r, mix(0.85, 0.6, foliage), damp * 0.8));
		specularData.r = mix(specularData.r, 1.0, puddle);
		specularData.g = max(specularData.g, mix(0.04, 0.02, puddle) * damp);
		specularData.rg += (dither - 0.5) * rcp(255.0);
	#endif

	#ifdef MIRROR_GROUND
		// cermin dari Mirror Ground selalu licin sempurna dengan F0 yang bisa diatur (rain/puddle air biasa F0 ~0.02)
		specularData.r = mix(specularData.r, 1.0, mirror);
		specularData.g = max(specularData.g, mirror * MIRROR_GROUND_STRENGTH);
	#endif

	vec3 flatNormal = vec3(0.0, 0.0, 1.0);
	#ifdef RAIN_SPLASH_EFFECT
		flatNormal.xy = GetRainNormal(minecraftPos) * 0.8;
		#ifdef MIRROR_GROUND
			flatNormal.xy *= saturate(wetnessCustom * 4.0); // tanpa hujan: cermin tenang, tanpa riak
		#endif
	#endif
	normalData = mix(normalData, flatNormal, puddle);
	normalData = mix(normalData, vec3(0.0, 0.0, 1.0), damp * 0.3 * oneMinus(puddle) * oneMinus(foliage));
}
