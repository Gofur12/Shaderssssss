// Kilau bintang matahari saat senja (gaya ilustrasi Your Name):
// duri vertikal & horizontal yang panjang dan tipis, bintang 8 ujung pendek,
// dan glow lembut di pusat. Hanya muncul saat matahari dekat horizon,
// ikut diredam transmittance atmosfer dan awan karena ditambahkan ke pass sun/moon.

vec3 SunStarburst(in vec3 worldDir) {
	float sunY = worldSunVector.y;
	float tw = exp(-sqr((sunY - 0.02) / 0.16)) * SUN_STARBURST_STRENGTH;
	float cosT = dot(worldDir, worldSunVector);
	if (tw < 1e-3 || cosT < 0.85) return vec3(0.0);

	vec3 axisH = normalize(vec3(-worldSunVector.z, 0.0, worldSunVector.x) + vec3(1e-5, 0.0, 0.0));
	vec3 axisV = cross(axisH, worldSunVector);
	vec3 q = worldDir - worldSunVector * cosT;
	float x = dot(q, axisH);
	float y = dot(q, axisV);
	float r = sqrt(x * x + y * y) + 1e-5;

	float spikeV = exp(-abs(x) / 0.0025) * exp(-abs(y) / 0.14);
	float spikeH = exp(-abs(y) / 0.0025) * exp(-abs(x) / 0.22);
	float rays = pow(abs(cos(atan(y, x) * 4.0)), 30.0) * exp(-r / 0.045);
	float core = exp(-r / 0.012) * 0.8;
	float fine = pow(abs(cos(atan(y, x) * 8.0)), 60.0) * exp(-r / 0.10);

	float shape = (spikeV * 0.6 + spikeH * 0.8 + rays * 0.7 + fine * 0.45 + core) * (1.0 - smoothstep(0.20, 0.30, r));
	return vec3(1.00, 0.92, 0.78) * shape * 4.0 * tw;
}
