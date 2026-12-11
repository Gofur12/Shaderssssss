// ============================================================
// SUMBER : shaders/Lib/Utilities.glsl
// ISI    : Konstanta & fungsi kecil yang dipakai kode awan: saturate, curve, fsqrt, remapSaturate, RaySphereIntersection, MiePhaseFunction
// Potongan kode (bukan file utuh). Nomor baris = baris asli.
// ============================================================

// ---------- baris 8-14 ----------
#define PI           3.14159265359
#define hPI          1.57079632679
#define TAU          6.28318530718
#define rPI          0.31830988618
#define goldenRatio  1.61803398875
#define plasticRatio 1.32471795724
#define goldenAngle  2.39996322973

// ---------- baris 24-28 ----------
#define saturate(x)                     clamp(x, 0.0, 1.0)
#define curve(x)                        x * x * (3.0 - 2.0 * x)
#define Luminance(c)                    dot(c, vec3(0.2125, 0.7154, 0.0721))
#define fsign(x)                        uintBitsToFloat((floatBitsToUint(x) & 0x80000000u) | 0x3f800000u)
#define fsqrt(x)                        intBitsToFloat(0x1fbd1df5 + (floatBitsToInt(x) >> 1))

// ---------- baris 39-41 ----------
float remapSaturate(float x, float e0, float e1){
	return saturate((x - e0) / (e1 - e0));
}

// ---------- baris 249-273 ----------
vec2 RaySphereIntersection(vec3 ori, vec3 dir, float radius){
	float b = dot(ori, dir);
	float c = -radius * radius + dot(ori, ori);
	float d = b * b - c;

	vec2 intersection = vec2(1e10, -1e10);

	if (d >= 0.0){
		d = sqrt(d);
		intersection = vec2(-b - d, -b + d);
	}

	return intersection;
}


float RayleighPhaseFunction(float nu) {
	return 0.059683104 * (nu * nu + 1.0);
}

float MiePhaseFunction(float g, float nu) {
	float gg = g * g;
	float k = 0.1193662 * (1.0 - gg) / (2.0 + gg);
	return k * (1.0 + nu * nu) * pow(1.0 + gg - 2.0 * g * nu, -1.5);
}
