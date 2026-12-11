#if !defined INCLUDE_SETTINGS
#define INCLUDE_SETTINGS

//--// GI & AO //-------------------------------------------------------------//

//#define GI_ENABLED // Indirect lighting from sunlight.
//#define GI_RENDER_RESOLUTION 0.5 // [0.1 0.2 0.3 0.4 0.5]
#define GI_SAMPLES 16 // [4 8 12 16 20 24 32 48 64 96 128 256]
#define GI_RADIUS 30 // [2 4 6 8 10 15 20 25 30 35 40 45 50 60 70 80 90 100 120 150 170 200 250 300 500]
#define GI_BRIGHTNESS 1.0 // [0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.6 1.8 2.0 2.5 3.0 5.0 7.0 10.0 15.0 20.0 30.0 40.0 50.0 70.0 100.0]

#if defined IS_NETHER
	#undef GI_ENABLED
#endif

#define SSAO_ENABLED // Screen space ambient occlusion.
//#define COMPUTE_FILTERS // Pakai compute shader untuk filter SSAO/GI & refleksi. Butuh OpenGL 4.3 / compute (TIDAK didukung MobileGlues). Mati = pakai versi fragment.
#define SSAO_SAMPLES 8 // [1 2 3 4 5 6 7 8 9 10 12 16 18 20 22 24 26 28 30 32 48 64]
#define SSAO_STRENGTH 1.4 // [0.05 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.7 2.0 2.5 3.0 4.0 5.0 7.0 10.0]

//--// Atmospherics //--------------------------------------------------------//

const ivec2 skyCaptureRes = ivec2(255, 256);

#define TEMPORAL_UPSCALING 2 // [2 3 4]
#define MAX_BLENDED_FRAMES 40.0 // [8.0 12.0 16.0 20.0 24.0 28.0 32.0 36.0 40.0 48.0 56.0 64.0 72.0 80.0 96.0 112.0 128.0 144.0 160.0 192.0 224.0 256.0]

#define minTransmittance 0.05

// Overlay langit (deferred1 -> deferred2 -> deferred5) berisi awan horizon prosedural Yugure dan aurora.
#define SKY_OVERLAY

// NUBIS volumetric cumulus (Iris path; independent custom 3D samplers).
// High vertical depth preserves the towering cumulus silhouette from the reference.
// Keep quality below 1.0 because the raymarch runs in the temporal half-resolution overlay.
#define CLOUD_QUALITY 0.75 // Volumetric cloud raymarch quality; lower values improve mobile performance. [0.25 0.35 0.5 0.65 0.75 0.85 1.0]
#define CLOUD_LIGHTING_STEPS 4 // Sunlight samples per cloud sample; fewer steps improve mobile performance. [2 3 4 5]
#define CLOUD_CLEAR_ALTITUDE 1200.0
#define CLOUD_CLEAR_THICKNESS 2800.0 // Taller clear-weather cumulus volume.
#define CLOUD_RAIN_ALTITUDE 900.0
#define CLOUD_RAIN_THICKNESS 3000.0 // Deeper rain cloud volume with a stronger vertical profile.
#define CLOUD_CLEAR_COVERY 0.28
#define CLOUD_RAIN_COVERY 0.96
#define CLOUD_CLEAR_DENSITY 1.0
#define CLOUD_RAIN_DENSITY 1.0
#define CLOUD_CLEAR_SUNLIGHTING 1.0
#define CLOUD_RAIN_SUNLIGHTING 0.4
#define CLOUD_CLEAR_SKYLIGHTING 1.0
#define CLOUD_RAIN_SKYLIGHTING 0.8
#define CLOUD_CLEAR_SCALE 1.0
#define CLOUD_RAIN_SCALE 1.0
#define CLOUD_BASE_NOISE_SCALE 0.0007
#define CLOUD_DETAILED_NOISE_SCALE 0.007
#define CLOUD_DETAILED_NOISE_STRENGTH 1.0
#define CLOUD_BOTTOM_BRIGHTNESS 0.15
#define CLOUD_OUTSCATTER_FACTOR 1.3
#define CLOUD_COVERAGE_NOISE_OFFSET 0.68
#define PLANAR_CLOUDS // Secondary high-altitude cloud sheet; NUBIS remains the primary volumetric layer.
#define PLANAR_CLOUD_ALTITUDE 5600.0
#define PLANAR_CLOUD_RAIN_ALTITUDE 4700.0
#define PLANAR_CLOUD_OPACITY 0.22
#define PC_COVERAGE 0.50 // Coverage threshold from the supplied Planar Clouds model.
#define PC_NOISE_SCALE 0.025 // World-space cloud shape scale.
#define CLOUD_SPEED 1.0 // Shared wind speed for volumetric and secondary cloud layers. [0.0 0.25 0.5 0.75 1.0 1.5 2.0 3.0 4.0 5.0]
#define CLOUD_SHADOW_STRENGTH 0.65 // Strength of volumetric cloud shadows on terrain. [0.0 0.25 0.5 0.65 0.75 1.0]
#define CLOUD_SHADOW_RANGE 4096.0 // World-space radius of the cloud-shadow sampling area. [1024.0 2048.0 3072.0 4096.0 5120.0 6144.0 8192.0]
#define CLOUD_FADE

// Renderer awan horizon Yugure berada di shaders/program/Deferred1.glsl.


































//#define AURORA
#define AURORA_STRENGTH 0.7 // [0.05 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.7 2.0 2.5 3.0 4.0 5.0 7.0 10.0 15.0 20.0 30.0 50.0]

#define STARS_INTENSITY 0.1  // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0]
#define STARS_COVERAGE  0.15 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0]

#define METEOR
#define METEOR_BRIGHTNESS 1.0 // [0.2 0.4 0.6 0.8 1.0 1.25 1.5 2.0 3.0 4.0 6.0]
#define METEOR_FREQUENCY 1.0 // [0.1 0.25 0.5 0.75 1.0]
#define METEOR_START_TIME 740 // [650 700 740 800 850 900 1000]
#define METEOR_DURATION 120 // [30 60 90 120 180 240 300]
#define METEOR_TAIL_LENGTH 0.5 // [0.25 0.35 0.5 0.7 1.0]
#define METEOR_FRAGMENTS 5 // [2 3 4 5 6 8 12]

#define TWILIGHT_SKY
#define TWILIGHT_STRENGTH 1.0 // [0.25 0.5 0.75 1.0 1.25 1.5]
#define SUNRISE_LOOK // NEBULA REALISM: tampilan sunrise ala Your Name (langit fajar emas-peach-lilac-kobalt, halo matahari, awan bertepi emas).
#define SUNRISE_INTENSITY 1.0 // Kekuatan sunrise. 0 = tampilan senja bawaan. [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define SUNSET_INTENSITY 1.0 // Kekuatan warna sunset / golden hour sore. [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0]
//#define SUN_STARBURST
#define SUN_STARBURST_STRENGTH 1.0 // [0.25 0.5 0.75 1.0 1.5 2.0]
#define DAY_LOOK
#define DAY_LOOK_STRENGTH 1.0 // [0.25 0.5 0.75 1.0 1.25 1.5]
#define SHINKAI_SKY_GLOW 1.0 // Horizon langit bercahaya (air glow), lebih kuat di sisi matahari. 0 = mati. [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define SHINKAI_HALATION 1.0 // Bloom berwarna: aqua dingin saat siang, oranye-pink hangat saat senja, sedikit lebih besar. 0 = bloom netral. [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define SHINKAI_DEPTH_HAZE 1.0 // Perspektif warna: daratan jauh bergeser ke warna langit di arahnya (biru-aqua siang, oranye-ungu senja) tanpa mengubah kecerahan. 0 = mati. [0.0 0.25 0.5 0.75 1.0 1.5 2.0]
#define METEOR_LIGHT
#define METEOR_LIGHT_STRENGTH 1.0 // [0.25 0.5 1.0 1.5 2.0 3.0]
#define LENS_FLARE
#define LENS_FLARE_STRENGTH 1.0 // [0.25 0.5 0.75 1.0 1.5 2.0]
#define ANIME_SHADING
#define ANIME_SHADING_STRENGTH 1.25 // [0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define ANIME_STARS
#define ANIME_STARS_STRENGTH 1.0 // [0.25 0.5 1.0 1.5 2.0 3.0]

#define LAND_ATMOSPHERIC_SCATTERING

#define VOLUMETRIC_FOG
#define VOLUMETRIC_LIGHT
#define UW_VOLUMETRIC_LIGHT
#define UW_TEAL_TINT 1.0 // Warna air saat menyelam: teal / sian-hijau seperti air tropis (0 = biru bawaan). [0.0 0.5 1.0 1.5 2.0]
#define UW_PARTICLES 0.5 // Debu / partikel laut yang berkilau di dalam berkas cahaya bawah air. 0 = mati. [0.0 0.25 0.5 1.0 1.5 2.0]

#if defined VOLUMETRIC_FOG || defined VOLUMETRIC_LIGHT
	#undef LAND_ATMOSPHERIC_SCATTERING
#endif

#define FOG_TYPE 1 // [0 1 2 3]

//--// Shadows //-------------------------------------------------------------//

#define SHADOW_MAP_BIAS	0.9 // [0.0 0.1 0.7 0.75 0.8 0.85 0.9 0.95 1.0]

#define COLORED_SHADOWS // Colored shadows from stained glass.

#define SCREEN_SPACE_SHADOWS

//#define SHADOW_BACKFACE_CULLING

//#define DH_SHADOW

#ifdef DH_SHADOW
#endif

//--// Lighting //------------------------------------------------------------//

#define SUNLIGHT_INTENSITY 1.0 // Intensity of sunlight. [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0]
#define SKYLIGHT_INTENSITY 1.0	// Intensity of skylight. [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0]
#define NIGHT_BRIGHTNESS 0.0005 // [0.0 0.00005 0.00007 0.0001 0.0002 0.0003 0.0005 0.0006 0.0007 0.0008 0.0009 0.001 0.0015 0.002 0.0025 0.003 0.004 0.005 0.006 0.007 0.01 0.05 1.0]

#define TORCHLIGHT_BRIGHTNESS 1.0 // Brightness of torch light. [0.5 1.0 2.0 3.0 4.0 5.0 7.0 10.0]
#define PHYSICAL_LIGHT_COLORS // Warna cahaya tiap jenis sumber mengikuti fisika (api ~1800-2000 K, lava, glowstone/lampu pijar, api jiwa biru, sea lantern putih dingin), termasuk item yang dipegang.
#define TORCHLIGHT_COLOR_TEMPERATURE 2000 // Color temperature of torch light in Kelvin (api obor/lilin/lentera sekitar 1850-2000 K). [1000 1500 2000 2300 2500 3000 3400 3500 4000 4500 5000 5500 6000]

#define HELD_TORCHLIGHT // Holding an item with a light value will cast light into the scene when this is enabled. 
#define HELDLIGHT_BRIGHTNESS 1.0 // Brightness of held torch light. [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.2 1.5 1.7 2.0 2.5 3.0 3.5 4.0 4.5 5.0 7.0 10.0]

#define BASIC_BRIGHTNESS 0.0005 // [0.0 0.00001 0.000015 0.00002 0.00003 0.00005 0.0001 0.0002 0.0003 0.0005 0.0006 0.0007 0.0008 0.0009 0.001 0.0015 0.002 0.003 0.004 0.005 0.007 0.01 0.03 0.05 0.1 0.5 1.0]
#define BASIC_BRIGHTNESS_NETHER 0.06 // [0.0 0.0001 0.0002 0.0005 0.001 0.005 0.01 0.05 0.06 0.1 0.2 0.3 0.5 0.6 0.7 0.8 0.9 1.0 1.5 3.0 5.0]
#define BASIC_BRIGHTNESS_END 0.4 // [0.0 0.001 0.002 0.003 0.004 0.005 0.01 0.02 0.03 0.05 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.5 2.0 2.5 3.0 4.0 5.0 7.0 10.0]

//--// World //---------------------------------------------------------------//

#define WATER_REFRACT_IOR 1.33 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.33 1.4 1.5 1.6]
#define WATER_CAUSTICS
#define WATER_FOG_DENSITY 1.0 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.7 2.0 2.5 3.0 4.0 5.0 7.0 10.0]
#define WATER_SKY_DETAILS
#define WATER_SKY_DETAILS_STRENGTH 1.0 // [0.5 0.75 1.0 1.5 2.0 3.0 4.0]
#define WATER_REFLECTION_CLARITY 0.5 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define WATER_WAVE_HEIGHT 1.0 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0 3.0 5.0 7.0 10.0]
#define WATER_WAVE_SPEED 1.0 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0 2.2 2.4 2.6 2.8 3.0 3.2 3.4 3.6 3.8 4.0 4.2 4.4 4.6 4.8 5.0 5.5 6.0 6.5 7.0 7.5 8.0 9.5 10.0]
#define WATER_PARALLAX

// --- Ocean waves ---
#define WATER_WAVE_DIRECTION 0 // Arah utama gelombang (derajat). [0 30 60 90 120 150 180 210 240 270 300 330]
#define WATER_LARGE_WAVES 1.0 // Kekuatan gelombang besar / swell. [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define WATER_SMALL_WAVES 1.0 // Kekuatan riak kecil di permukaan. [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define WATER_QUALITY 2 // Kualitas gelombang: 1 = hemat, 2 = seimbang, 3 = detail. [1 2 3]
#define WATER_WHITECAPS // Busa putih di puncak gelombang laut berangin (badai/hujan lebih banyak). Tidak muncul di danau tenang.
#define WATER_WHITECAP_AMOUNT 1.0 // Banyaknya whitecap. [0.25 0.5 0.75 1.0 1.5 2.0]
#define WATER_SHORELINE // Ombak mengecil dan pecah menjadi busa saat mendekati pantai; danau hanya busa tepi tipis.
#define WATER_SHORE_FOAM 1.0 // Kuat busa pantai. [0.25 0.5 0.75 1.0 1.5 2.0]
#define WATER_SSS // Subsurface scattering: cahaya menembus ujung gelombang tipis saat menghadap matahari.
#define WATER_SSS_STRENGTH 1.0 // Kuat subsurface scattering. [0.25 0.5 0.75 1.0 1.5 2.0]
//#define WATER_STREAM_FLOW // Air dangkal (sungai) ikut mengalir ke WATER_STREAM_DIRECTION. Sungai bawaan Minecraft datar (tanpa data arah), jadi ini perkiraan berdasarkan kedalaman.
#define WATER_STREAM_DIRECTION 0 // Arah aliran sungai (derajat) untuk WATER_STREAM_FLOW. [0 30 60 90 120 150 180 210 240 270 300 330]

// --- Water appearance ---
#define WATER_TRANSPARENCY 1.0 // Kejernihan air (lebih besar = lebih jernih). [0.25 0.5 0.75 1.0 1.25 1.5 2.0 3.0]
#define WATER_COLOR_STRENGTH 1.0 // Kekuatan warna turquoise (dangkal) ke biru laut dalam. [0.0 0.5 1.0 1.5 2.0]
#define WATER_ABSORPTION 1.0 // Kekuatan penyerapan cahaya oleh air. [0.25 0.5 0.75 1.0 1.5 2.0 3.0]
#define WATER_REFRACTION 1.0 // Kekuatan pembiasan air. [0.0 0.5 1.0 1.5 2.0]
#define WATER_REFLECTION 1.0 // Kekuatan pantulan air. [0.0 0.25 0.5 0.75 1.0 1.25 1.5]

// --- Mirror reflections (air jernih seperti cermin, memantulkan block) ---
#define MIRROR_REFLECTION // ON/OFF: pantulan cermin pada air. Komentari baris ini untuk mematikan.
#define MIRROR_STRENGTH 0.45 // Pantulan minimum (juga di sudut pandang tegak lurus). [0.1 0.2 0.3 0.4 0.45 0.5 0.6 0.7 0.8]
#define MIRROR_CLARITY 0.9 // Kerataan permukaan untuk pantulan: 1 = cermin sempurna. [0.5 0.6 0.7 0.8 0.9 1.0]
#define MIRROR_TRACE_STEPS 32 // Langkah ray mode cermin (lebih besar = pantulan block lebih lengkap). [16 24 32 48 64 96]
//#define MIRROR_GLASS // Kaca dan es juga ikut jadi cermin.

// --- Underwater ---
#define WATER_CAUSTICS_INTENSITY 1.0 // Kecerahan caustics. [0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define WATER_CAUSTICS_SPEED 1.0 // Kecepatan animasi caustics. [0.25 0.5 0.75 1.0 1.5 2.0 3.0]
#define WATER_CAUSTICS_QUALITY 2 // Detail caustics: 1 = lembut & hemat, 3 = detail. [1 2 3]
#define UW_FOG 1.0 // Kepadatan kabut bawah air. [0.25 0.5 0.75 1.0 1.5 2.0 3.0]
#define UW_SCATTERING 1.0 // Hamburan cahaya (haze) bawah air. [0.25 0.5 1.0 1.5 2.0]
#define UW_DISTORTION 1.0 // Distorsi kamera bawah air. [0.0 0.5 1.0 1.5 2.0]
#define UW_LIGHT_QUALITY 2 // Kualitas berkas cahaya bawah air (jumlah sampel). [1 2 3]

#define GLASS_REFRACT_IOR 1.5 // [0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0 3.0 4.0 5.0 7.0 10.0 15.0]
#define GLASS_TEXTURE_ALPHA 1.0 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0 3.0 4.0 5.0 7.0 10.0]

//#define BORDER_FOG
#define BORDER_FOG_FALLOFF 5.0 // [0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0 3.0 4.0 5.0 7.0 10.0 15.0]

//#define WHITE_WORLD
#define DARK_END

//--// Surface //-------------------------------------------------------------//

#define TEXTURE_FORMAT 0 // [0 1]
#define ANISOTROPIC_FILTER 0 // [0 2 4 8 16 32 64]

//#define NORMAL_MAP
//#define SPECULAR_MAP

//#define POROSITY

//#define MOD_BLOCK_SUPPORT

#define SPECULAR_HIGHLIGHT_BRIGHTNESS 0.6 // Brightness of specular high light. [0.0 0.01 0.02 0.05 0.07 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 2.0 2.5 3.0 4.0 5.0 7.0 10.0 15.0]

#define SUBSERFACE_SCATTERING_MODE 0 // [0 1 2]
#define SUBSERFACE_SCATTERING_STRENTGH 1.5 // Brightness of subsurface scattering. [0.0 0.01 0.02 0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0 3.0 4.0 5.0 7.0 10.0 15.0]

#define ROUGH_REFLECTIONS
#define ROUGH_REFLECTIONS_THRESHOLD 0.005 // [0.0001 0.0002 0.0005 0.0007 0.001 0.002 0.005 0.007 0.01 0.02 0.05 0.07 0.1 0.2 0.5]

#define REFLECTION_FILTER

//#define PARALLAX // 3D effect for resource packs with heightmaps. Make sure Texture Resolution is set properly!
//#define TEXTURE_RESOLUTION 16 // Resolution of current resource pack. This needs to be set properly for POM! [16 32 64 128 256 512]
//#define SMOOTH_PARALLAX
#define PARALLAX_SHADOW // Self-shadowing for parallax occlusion mapping. 
//#define PARALLAX_BASED_NORMAL
#define PARALLAX_SAMPLES 60 // [10 20 30 40 50 60 70 80 90 100 120 150 200 250 300 400 500 600 700 1000]
#define PARALLAX_DEPTH 0.2 // Adjusts parallax deepness. [0.01 0.02 0.05 0.07 0.1 0.15 0.2 0.25 0.5 0.75 1.0 1.25 1.5 1.75 2.0 2.5 3.0 4.0 5.0 7.0 10.0]
#define PARALLAX_REFINEMENT
#define PARALLAX_REFINEMENT_STEPS 8 // [2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 18 24]

#ifndef NORMAL_MAP
	#undef MC_NORMAL_MAP
	//#undef PARALLAX
#endif

#ifndef SPECULAR_MAP
	#undef MC_SPECULAR_MAP
#endif

#ifndef PARALLAX
	#undef PARALLAX_SHADOW
	#undef PARALLAX_BASED_NORMAL
#endif

#define GENERAL_GRASS_FIX
#define FORCE_WET_EFFECT // Make all surfaces get wet during rain regardless of specular texture values
#define WET_DARKENING 1.0 // Seberapa gelap dan jenuh permukaan saat basah. [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0]
#define MILKY_WAY 1.0 // Pita Bima Sakti di langit malam (biru-violet, inti hangat, nebula pink). 0 = mati. [0.0 0.5 1.0 1.5 2.0 3.0]
#define LENS_RAIN_DROPS 0.5 // Tetes air di lensa kamera saat hujan di luar ruangan (gambar dalam tetes terbalik). 0 = mati. [0.0 0.25 0.5 0.75 1.0 1.5 2.0]
#define RAIN_STREAK_OPACITY 1.0 // Kepekatan garis hujan; saat senja garisnya ikut hangat. [0.0 0.5 1.0 1.5 2.0 3.0]
#define RAINBOW 1.0 // Pelangi (utama dan sekunder) saat hujan baru reda dan matahari rendah. 0 = mati. [0.0 0.5 1.0 1.5 2.0]
#define POST_RAIN_FOG 1.0 // Kabut lembap sesudah hujan yang menipis perlahan. 0 = mati. [0.0 0.5 1.0 1.5 2.0 3.0]
#define GRADUAL_DRYING // Pengeringan bertahap: permukaan terbuka dan menghadap matahari kering duluan, yang teduh dan genangan menyusul.
#define VOXY_FALLBACK // Cadangan untuk LOD Voxy tanpa dukungan shader (build lama / port mobile): normal direkonstruksi dari depth dan skylight diberi penuh, supaya terrain LOD tidak hitam.
#define PUDDLE_COVERAGE 1.0 // Luas genangan air saat hujan. [0.0 0.25 0.5 0.75 1.0 1.25 1.5 2.0]

// --- Mirror Ground: tanah/lantai jadi cermin seperti "Full Coverage Puddles" selalu aktif (tanpa perlu hujan) ---
#define MIRROR_GROUND // ON/OFF: semua permukaan datar di luar ruangan (rumput, batu, jalan) memantul seperti cermin. Hapus/komentari untuk mematikan.
#define MIRROR_GROUND_AMOUNT 1.0 // Cakupan: 1.0 = seluruh permukaan datar, lebih kecil = bercak-bercak genangan. [0.25 0.5 0.75 1.0]
#define MIRROR_GROUND_STRENGTH 0.08 // Kekuatan pantulan (F0). 0.02 = air biasa, 0.08 = cermin jelas, 0.2 = sangat kuat. [0.02 0.04 0.06 0.08 0.12 0.16 0.2 0.3]
#define MIRROR_GROUND_DARKEN 0.35 // Seberapa gelap tekstur tanah saat jadi cermin (0 = tekstur asli). [0.0 0.2 0.35 0.5 0.75 1.0]
#ifdef MIRROR_GROUND
	#define MIRROR_GROUND_ON true
#else
	#define MIRROR_GROUND_ON false
#endif
#define RAIN_SPLASH_EFFECT // Rain ripples/splashes on water and wet blocks.
//#define RAIN_SPLASH_BILATERAL // Bilateral filter for rain splash/ripples. When enabled, ripple texture is smoothed (no hard pixel edges) at the cost of performance.
#define ENTITY_STATUS_COLOR // Enables vanilla Minecraft entity color changing (red When hurt, creeper flashing When exploding). 
#define ENTITY_EYES_LIGHTING

//--// Post //----------------------------------------------------------------//

//#define DOF_ENABLED
#define FOCUSING_SPEED 6.0 // [1.0 1.5 2.0 2.5 3.0 3.5 4.0 4.5 5.0 5.5 6.0 6.5 7.0 7.5 8.0 8.5 9.0 9.5 10.0 11.0 12.0 14.0 16.0 20.0 24.0 28.0 30.0]

#define BLOOM_ENABLED
#define BLUR_SAMPLES 1 // [1 2 3 4 5 6]
#define BLOOM_AMOUNT 1.6 // [0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0 3.0 4.0 5.0 7.0 10.0 15.0 20.0]
#define BLOOMY_FOG

//#define MOTION_BLUR // Motion blur. Makes motion look blurry.
#define MOTION_BLUR_SAMPLES 6 // [3 4 5 6 7 8 10 12 14 16 18 20 24]
#define MOTION_BLUR_STRENGTH 0.5 // [0.0 0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.6 0.7 0.8 0.9 1.0 1.5 2.0 2.5 3.0 3.5 4.0 4.5 5.0 7.0 10.0]

#define TAA_ENABLED // Temporal Anti-Aliasing. Utilizes multiple rendered frames to reconstruct an anti-aliased image similar to supersampling. Can cause some artifacts.
//#define TAA_SHARPEN // Enables catmul rom filter
#define TAA_SHARPNESS 0.7 // [0.05 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0]

#define AUTO_EXPOSURE
#define AUTO_EXPOSURE_LOD 6 // [1 2 3 4 5 6 7 8 9 10 11 12 14 16]
//#define AUTO_EXPOSURE_VALUE 0.7 // [0.1 0.2 0.3 0.4 0.5 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0 1.5 2.0 3.0 4.0 5.0]
#define EXPOSURE_SPEED 1.0 // [0.1 0.2 0.3 0.5 0.7 1.0 1.3 1.6 2.0 2.5 3.0 5.0 7.0 10.0]
#define AUTO_EXPOSURE_BIAS 0.0 // [-2.0 -1.9 -1.8 -1.7 -1.6 -1.5 -1.4 -1.3 -1.2 -1.1 -1.0 -0.9 -0.8 -0.7 -0.6 -0.5 -0.4 -0.3 -0.2 -0.1 0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.0]
#define MANUAL_EXPOSURE_VALUE 12.0 // [0.1 0.3 0.5 1.0 1.5 2.0 3.0 4.0 5.0 6.0 7.0 8.0 9.0 10.0 12.0 14.0 16.0 18.0 20.0 25.0 30.0 40.0 50.0]

#define CAS_ENABLED // Sharpens the final image (contrast-adaptive sharpening)
#define CAS_STRENGTH 0.3 // [0.0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.1 0.15 0.2 0.25 0.3 0.35 0.4 0.45 0.5 0.55 0.6 0.65 0.7 0.75 0.8 0.85 0.9 0.95 1.0]

//--// Debug //---------------------------------------------------------------//

#define DEBUG_NORMAL 0 // [0 1 2]

#endif