// Meteor / Komet procedural bergaya "Kimi no Na wa" (Tiamat) -- v4
//
// v4: dikalibrasi ulang setelah dicoba di game -- garis jauh lebih tipis & redup (tidak lagi
// jenuh jadi "laser" putih), glow sempit & halus tanpa tepi keras, tanpa percikan merah.
//
//  - komet utama: inti tipis, ekor MELENGKUNG dengan glow biru, untaian garis putus-putus
//    dan "manik" cahaya di sepanjang ekor, kepala berglow biru,
//  - satu pecahan pink/magenta,
//  - hujan garis tipis biru-putih yang melengkung,
//  - debu bintang warna-warni yang berkelip di sekitar ekor.
//
// Murni matematika (tanpa tekstur), world-space, tertutup awan/terrain.

float MeteorHash(in float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

vec3 MeteorDirection(in float azimuth, in float elevation) {
	float c = cos(elevation);
	return vec3(c * cos(azimuth), sin(elevation), c * sin(azimuth));
}

vec3 MeteorPalette(in float h) {
	float a = h * 6.2831853;
	return vec3(0.70 + 0.30 * cos(a), 0.70 + 0.30 * cos(a + 2.094), 0.70 + 0.30 * cos(a + 4.189));
}

// debu bintang warna-warni di sekitar ekor
vec3 MeteorDust(in vec3 worldDir, in vec3 center, in float dayIndex) {
	vec3 d = worldDir - center;
	float area = 1.0 - smoothstep(0.20, 0.70, sqrt(dot(d, d)));
	if (area < 0.02) return vec3(0.0);

	vec3 p = worldDir * 70.0;
	vec3 cell = floor(p);
	vec3 f = p - cell;
	float h0 = MeteorHash(dot(cell, vec3(7.13, 13.77, 29.31)) + dayIndex * 0.37);
	if (h0 > 0.14) return vec3(0.0);

	vec3 j = vec3(MeteorHash(h0 * 91.7 + 1.0), MeteorHash(h0 * 57.3 + 2.0), MeteorHash(h0 * 33.1 + 3.0));
	vec3 df = f - j;
	float tw = 0.55 + 0.45 * sin(worldTimeCounter * 4.0 + h0 * 400.0);
	return MeteorPalette(fract(h0 * 17.0)) * exp(-dot(df, df) / sqr(0.09)) * tw * 0.50 * area;
}

// kekuatan kejadian meteor saat ini (0..1); 0 jika tidak ada / siang
float MeteorEventAmount() {
	float nightFade = smoothstep(0.02, 0.22, -worldSunVector.y);
	if (nightFade < 1e-3) return 0.0;

	const float dayLength = 1200.0;
	float dayIndex = floor(worldTimeCounter / dayLength);
	float u = (worldTimeCounter - dayIndex * dayLength - float(METEOR_START_TIME)) / float(METEOR_DURATION);
	if (u < 0.0 || u > 1.0) return 0.0;
	if (MeteorHash(dayIndex + 0.5) > METEOR_FREQUENCY) return 0.0;

	return smoothstep(0.0, 0.07, u) * (1.0 - smoothstep(0.78, 1.0, u)) * nightFade;
}

// xyz = arah kepala komet utama, w = kekuatan kejadian (0 jika tidak tampil)
vec4 MeteorHead() {
	float amt = MeteorEventAmount();
	if (amt < 1e-3) return vec4(0.0, 1.0, 0.0, 0.0);

	const float dayLength = 1200.0;
	float dayIndex = floor(worldTimeCounter / dayLength);
	float u = (worldTimeCounter - dayIndex * dayLength - float(METEOR_START_TIME)) / float(METEOR_DURATION);

	float az0 = MeteorHash(dayIndex * 1.7 + 3.1) * 6.2831853;
	float dir = MeteorHash(dayIndex * 2.3 + 7.7) > 0.5 ? 1.0 : -1.0;
	float az1 = az0 + dir * (0.50 + 0.25 * MeteorHash(dayIndex * 3.9 + 1.3));
	float el0 = 1.02 + 0.15 * MeteorHash(dayIndex * 5.1 + 2.2);
	float el1 = 0.22 + 0.10 * MeteorHash(dayIndex * 4.4 + 9.9);

	vec3 pStart = MeteorDirection(az0, el0);
	vec3 pEnd   = MeteorDirection(az1, el1);
	return vec4(normalize(pStart + (pEnd - pStart) * u), amt);
}

vec3 RenderMeteors(in vec3 worldDir) {
	// ---- hanya malam hari, hanya langit di atas horizon ----
	float nightFade = smoothstep(0.02, 0.22, -worldSunVector.y);
	if (nightFade < 1e-3 || worldDir.y < -0.03) return vec3(0.0);

	// ---- jadwal: satu kali per malam (waktu dunia, 1 hari = 1200 detik) ----
	const float dayLength = 1200.0;
	float dayIndex = floor(worldTimeCounter / dayLength);
	float tDay = worldTimeCounter - dayIndex * dayLength;
	float u = (tDay - float(METEOR_START_TIME)) / float(METEOR_DURATION);
	if (u < 0.0 || u > 1.0) return vec3(0.0);
	if (MeteorHash(dayIndex + 0.5) > METEOR_FREQUENCY) return vec3(0.0);

	// ---- lintasan komet utama (acak tiap malam) ----
	float az0 = MeteorHash(dayIndex * 1.7 + 3.1) * 6.2831853;
	float dir = MeteorHash(dayIndex * 2.3 + 7.7) > 0.5 ? 1.0 : -1.0;
	float az1 = az0 + dir * (0.50 + 0.25 * MeteorHash(dayIndex * 3.9 + 1.3));
	float el0 = 1.02 + 0.15 * MeteorHash(dayIndex * 5.1 + 2.2);
	float el1 = 0.22 + 0.10 * MeteorHash(dayIndex * 4.4 + 9.9);

	vec3 pStart = MeteorDirection(az0, el0);
	vec3 pEnd   = MeteorDirection(az1, el1);
	vec3 travel = pEnd - pStart;

	vec3 head = normalize(pStart + travel * u);
	vec3 vdir = normalize(travel - head * dot(travel, head));
	vec3 side0 = cross(head, vdir);

	// ---- momen pecah: satu komet -> hujan garis cahaya ----
	const float splitU = 0.30;
	float sp = max(u - splitU, 0.0);
	float spread = pow(sp, 0.7);
	float flare = 1.0 + 0.4 * exp(-sqr((u - splitU) / 0.025));
	float life = smoothstep(0.0, 0.07, u) * (1.0 - smoothstep(0.78, 1.0, u));
	float scale = float(METEOR_TAIL_LENGTH) * 2.0;     // 0.5 -> 1.0

	const vec3 cWhite    = vec3(0.90, 0.97, 1.00);
	const vec3 cCyan     = vec3(0.45, 0.80, 1.00);
	const vec3 cBlue     = vec3(0.22, 0.42, 1.00);
	const vec3 cDeepBlue = vec3(0.12, 0.22, 0.95);
	const vec3 cHeadBlue = vec3(0.35, 0.45, 1.00);
	const vec3 cViolet   = vec3(0.55, 0.30, 0.98);
	const vec3 cMagent   = vec3(0.95, 0.35, 0.80);
	const vec3 cPinkW    = vec3(1.00, 0.76, 0.92);

	vec3 result = vec3(0.0);

	for (int k = 0; k < METEOR_FRAGMENTS; ++k) {
		float fk = float(k);
		float h1 = MeteorHash(dayIndex * 13.0 + fk * 7.13 + 1.0);
		float h2 = MeteorHash(dayIndex * 17.0 + fk * 3.71 + 5.0);
		float h3 = MeteorHash(dayIndex * 19.0 + fk * 5.37 + 11.0);
		bool isMain = (k == 0);
		bool isPink = (k == 1);
		bool isBig = isMain || isPink;

		// pecahan lain baru muncul bertahap setelah momen pecah
		float vis = isMain ? 1.0 : smoothstep(0.0, 0.04, sp - h3 * 0.10);
		if (vis < 1e-3) continue;

		float lateral = isMain ? 0.0 : (isPink ? 0.10 : (h2 * 2.0 - 1.0));
		float along   = isMain ? 0.0 : (isPink ? -0.12 : (h1 * 2.0 - 1.0));
		vec3 pk = normalize(head + side0 * (1.15 * spread * lateral) + vdir * (0.65 * spread * along));

		float cosd = dot(worldDir, pk);
		if (cosd < 0.3) continue;

		vec3 vk = normalize(vdir - pk * dot(vdir, pk));
		vec3 sk = cross(pk, vk);
		vec3 q = worldDir - pk * cosd;
		float x = dot(q, vk);
		float y = dot(q, sk);

		float tailLen = (isMain ? 0.46 : (isPink ? 0.22 : mix(0.14, 0.40, h1))) * scale;
		float s = -x;                                   // jarak di belakang kepala
		float mass = isBig ? 1.0 : mix(0.55, 1.0, h3);
		float strength = mass * vis;

		vec3 col = vec3(0.0);

		// ---- kepala: titik kecil, glow sempit yang memudar halus ----
		float r2 = x * x + y * y;
		if (r2 < 0.0036) {
			float rr = sqrt(r2);
			float cut = 1.0 - smoothstep(0.02, 0.06, rr);
			float core = exp(-r2 / sqr(isMain ? 0.0015 : 0.0012)) * (isMain ? 3.0 : 2.2);
			col += cWhite * core * flare;
			if (isMain) {
				col += cHeadBlue * exp(-rr / 0.010) * 0.35 * cut * flare;
			} else if (isPink) {
				col += cMagent * exp(-rr / 0.007) * 0.25 * cut;
			} else {
				col += cCyan * exp(-rr / 0.005) * 0.14 * cut;
			}
		}

		// ---- ekor (melengkung) ----
		float slope = (h3 - 0.5) * 0.10;
		float curv = isMain ? 0.55 : (isPink ? 0.25 : (h2 - 0.5) * 0.9);
		float yc = y + slope * s + curv * s * s;
		if (s > (isMain ? -0.08 : -0.003) && s < tailLen && abs(yc) < 0.15) {
			float t = saturate(s / tailLen);
			float fadeG = pow(1.0 - t, 1.6);
			float fade = pow(1.0 - t, 1.2) * smoothstep(-0.002, 0.010, s);
			float sn = min(s, 0.0);
			float yc2 = yc * yc + sn * sn;
			float window = 1.0 - smoothstep(0.08, 0.15, abs(yc));      // tepi halus, tanpa potongan keras

			float w = (isMain ? 0.0015 : (isPink ? 0.0022 : 0.0010)) + s * (isMain ? 0.0045 : (isPink ? 0.004 : 0.0022));
			if (isPink) w *= 1.0 + 0.18 * sin(s * 90.0 + h2 * 6.2831);
			float line = exp(-0.5 * yc * yc / (w * w));
			float shimmer = 1.0 + 0.08 * sin(s * 150.0 + h2 * 6.2831 - u * 30.0);

			vec3 tailCol = vec3(0.0);
			vec3 tailGlow = vec3(0.0);

			if (isMain) {
				vec3 lineCol = mix(cWhite, cCyan, smoothstep(0.0, 0.40, t));
				float gw = w * 5.0;
				float g0 = exp(-0.5 * yc2 / (gw * gw));
				float gM = exp(-0.5 * (sqr(yc - 0.8 * gw) + sn * sn) / (gw * gw));
				float gC = exp(-0.5 * (sqr(yc + 0.8 * gw) + sn * sn) / (gw * gw));
				float gx = w * 14.0;
				float gHalo = exp(-0.5 * yc2 / (gx * gx));

				tailCol = lineCol * line * shimmer * 0.9;
				tailGlow = cBlue * g0 * 0.25
				         + mix(cViolet, cMagent, t) * gM * 0.10 * smoothstep(0.2, 0.8, t)
				         + cCyan * gC * 0.10
				         + cDeepBlue * gHalo * 0.07;

				// untaian garis putus-putus di kedua sisi
				for (int j = 0; j < 2; ++j) {
					float sj = j == 0 ? -1.0 : 1.0;
					float yo = yc - sj * (0.008 + s * 0.030);
					float dash = smoothstep(0.35, 0.65, 0.5 + 0.5 * sin(s * 230.0 + sj * 2.0 + h2 * 6.2831));
					tailCol += cCyan * exp(-0.5 * yo * yo / sqr(0.0007)) * dash * 0.30;
				}

				// manik cahaya memanjang di sepanjang ekor
				float cellId = floor(s / 0.05);
				float hc = MeteorHash(cellId * 3.17 + dayIndex * 0.11 + 0.3);
				if (hc > 0.45) {
					float cs = s - (cellId + 0.5) * 0.05;
					float dy = yc - (MeteorHash(hc * 71.3) - 0.5) * 0.012;
					tailCol += cWhite * exp(-0.5 * (cs * cs / sqr(0.0035) + dy * dy / sqr(0.0009))) * 0.9;
				}
			} else if (isPink) {
				vec3 lineCol = mix(cPinkW, cMagent, smoothstep(0.0, 0.7, t));
				float gw = w * 4.0;
				float g0 = exp(-0.5 * yc * yc / (gw * gw));
				tailCol = lineCol * line * shimmer * 0.75;
				tailGlow = cMagent * g0 * 0.14;
			} else {
				vec3 lineCol = mix(cWhite, cCyan, smoothstep(0.0, 0.40, t));
				vec3 glowCol = mix(cBlue, cViolet, smoothstep(0.1, 0.9, t));
				float gw = w * 4.0;
				float glow = exp(-0.5 * yc * yc / (gw * gw));
				tailCol = lineCol * line * shimmer * 0.70;
				tailGlow = glowCol * glow * 0.08;
			}

			col += (tailCol * fade + tailGlow * fadeG) * window;
		}

		result += col * strength;
	}

	// ---- debu bintang berkelip di sekitar ekor komet utama ----
	result += MeteorDust(worldDir, normalize(head - vdir * 0.25), dayIndex);

	return min(result * life * nightFade * METEOR_BRIGHTNESS, vec3(6.0));
}
