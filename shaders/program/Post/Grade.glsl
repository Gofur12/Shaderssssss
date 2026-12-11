
#include "/lib/Head/Common.inc"
#include "/lib/Head/Uniforms.inc"

//--// Internal Settings //---------------------------------------------------//

/*
	const int 	colortex0Format 			= RGBA16F;
	const int 	colortex1Format 			= RGBA16F;
	const int 	colortex2Format 			= RGBA16F;
	const int 	colortex3Format 			= RGBA16;
	const int 	colortex4Format 			= R11F_G11F_B10F;
	const int 	colortex5Format 			= RGBA16F;
	const int 	colortex6Format 			= RGB8;
	const int 	colortex7Format 			= RGB8;

	const bool	colortex0Clear				= false;
	const bool	colortex1Clear				= false;
	const bool	colortex2Clear				= false;
	const bool	colortex4Clear				= false;
	const bool  colortex5Clear				= false;
	const bool 	colortex7Clear				= true;


	const float shadowIntervalSize 			= 2.0;
	const float ambientOcclusionLevel 		= 0.05f;
	const float	sunPathRotation				= -35.0; // [-90.0 -89.0 -88.0 -87.0 -86.0 -85.0 -84.0 -83.0 -82.0 -81.0 -80.0 -79.0 -78.0 -77.0 -76.0 -75.0 -74.0 -73.0 -72.0 -71.0 -70.0 -69.0 -68.0 -67.0 -66.0 -65.0 -64.0 -63.0 -62.0 -61.0 -60.0 -59.0 -58.0 -57.0 -56.0 -55.0 -54.0 -53.0 -52.0 -51.0 -50.0 -49.0 -48.0 -47.0 -46.0 -45.0 -44.0 -43.0 -42.0 -41.0 -40.0 -39.0 -38.0 -37.0 -36.0 -35.0 -34.0 -33.0 -32.0 -31.0 -30.0 -29.0 -28.0 -27.0 -26.0 -25.0 -24.0 -23.0 -22.0 -21.0 -20.0 -19.0 -18.0 -17.0 -16.0 -15.0 -14.0 -13.0 -12.0 -11.0 -10.0 -9.0 -8.0 -7.0 -6.0 -5.0 -4.0 -3.0 -2.0 -1.0 0.0 1.0 2.0 3.0 4.0 5.0 6.0 7.0 8.0 9.0 10.0 11.0 12.0 13.0 14.0 15.0 16.0 17.0 18.0 19.0 20.0 21.0 22.0 23.0 24.0 25.0 26.0 27.0 28.0 29.0 30.0 31.0 32.0 33.0 34.0 35.0 36.0 37.0 38.0 39.0 40.0 41.0 42.0 43.0 44.0 45.0 46.0 47.0 48.0 49.0 50.0 51.0 52.0 53.0 54.0 55.0 56.0 57.0 58.0 59.0 60.0 61.0 62.0 63.0 64.0 65.0 66.0 67.0 68.0 69.0 70.0 71.0 72.0 73.0 74.0 75.0 76.0 77.0 78.0 79.0 80.0 81.0 82.0 83.0 84.0 85.0 86.0 87.0 88.0 89.0 90.0]
	const float eyeBrightnessHalflife 		= 10.0;

	const float wetnessHalflife				= 180.0;
	const float drynessHalflife				= 60.0;

	const bool 	shadowHardwareFiltering1 	= true;
*/

#ifdef PARALLAX
/*
	const int 	colortex7Format 			= RGBA8;
*/
#endif

//----------------------------------------------------------------------------//

//#define PURKINJE_SHIFT

#if !defined IS_OVERWORLD
	#undef PURKINJE_SHIFT
#endif

#define TONEMAP AcademyCustom // [AcademyCustom AcademyFit AgX_Minimal AgX_Full]

//#define CINEMATIC_EFFECT

//#define COLOR_GRADING
#define BRIGHTNESS 		1.0  // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0 2.5 3.0]
#define GAMMA 			1.0  // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0 2.5 3.0]
#define CONTRAST		1.0  // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0 2.5 3.0]
#define SATURATION 		1.0  // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0 2.5 3.0]
#define WHITE_BALANCE	6500 // [2500 3000 3500 4000 4100 4200 4300 4400 4500 4600 4700 4800 4900 5000 5100 5200 5300 5400 5500 5600 5700 5800 5900 6000 6100 6200 6300 6400 6500 6600 6700 6800 6900 7000 7100 7200 7300 7400 7500 7600 7700 7800 7900 8000 8100 8200 8300 8400 8500 8600 8700 8800 8900 9000 9100 9200 9300 9400 9500 9600 9700 9800 9900 10000 10100 10200 10300 10400 10500 10600 10700 10800 10900 11000 11100 11200 11300 11400 11500 11600 11700 11800 11900 12000]
#define YOURNAME_GRADE
#define YOURNAME_GRADE_STRENGTH 1.0 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]

//#define VIGNETTE_ENABLED
#define VIGNETTE_STRENGTH 1.0 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0 2.5 3.0 3.5 4.0 5.0]

//#define DEBUG_COUNTER

//----------------------------------------------------------------------------//


out vec3 sceneColor;

/* DRAWBUFFERS:3 */

in vec2 screenCoord;
//flat in float exposure;

//----// FUNCTIONS //-----------------------------------------------------------------------------//

float ScreenToViewSpace(in float depth) {
    depth = depth * 2.0 - 1.0;
    return 1.0 / (depth * gbufferProjectionInverse[2][3] + gbufferProjectionInverse[3][3]);
}

vec2 CalculateTileOffset(int lod) {
	vec2 lodMult = floor(lod * 0.5 + vec2(0.0, 0.5));
	vec2 offset = vec2(1.0 / 3.0, 2.0 / 3.0) * (1.0 - exp2(-2.0 * lodMult));

	return lodMult * 16.0 * screenPixelSize + offset;
}

vec3 DualBlurUpSample(in sampler2D tex, in int lod) {
    float scale = exp2(-lod);
    vec2 coord = screenCoord * scale + CalculateTileOffset(lod - 1);

    return textureBicubic(tex, coord).rgb;
}

void CalculateBloomFog(inout vec3 color, in ivec2 texel) {
	vec3 sampleTile = vec3(0.0);
	vec3 bloomData = vec3(0.0);
	vec3 fogBloom = vec3(0.0);

	sampleTile = DualBlurUpSample(colortex4, 1);
	bloomData += sampleTile;
	fogBloom += sampleTile;

	sampleTile = DualBlurUpSample(colortex4, 2);
	bloomData += sampleTile * 0.83333333;
	fogBloom += sampleTile * 1.5;

	sampleTile = DualBlurUpSample(colortex4, 3);
	bloomData += sampleTile * 0.69444444;
	fogBloom += sampleTile * 2.25;

	sampleTile = DualBlurUpSample(colortex4, 4);
	bloomData += sampleTile * 0.57870370;
	fogBloom += sampleTile * 3.375;

	sampleTile = DualBlurUpSample(colortex4, 5);
	bloomData += sampleTile * 0.48225309;
	fogBloom += sampleTile * 5.0625;

	sampleTile = DualBlurUpSample(colortex4, 6);
	bloomData += sampleTile * 0.40187757;
	fogBloom += sampleTile * 7.59375;

	sampleTile = DualBlurUpSample(colortex4, 7);
	bloomData += sampleTile * 0.33489798;
	fogBloom += sampleTile * 11.328125;

	bloomData *= 0.23118661;
	fogBloom *= 0.03108305;

	fogBloom += bloomData;

	#ifdef BLOOMY_FOG
		float fogTransmittance = texelFetch(colortex6, texel, 0).x;
		color = mix(fogBloom * 0.5, color, fogTransmittance);
	#endif

	float bloomAmount = BLOOM_AMOUNT * 0.15;

	float exposure = texelFetch(colortex5, ivec2(0), 0).a;
	bloomAmount /= fma(max(exposure, 1.0), 0.7, 0.3);

	#if defined IS_OVERWORLD
		{
			// halation ala Shinkai: cahaya terang meluber berwarna (aqua dingin siang, oranye-pink hangat senja), kecerahan total dijaga
			const vec3 lumaWh = vec3(0.2126, 0.7152, 0.0722);
			float sunYh = worldSunVector.y;
			float goldH = (1.0 - smoothstep(0.20, 0.55, sunYh)) * smoothstep(-0.12, 0.05, sunYh);
			float dayH = smoothstep(0.08, 0.40, sunYh);
			vec3 halo = mix(vec3(0.94, 1.00, 1.10), vec3(1.30, 0.90, 0.68), goldH);
			halo /= dot(halo, lumaWh);
			float haloW = saturate(max(dayH, goldH)) * SHINKAI_HALATION;
			bloomData *= mix(vec3(1.0), halo, saturate(haloW)) * (1.0 + 0.3 * haloW);
		}
	#endif
	color += bloomData * bloomAmount;
	#if !defined IS_NETHER
		if (isEyeInWater == 0 && wetness > 1e-2) {
			float rain = texelFetch(colortex0, texel, 0).b * 0.35 * RAIN_STREAK_OPACITY;
			// saat senja garis hujan ikut hangat (peach), mengikuti warna cahaya
			float goldR = (1.0 - smoothstep(0.20, 0.55, worldSunVector.y)) * smoothstep(-0.12, 0.05, worldSunVector.y);
			fogBloom *= mix(vec3(1.0), vec3(1.25, 0.95, 0.85), goldR * 0.6 * saturate(RAIN_STREAK_OPACITY));
			fogBloom *= 1.0 + weatherSnowySmooth * 2.0;
			color = color * oneMinus(rain) + fogBloom * fma(clamp(exposure, 0.6, 2.0), 0.15, 0.3) * rain;
		}
	#endif
}

const mat3 rgbToXyz = mat3(
	vec3(0.4124564, 0.3575761, 0.1804375),
	vec3(0.2126729, 0.7151522, 0.0721750),
	vec3(0.0193339, 0.1191920, 0.9503041)
);

const mat3 xyzToRgb = mat3(
	vec3(3.2409699419, 	-1.5373831776, -0.4986107603),
	vec3(-0.9692436363,  1.8759675015,  0.0415550574),
	vec3(0.0556300797, 	-0.2039769589,  1.0569715142)
);

#ifdef PURKINJE_SHIFT
	vec3 PurkinjeShift(in vec3 color) {
		const vec3 rodResponse = vec3(7.15e-5, 4.81e-1, 3.28e-1);
		vec3 xyz = color * rgbToXyz;

		vec3 scotopicLuminance = max0(xyz * (1.33 * (1.0 + (xyz.y + xyz.z) / xyz.x) - 1.68));

		float purkinje = dot(rodResponse, scotopicLuminance * xyzToRgb);
		return mix(color, purkinje * vec3(0.5, 0.7, 1.0), expf(-purkinje * 90.0));
	}
#endif

#if defined COLOR_GRADING && WHITE_BALANCE != 6500
	mat3 ChromaticAdaptationMatrix(vec3 srcXyz, vec3 dstXyz) {
		const mat3 bradfordConeResponse = mat3(
			0.89510, -0.75020,  0.03890,
			0.26640,  1.71350, -0.06850,
			-0.16140,  0.03670,  1.02960
		);

		vec3 srcLms = srcXyz * bradfordConeResponse;
		vec3 dstLms = dstXyz * bradfordConeResponse;
		vec3 quotient = dstLms / srcLms;

		mat3 vonKries = mat3(
			quotient.x, 0.0, 0.0,
			0.0, quotient.y, 0.0,
			0.0, 0.0, quotient.z
		);

		return (bradfordConeResponse * vonKries) * inverse(bradfordConeResponse);
	}


	mat3 WhiteBalanceMatrix() {
		vec3 srcXyz = Blackbody(float(WHITE_BALANCE)) * rgbToXyz;
		vec3 dstXyz = Blackbody(6500.0) 			  * rgbToXyz;

		return rgbToXyz * ChromaticAdaptationMatrix(srcXyz, dstXyz) * xyzToRgb;
	}
#endif

vec3 Contrast(in vec3 color) {
	const float logMidpoint = log2(0.16);
	color = log2(color + 1e-6) - logMidpoint;
	return max0(exp2(color * CONTRAST + logMidpoint) - 1e-6);
}

#if defined LENS_FLARE && defined IS_OVERWORLD
	#ifdef METEOR
		#include "/lib/Atmosphere/Meteor.glsl"
	#endif
	#include "/lib/Post/LensFlare.glsl"
#endif

#include "/lib/Post/ACES.glsl"
#include "/lib/Post/AgX.glsl"

#ifdef DEBUG_COUNTER
	#include "/lib/Post/PrintFloat.glsl"
#endif

#if defined YOURNAME_GRADE && defined IS_OVERWORLD
// Grading ala Your Name: bayangan teal-biru, sorotan hangat (oranye-pink saat senja),
// hitam sedikit terangkat, kurva-S lembut, saturasi + vibrance. Bekerja di ruang tampilan
// (setelah tonemap). Hanya Overworld.
vec3 YourNameGrade(in vec3 c) {
	const vec3 lumaW = vec3(0.2126, 0.7152, 0.0722);
	c = clamp(c, 0.0, 1.0);

	float luma = dot(c, lumaW);
	float sunY = worldSunVector.y;
	float twilight = exp(-sqr((sunY - 0.04) / 0.20));
	float night = 1.0 - smoothstep(-0.30, -0.06, sunY);
	float day = smoothstep(0.08, 0.40, sunY);
	float noon = smoothstep(0.35, 0.75, sunY);
	float gold = (1.0 - smoothstep(0.20, 0.55, sunY)) * smoothstep(-0.12, 0.05, sunY);

	float shadows = 1.0 - smoothstep(0.0, 0.55, luma);
	float highs = smoothstep(0.40, 1.0, luma);

	// bayangan teal-biru; sorotan hangat (oranye-pink saat senja)
	vec3 shadowTint = mix(vec3(0.90, 1.00, 1.08), vec3(0.82, 0.98, 1.14), noon);   // siang: bayangan biru-teal jernih
	shadowTint = mix(shadowTint, vec3(0.95, 0.86, 1.16), gold);                      // golden hour: bayangan keunguan
	shadowTint = mix(shadowTint, vec3(0.95, 0.92, 1.12), twilight * 0.5);
	vec3 highTint   = mix(vec3(1.05, 1.00, 0.93), vec3(1.16, 0.94, 0.84), gold);    // golden hour: sorotan oranye-pink
	highTint = mix(highTint, vec3(1.12, 0.96, 0.94), twilight * 0.5);
	c *= mix(vec3(1.0), shadowTint, shadows * 0.85);
	c *= mix(vec3(1.0), highTint, highs * 0.85);
	c *= mix(vec3(1.0), vec3(0.92, 1.00, 1.10), night * 0.6);

	// hitam sedikit terangkat (nuansa biru) + kurva-S lembut
	c = c * 0.975 + vec3(0.012, 0.020, 0.040);
	c = clamp(c, 0.0, 1.0);
	c = mix(c, c * c * (3.0 - 2.0 * c), 0.30 + 0.08 * day);

	// saturasi + vibrance (warna kusam dinaikkan lebih banyak)
	float l2 = dot(c, lumaW);
	float chroma = max(c.x, max(c.y, c.z)) - min(c.x, min(c.y, c.z));
	float sat = 1.26 + 0.25 * (1.0 - smoothstep(0.0, 0.6, chroma)) + 0.12 * twilight + 0.14 * day + 0.10 * gold;
	c = mix(vec3(l2), c, sat);

	return clamp(c, 0.0, 1.0);
}
#endif

//----// TETES AIR DI LENSA //---------------------------------------------------------------------//
uniform float wetFromWater; // 1 saat menyelam, lalu menurun pelan setelah muncul ke permukaan (uniform kustom)

// Tetes air di lensa kamera saat hujan. Tiap tetes membiaskan gambar (terbalik dan sedikit dibesarkan).
// Keluaran: xy = pergeseran koordinat layar, z = mask tetes, w = jarak relatif dari pusat tetes (0 pusat, 1 tepi).
vec4 LensStaticDrops(in vec2 uv, in float aspect, in float scale, in float seed, in float t, in float amount) {
	vec2 p = vec2(uv.x * aspect, uv.y) * scale;
	vec2 cellId = floor(p);
	vec2 f = fract(p) - 0.5;
	vec4 h  = texelFetch(noisetex, ivec2(cellId + vec2(seed, seed * 0.5)) & 255, 0);
	vec4 h2 = texelFetch(noisetex, ivec2(cellId + vec2(97.0, 53.0)) & 255, 0);

	// tiap tetes muncul, bertahan, lalu menguap
	float life = fract(t * (0.015 + 0.03 * h2.x) + h2.y);
	float appear = smoothstep(0.0, 0.12, life) * (1.0 - smoothstep(0.8, 1.0, life));
	float has = step(h.z, amount);
	vec2 c = (h.xy - 0.5) * 0.45;
	float r = (0.10 + 0.17 * h.w) * appear * has;
	if (r < 1e-3) return vec4(0.0);

	vec2 d = f - c;
	d.y *= 0.85;
	float m = 1.0 - smoothstep(r * 0.82, r, length(d));
	vec2 n = d / r;
	vec2 off = -n * (r / scale) * 1.1 * m;
	off.x /= aspect;
	return vec4(off, m, length(n));
}

// tetes yang meluncur turun dengan jejak tipis
vec3 LensRunningDrops(in vec2 uv, in float aspect, in float t, in float amount) {
	const float cols = 10.0;
	float x = uv.x * aspect * cols;
	float idX = floor(x);
	float fx = fract(x);
	float ry = uv.y * 1.6;
	float idY = floor(ry);
	float fy = fract(ry);
	vec4 h  = texelFetch(noisetex, ivec2(vec2(idX + 31.0, idY + 7.0)) & 255, 0);
	vec4 h2 = texelFetch(noisetex, ivec2(vec2(idX + 11.0, idY + 89.0)) & 255, 0);

	float yHead = 1.0 - fract(t * (0.03 + 0.05 * h.x) + h.y);
	float xc = 0.5 + (h.z - 0.5) * 0.5 + sin(uv.y * 30.0 + h.w * 6.28318) * 0.06;
	float has = step(h2.x, amount * 0.55);

	float dx = (fx - xc) / cols;
	float dy = (fy - yHead) / 1.6;
	float R = 0.006 + 0.006 * h2.y;
	float head = 1.0 - smoothstep(R * 0.7, R, sqrt(dx * dx + dy * dy * 0.8));

	float trailLen = 0.10 + 0.2 * h2.z;
	float above = step(0.0, dy) * step(dy, trailLen);
	float tw = R * 0.38 * (1.0 - dy / trailLen * 0.6);
	float trail = above * (1.0 - smoothstep(tw * 0.5, tw, abs(dx))) * (1.0 - dy / trailLen) * 0.7;

	vec2 n = clamp(vec2(dx, dy) / R, -1.0, 1.0);
	vec2 off = -n * R * head * has;
	off.x /= aspect;
	return vec3(off, max(head, trail) * has);
}

vec4 LensRainDrops(in vec2 uv, in float aspect, in float t, in float wet) {
	vec4 a = LensStaticDrops(uv, aspect, 7.0, 3.0, t, 0.55 * wet);
	vec4 b = LensStaticDrops(uv, aspect, 15.0, 9.0, t, 0.8 * wet);
	vec3 c = LensRunningDrops(uv, aspect, t, wet);
	return vec4(a.xy + b.xy + c.xy, saturate(a.z + b.z + c.z), max(a.w * a.z, b.w * b.z));
}

//----// MAIN //----------------------------------------------------------------------------------//
void main() {
	ivec2 texel = ivec2(gl_FragCoord.xy);

	// tetes air di lensa: geser posisi sampel gambar di dalam tetes
	ivec2 sceneTexel = texel;
	float lensMask = 0.0, lensRim = 0.0;
	#if defined IS_OVERWORLD
		if (LENS_RAIN_DROPS > 1e-3 && isEyeInWater == 0) {
			float lensWet = saturate(max(smoothstep(0.1, 0.8, wetnessCustom) * smoothstep(0.2, 0.8, eyeSkylightFix), wetFromWater * 0.8) * LENS_RAIN_DROPS);
			if (lensWet > 1e-3) {
				vec4 drops = LensRainDrops(screenCoord, screenSize.x / screenSize.y, frameTimeCounter, lensWet);
				sceneTexel = clamp(texel + ivec2(drops.xy * screenSize), ivec2(0), ivec2(screenSize) - 1);
				lensMask = drops.z;
				lensRim = drops.w;
			}
		}
	#endif

	#ifdef MOTION_BLUR
		vec3 color = texelFetch(colortex2, sceneTexel, 0).rgb;
	#else
		vec3 color = texelFetch(colortex5, sceneTexel, 0).rgb;
	#endif
	color *= (1.0 - 0.22 * smoothstep(0.55, 1.0, lensRim) * lensMask) * (1.0 + 0.08 * lensMask * (1.0 - smoothstep(0.0, 0.5, lensRim)));

	#ifdef BLOOM_ENABLED
		CalculateBloomFog(color, texel);
	#endif

	#ifdef PURKINJE_SHIFT
		color = PurkinjeShift(color);
	#endif

	color *= texelFetch(colortex5, ivec2(0), 0).a; // Exposure

	#if defined LENS_FLARE && defined IS_OVERWORLD
		color += LensFlares(screenCoord);
	#endif

	//color *= pow(vec3(1.0, 1.07, 1.25), vec3(1.1));
	// color *= vec3(1.0, 1.07, 1.25);

	#ifdef VIGNETTE_ENABLED
		color *= expf(-2.0 * dotSelf(screenCoord - 0.5) * VIGNETTE_STRENGTH);
	#endif

	color = TONEMAP(color);

	#if defined YOURNAME_GRADE && defined IS_OVERWORLD
		color = mix(color, YourNameGrade(color), YOURNAME_GRADE_STRENGTH);
	#endif

	#ifdef CINEMATIC_EFFECT
		color *= step(abs(screenCoord.y - 0.5) * 2.0, aspectRatio * (9.0 / 21.0)); // 21:9
	#endif

	#ifdef DEBUG_COUNTER
		const float scale = 5.0, size = 1.0 / scale;

		vec2 tCoord = gl_FragCoord.xy * size;

		if (clamp(tCoord, vec2(0.0, 25.0), vec2(40.0, 50.0)) == tCoord) {
			color = min(color * 0.5, 0.8);
		}

		color += PrintFloat(shadowProjection[0].x, vec2(10.0, 35.0) * scale, size);
	#endif

	sceneColor = saturate(color);
}
