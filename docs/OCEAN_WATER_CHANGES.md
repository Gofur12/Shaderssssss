# Ocean / Water upgrade (on top of YourName Shinkai Permanen / Derivative)

Semua perubahan ada di Settings.glsl, lib/Water/*, lib/Surface/Refraction.glsl, program/Shadow & DH Shadow,
program/Gbuffers/Water.frag, program/DH/Water.frag, lib/Atmosphere/VolumetricFog.glsl,
world0|world-1|world1/composite.fsh, world0/deferred5.fsh, shaders.properties, lang/*.lang.
Menu: Shader Options > World > Water ("Ocean & Water").

Belum diuji kompilasi di GPU/Iris. Lihat catatan batasan di pesan balasan.

## v2: kompatibilitas MobileGlues / Android
Pack asli memakai compute shader (deferred4.csh SSAO/GI filter, deferred8.csh reflection filter) yang gagal di
MobileGlues (OpenGL 4.0, tanpa compute). Sekarang default memakai versi fragment (deferred3/deferred7) yang
sudah ada di pack. Opsi COMPUTE_FILTERS (default mati) mengembalikan jalur compute untuk GPU desktop.

## v3: awan NUBIS (tekstur noise dari pack Aether)
Fungsi kerapatan awan di lib/Atmosphere/VolumetricClouds.glsl diganti model gaya NUBIS memakai
texture/CloudNoise_128_128_128.bin (dari "Iteration by Aether"), diikat ke sampler colortex8 lewat shaders.properties.
Catatan: file .mcmeta (clamp=false, blur=true) wajib ada agar tekstur ter-wrap.
Marching, pencahayaan, dan bayangan awan Your Name tetap. Opsi: NUBIS_CLOUDS (mati = awan Shinkai lama),
NUBIS_DENSITY, NUBIS_DETAIL. Untuk pemakaian pribadi saja (lisensi kedua pack).
