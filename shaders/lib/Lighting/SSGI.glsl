// Screen-space GI (1 pantulan), dipakai di world0/composite.fsh.
// Dari tiap piksel opak ditembakkan sinar acak berbobot cosinus ke hemisfer normalnya, dilacak terhadap depth buffer,
// lalu radiansi adegan (colortex4, sudah termasuk cahaya matahari, lampu, dan emisi berwarna) di titik tabrak
// dikumpulkan sebagai cahaya tidak langsung: lampu berwarna menerangi dinding di dekatnya dengan warna sumbernya
// dan permukaan terang ikut memantulkan warna (color bleeding).
// Sinar yang tidak kena apa pun tidak menyumbang apa-apa (cahaya langit sudah dihitung di pencahayaan ambient).
// Metode 0 (default): gather deterministik Steps x Rays sampel per piksel (varians kecil). Metode 1: 1 sinar acak (cara lama), dihaluskan TAA.
// Hanya yang terlihat di layar yang bisa jadi sumber.

#define SSGI_ENABLED // Screen-space GI satu pantulan: lampu dan emisi berwarna menerangi sekitarnya, color bleeding. Berat di HP, matikan kalau FPS turun.
#define SSGI_STRENGTH 0.75 // [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0 3.0]
#define SSGI_RAYS 1 // Jumlah sinar per piksel. [1 2 3 4]
#define SSGI_STEPS 12 // Langkah per sinar. [6 8 10 12 16 20 24 32]
#define SSGI_RANGE 24.0 // Jarak maksimum pelacakan (blok). [8.0 12.0 16.0 24.0 32.0 48.0]
#define SSGI_METHOD 0 // 0 = gather deterministik (noise jauh lebih rendah, sampel = Steps x Rays, maks 32), 1 = ray trace acak 1 pantulan (cara lama, lebih berisik). [0 1]
#define SSGI_GATHER_RADIUS 10.0 // Radius gather (blok), dipakai SSGI_METHOD 0. [4.0 6.0 8.0 10.0 12.0 16.0]

#define SSGI_TAPS min(SSGI_STEPS * SSGI_RAYS, 32)

bool SSGITrace(in vec3 startScreen, in vec3 viewPos, in vec3 viewDir, in float dither, out vec3 hitScreen) {
	hitScreen = vec3(0.0);

	float maxT = SSGI_RANGE;
	if (viewDir.z > 1e-4) maxT = min(maxT, (-near * 1.1 - viewPos.z) / viewDir.z); // jangan lewat near plane
	if (maxT <= 0.05) return false;

	vec3 endScreen = ViewToScreenSpace(viewPos + viewDir * maxT);
	vec3 stepVec = (endScreen - startScreen) / float(SSGI_STEPS);
	vec3 pos = startScreen + stepVec * dither;

	for (int i = 0; i < SSGI_STEPS; ++i) {
		pos += stepVec;
		if (clamp(pos.xy, vec2(0.0), vec2(1.0)) != pos.xy || pos.z <= 0.0 || pos.z >= 1.0) return false;

		float sceneDepth = texelFetch(depthtex1, ivec2(pos.xy * screenSize), 0).x;
		if (sceneDepth < 0.56 || sceneDepth >= 1.0) continue; // tangan dan langit tidak jadi sumber

		if (sceneDepth < pos.z) {
			float linearScene = GetDepthLinear(sceneDepth);
			// tebal permukaan: sinar yang jauh di belakang objek tipis dilewatkan
			if (GetDepthLinear(pos.z) - linearScene < 0.3 + 0.08 * linearScene) {
				hitScreen = pos;
				return true;
			}
		}
	}
	return false;
}

vec3 CalculateSSGIRay(in ivec2 texel, in vec2 screenCoord) {
	float depth = GetDepthSoild(texel);
	// langit, tangan, dan piksel yang tertutup kaca/air tidak diproses
	if (depth >= 1.0 || depth < 0.56 || GetDepth(texel) < depth - 1e-6) return vec3(0.0);

	vec3 viewPos = ScreenToViewSpace(vec3(screenCoord, depth));
	vec3 normal = GetNormals(texel);
	vec3 albedo = SRGBtoLinear(texelFetch(colortex6, texel, 0).rgb);

	// basis ortonormal di sekitar normal (ruang view)
	vec3 upRef = abs(normal.z) < 0.999 ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
	vec3 tangent = normalize(cross(upRef, normal));
	vec3 bitangent = cross(normal, tangent);

	vec3 startScreen = ViewToScreenSpace(viewPos + normal * 0.05);
	float dither = InterleavedGradientNoiseTemporal(gl_FragCoord.xy);

	vec3 gi = vec3(0.0);
	for (int r = 0; r < SSGI_RAYS; ++r) {
		vec2 blue = texelFetch(noisetex, (texel + r * ivec2(37, 17)) & 255, 0).xy;
		vec2 xi = fract(R2(float(frameCounter * SSGI_RAYS + r)) + blue);

		float phi = 6.28318530718 * xi.x;
		float sinTheta = sqrt(xi.y);
		float cosTheta = sqrt(1.0 - xi.y);
		vec3 dir = normalize(tangent * (cos(phi) * sinTheta) + bitangent * (sin(phi) * sinTheta) + normal * cosTheta);

		vec3 hit;
		if (SSGITrace(startScreen, viewPos, dir, fract(dither + float(r) * 0.381966), hit)) {
			vec3 radiance = texelFetch(colortex4, ivec2(hit.xy * screenSize), 0).rgb;

			// sumber sangat terang (emisi, kilap matahari) dilunakkan supaya tidak jadi bintik
			radiance /= 1.0 + 0.03 * GetLuminance(radiance);

			// memudar mendekati jarak maksimum
			float dist = distance(ScreenToViewSpace(hit), viewPos);
			radiance *= 1.0 - smoothstep(0.5 * SSGI_RANGE, SSGI_RANGE, dist);

			gi += radiance;
		}
	}

	return albedo * gi * (SSGI_STRENGTH / float(SSGI_RAYS));
}

// Gather deterministik (gaya SSDO / radiosity layar). Tiap piksel mengambil SSGI_TAPS sampel tetap berpola spiral di sekitarnya
// (diputar per piksel dengan blue noise), lalu menjumlahkan radiansi tetangga yang menghadap permukaan ini.
// Berbeda dari ray trace 1 sinar acak, semua sampel berkontribusi tiap frame -> varians jauh lebih kecil, sisa noise berfrekuensi
// tinggi dan mudah dihaluskan TAA.
vec3 CalculateSSGIGather(in ivec2 texel, in vec2 screenCoord) {
	float depth = GetDepthSoild(texel);
	if (depth >= 1.0 || depth < 0.56 || GetDepth(texel) < depth - 1e-6) return vec3(0.0);

	vec3 viewPos = ScreenToViewSpace(vec3(screenCoord, depth));
	vec3 normal = GetNormals(texel);
	vec3 albedo = SRGBtoLinear(texelFetch(colortex6, texel, 0).rgb);

	float distZ = max(-viewPos.z, 0.5);
	float pxPerBlock = gbufferProjection[1][1] * 0.5 * screenSize.y / distZ;
	float radiusPx = clamp(SSGI_GATHER_RADIUS * pxPerBlock, 5.0, 0.22 * screenSize.y);
	const float radiusSq = SSGI_GATHER_RADIUS * SSGI_GATHER_RADIUS;

	float rot = 6.28318530718 * fract(texelFetch(noisetex, texel & 255, 0).x + float(frameCounter) * 0.61803398875);

	vec3 gi = vec3(0.0);
	const float invTaps = 1.0 / float(SSGI_TAPS);

	for (int i = 0; i < SSGI_TAPS; ++i) {
		float fi = (float(i) + 0.5) * invTaps;
		float angle = rot + float(i) * 2.39996323;
		ivec2 sTexel = texel + ivec2(round(vec2(cos(angle), sin(angle)) * (radiusPx * sqrt(fi))));
		if (clamp(sTexel, ivec2(0), ivec2(screenSize) - 1) != sTexel) continue;

		float sDepth = texelFetch(depthtex1, sTexel, 0).x;
		if (sDepth < 0.56 || sDepth >= 1.0) continue; // tangan dan langit tidak jadi sumber

		vec3 d = ScreenToViewSpace(vec3((vec2(sTexel) + 0.5) * screenPixelSize, sDepth)) - viewPos;
		float distSq = dot(d, d);
		if (distSq < 1e-4 || distSq > radiusSq) continue;

		vec3 dir = d * inversesqrt(distSq);
		float cosR = dot(normal, dir);
		if (cosR <= 0.02) continue; // sampel di bawah bidang permukaan

		float cosE = dot(GetNormals(sTexel), -dir);
		if (cosE <= 0.0) continue; // sampel membelakangi kita

		vec3 radiance = texelFetch(colortex4, sTexel, 0).rgb;
		// sumber sangat terang (emisi, kilap matahari) dilunakkan supaya tidak jadi bintik
		radiance /= 1.0 + 0.03 * GetLuminance(radiance);

		float falloff = 1.0 / (1.0 + 16.0 * distSq / radiusSq);
		gi += radiance * (cosR * (0.35 + 0.65 * cosE) * falloff);
	}

	// 3.0 = penyetara kecerahan dengan estimator ray lama (rata-rata radiansi tabrakan)
	return albedo * gi * (invTaps * 3.0 * SSGI_STRENGTH);
}

vec3 CalculateSSGI(in ivec2 texel, in vec2 screenCoord) {
	#if SSGI_METHOD == 1
		return CalculateSSGIRay(texel, screenCoord);
	#else
		return CalculateSSGIGather(texel, screenCoord);
	#endif
}
