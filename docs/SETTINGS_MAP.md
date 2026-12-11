# Pemetaan opsi spesifikasi -> opsi nyata di pack

| Spesifikasi | Opsi di pack |
|---|---|
| Ray Tracing Quality | `RAYTRACE_SAMPLES`, `RAYTRACE_REFINEMENT_STEPS` (Surface > Reflections) |
| Global Illumination | `SSGI_ENABLED/STRENGTH/RAYS/STEPS` (screen-space), `GI_ENABLED/GI_SAMPLES` (berbasis shadow map) |
| Shadow Quality | `shadowMapResolution`, `PCF_SAMPLES`, `SCREEN_SPACE_SHADOWS`, `COLORED_SHADOWS` |
| Cloud Quality / Volumetric Clouds | `CLOUD_CUMULUS_SAMPLES`, `..._SUNLIGHT_SAMPLES`, `..._SKYLIGHT_SAMPLES`, `VOLUMETRIC_CLOUDS`, `NUBIS_CLOUDS/DENSITY/DETAIL` |
| Water Quality | `WATER_QUALITY`, `WATER_CAUSTICS_QUALITY`, `RAYTRACED_REFRACTION`, `REFRACTIVE_DISPERSION` |
| Underwater Quality | `UW_LIGHT_QUALITY`, `UW_VOLUMETRIC_LIGHT`, `UW_FOG`, `UW_SCATTERING`, `UW_PARTICLES` |
| Volumetric Lighting | `VOLUMETRIC_LIGHT`, `VOLUMETRIC_FOG`, `VOLUMETRIC_FOG_SAMPLES` |
| Bloom / Motion Blur / DoF | `BLOOM_ENABLED`+`BLOOM_AMOUNT` / `MOTION_BLUR` / `DOF_ENABLED` |
| Tonemapping / Color Grading | `TONEMAP`, `YOURNAME_GRADE_STRENGTH`, `BRIGHTNESS`, `CONTRAST`, `SATURATION`, `WHITE_BALANCE` |
| Fog Density | `VOLUMETRIC_FOG_DENSITY` |
| Reflection Quality | `ROUGH_REFLECTIONS`, `REFLECTION_FILTER`, `RAYTRACE_*` |
| Distant Horizons Integration | `DH_SHADOW` + program `dh_*` |
| Voxy Integration | `VOXY_FALLBACK` + `voxy.json` / `voxy_*.glsl` per dunia |
| Sunrise / Sunset / Twilight Intensity | `SUNRISE_INTENSITY`, `SUNSET_INTENSITY`, `TWILIGHT_STRENGTH` |
| Night Exposure | `NIGHT_BRIGHTNESS` |
| Weather Effects | `CLOUDS_WEATHER`, `PUDDLE_COVERAGE`, `RAIN_STREAK_OPACITY`, `LENS_RAIN_DROPS`, `RAINBOW`, `POST_RAIN_FOG` |
