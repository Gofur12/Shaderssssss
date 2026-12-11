# Changelog

## NEBULA REALISM v2.1 (gaya awan cumulus tinggi + pantulan awan + banyak slider)
Baru
- **Pantulan awan**: awan sekarang terpantul di air, kaca, tangan di air, permukaan basah / Mirror Ground / PBR (`world0/deferred6.fsh`), dan DH water. Fungsi `ApplyCloudReflection()` di `lib/Atmosphere/NubisClouds.glsl`, dipanggil di titik sampel langit tiap program pantulan. Versi murah: langkah ray lebih sedikit, 2 sampel cahaya. Bintang / bulan / kilau di pantulan ikut tertutup awan. Tekstur noise juga diikat di stage `gbuffers` (`texture.gbuffers.colortex8/9`).
- **Gaya awan baru (default)**: cumulus menjulang besar. Ketinggian dasar 450, tebal 1100, coverage 0.36, skala bentuk lebih besar (0.0005), detail lebih kuat (1.2), dasar awan lebih terang (0.2), gerak lebih pelan (0.5), kualitas 0.8, sinar matahari 1.1. Semua bisa diubah dari menu.
- **Slider baru**: Wind Direction, Silver Lining, Cloud Saturation, Fade Distance, Reflection Quality, Reflection Brightness. Menu Clouds dipecah jadi: Shape & Detail, Look & Lighting, Clear Weather, Rain Weather, Cloud Reflections.
- Preset: Potato dan Low mematikan pantulan awan; Medium..Cinematic menaikkan kualitas pantulan.
Catatan
- Pantulan awan dirender per piksel di shader air, jadi cukup berat. Kalau FPS turun, matikan `Cloud Reflections` atau turunkan `Reflection Quality`.
- Belum dites kompilasi di GPU. Jika Iris menampilkan error merah, kirim teks errornya.
- Nama paket diganti v2.1 supaya Iris membuat file pengaturan baru.

## NEBULA REALISM v2.0 (awan NUBIS dari IterationT by Aether 3.2.0)
Baru
- **Awan volumetrik NUBIS** dipindah dari IterationT by Aether 3.2.0 ke slot overlay langit (`SKY_OVERLAY`): `lib/Atmosphere/NubisClouds.glsl`, dipanggil dari `RenderOverlay()` di `program/Deferred1.glsl`. Hanya Overworld (`world0`).
- Cahaya awan memakai `sunIlluminance` / `moonIlluminance` / `skyIlluminance` milik Yugure (ikut warna Day Look / sunrise / sunset) dan perspektif udara dari `GetSkyRadianceToPoint` Yugure. Skala cahaya x20 mengikuti sky capture Yugure.
- Tekstur noise 3D dari Aether: `texture/CloudNoise_128_128_128.bin` (colortex8) dan `texture/CloudNoise2_32_32_32.bin` (colortex9), diikat di stage `deferred`.
- Menu baru: Atmospherics > Clouds (kualitas, sampel cahaya, kecerahan, kecepatan, fade jarak, pengaturan cuaca cerah dan hujan). Preset Potato..Cinematic ikut mengatur kualitas awan (Potato = awan mati).
- Awan tampil di langit, ikut hilang di balik daratan, menutupi matahari/bulan/bintang lewat transmitansi, dan menebal saat hujan.
Belum dipindah
- Awan planar (cirrus) dan bayangan awan di tanah / volumetric fog dari Aether belum dipasang. Pantulan awan di air masih memakai sky capture tanpa awan.
Catatan
- Belum dites kompilasi di GPU (tidak ada compiler GLSL di lingkungan pembuatan). Jika Iris menampilkan error merah, kirim teks errornya.
- Nama paket diganti v2.0 supaya Iris membuat file pengaturan baru.

## NEBULA REALISM v1.9 (semua awan dihapus)
Dihapus
- Awan volumetrik NUBIS + Shinkai (`VolumetricClouds.glsl`, `ShinkaiClouds.glsl`), awan planar cirrus/cirrocumulus (`PlanarClouds.glsl`), tekstur noise awan 3D (`CloudNoise_128_128_128.bin`, 8 MB).
- Bayangan awan di tanah, di sinar matahari, dan di volumetric fog (`CLOUDS_SHADOW`, `PC_SHADOW`, `VC_SHADOW`), cuaca awan (`CLOUDS_WEATHER`, `cloudDynamicWeather`), `DayCloudGrade`, `SunriseCloudGrade`, `MiePhaseClouds`.
- Semua opsi dan menu awan: layar Clouds/PC/VC/CC/CR/CS, semua slider `CLOUD_*`, `NUBIS_*`, `SHINKAI_CLOUDS_*`, `CIRRUS_CLOUDS`, `CLOUDS_SPEED`, dan semua teks bahasanya. Token awan di semua profil (Potato..Cinematic) ikut dibuang.
- Pantulan langit (`SkyReflection.glsl`) tidak lagi meredam bintang di balik awan.
Tetap ada
- Langit, matahari, bulan, bintang, meteor, twilight, sunrise, Day Look, aurora, air, kabut, dan semua yang bukan awan.
- Awan vanilla tetap mati (`clouds = off` di `shaders.properties`).
- **Slot overlay langit** (`SKY_OVERLAY`): pass `deferred1` (render), `deferred2` (upsample temporal), dan `deferred5` (komposit ke langit) dipertahankan sebagai tempat memasang awan baru. Fungsi kosongnya `RenderOverlay()` di `program/Deferred1.glsl` (keluaran: RGB = cahaya premultiplied, A = transmitansi). Saat ini hanya berisi aurora.
- Hujan tetap meredupkan cahaya matahari (`rainDim` di `deferred5.fsh`).
Catatan
- Dibuat dari v1.7 bersih (perubahan awan v1.8 tidak ikut). Nama paket diganti v1.9 supaya Iris membuat file pengaturan baru.
- Belum dites kompilasi di GPU (tidak ada compiler GLSL di lingkungan pembuatan). Jika Iris menampilkan error merah, kirim teks errornya.

## NEBULA REALISM v1.7 (air LOD Voxy)
Perbaikan
- **Air LOD Voxy terlihat lagi**: `voxy_translucent.glsl` sebelumnya membuang semua fragmen translusen LOD (air, kaca, es), jadi danau/laut jauh hilang dan dasar airnya tampak sebagai tanah. Sekarang fragmen translusen LOD dicampur (alpha blend) ke albedo LOD dengan warna tekstur x tint biome air; `voxy.json` mendapat `blending`. Air LOD berasal dari block ID 17 dan dibuat minimal 80% pekat.
- Batasan: air LOD tidak punya gelombang, pantulan, refraksi, atau kabut bawah air. Alasannya urutan render Voxy: LOD translusen ditulis sebelum stage Iris `deferred`/`gbuffers_water`/`composite`, jadi pipeline air pack tidak bisa dipakai untuk LOD. Air dekat (chunk vanilla) tetap memakai pipeline air penuh.
Catatan
- Nama paket diganti v1.7 supaya Iris membuat file pengaturan baru. Untuk mempertahankan pengaturan lama, salin `NEBULA_REALISM_v1_6.zip.txt` lalu ganti namanya jadi `NEBULA_REALISM_v1_7.zip.txt`.

## NEBULA REALISM v1.6 (awan: tipis di tengah, gaya lukisan di ufuk, lebih ringan, selalu bergerak)
Bentuk awan
- **Thin Overhead Clouds** (`CLOUD_ZENITH_THIN`, default 0.6): awan tepat di atas kepala jarang dan tipis, awan dekat ufuk tetap penuh. Faktor ditentukan dari jarak kamera -> sampel awan, jadi konsisten untuk sinar pandang dan sinar cahaya. Saat hujan faktor ini mengecil (mendung tetap tebal).
- **Painted Horizon Clouds** (`CLOUD_PAINT`, default 0.7): di dekat ufuk lobus awan besar dan halus, tepi lebih tegas, bayangan berpita tiga nada (cel shading) seperti lukisan latar film Shinkai.
Noise
- Frekuensi tinggi awan jauh dibuang (fbm bentuk dasar dan erosi detail memudar sesuai jarak). Penyebab utama noise: jarak antar sampel ray di ufuk (600-1000 blok) jauh lebih besar dari ukuran detail (~140 blok) -> aliasing.
- Noise per-arah-pandang `GetNoiseDetail` (5 noise per piksel, tidak berpengaruh di mode NUBIS dan ikut berkedip saat kamera berputar) dimatikan di mode NUBIS.
- Noise cahaya dalam awan (white noise) diganti nilai tetap -> pencahayaan stabil. Tidak lagi bergantung pada slider Cloud Noise Reduction.
Performa
- Langkah ray adaptif: ufuk penuh, atas kepala hanya ~40% (minimal 6). Default Cloud Cumulus Samples 32 -> 20.
- Sinar matahari: tanpa erosi detail, default 3 sampel (sebelumnya 4, dan 5 tekstur di sampel pertama). Cahaya langit: 1 sampel (sebelumnya 2).
- Profil: Medium 16, High 20, Ultra 28, Cinematic 48 langkah.
Gerak awan
- Default `CLOUDS_SPEED` 1 -> 8. Dengan 1, awan bergeser ~5 blok/detik di jarak ribuan blok = kurang dari 1 piksel/detik, terutama di resolusi render kecil.
- History temporal awan dibatasi `CLOUD_HISTORY_FRAMES` (default 12, sebelumnya 40). History panjang + geser angin sub-piksel per frame (FPS tinggi / resolusi kecil) macet di buffer 16-bit, sehingga awan tampak diam; di resolusi 100% FPS rendah membuat geser per frame lebih besar sehingga masih bergerak.
- Osilasi vertikal awan tidak lagi ikut dikali `CLOUDS_SPEED`.
Catatan
- Nama paket diganti v1.6 supaya Iris membuat file pengaturan baru dengan default baru. Nilai lama (Volumetric Clouds mati, Cloud Light Reuse mati, Sharpness 3, Noise Reduction 0, Detail 2, Sunlight Samples 10) tidak terbawa.

## NEBULA REALISM v1.5 (Mirror Ground)
- **Mirror Ground (ON/OFF)**: tanah, rumput, batu, dan jalan di luar ruangan memantul seperti cermin walau tidak hujan (seperti Full Coverage Puddles selalu aktif). Menu: Surface > Misc. Opsi: Coverage, Strength, Darkening.
- Cermin tidak ikut mengering, tanpa riak saat tidak hujan. Mati = perilaku sama persis seperti v1.4.

## NEBULA REALISM v1.4 (awan lebih ringan + lebih tajam)
- Cloud Light Reuse (ON): pencahayaan dalam awan dihitung tiap 2 langkah ray, hasilnya dipakai ulang -> sekitar sepertiga lebih ringan, hampir tanpa beda visual.
- Sinar cahaya matahari dalam awan: erosi detail hanya di sampel pertama (1 tekstur lebih sedikit per sampel).
- Profil High: 32 -> 24 langkah ray, Ultra: 40 -> 32 (Cloud Cumulus Samples).
- Cloud Sharpness default 1.0 -> 1.5 (tepi lebih tegas).

## NEBULA REALISM v1.3
Perbaikan (awan)
- **Awan selalu bergerak**: angin awan NUBIS sekarang memakai detik nyata (`frameTimeCounter`), bukan waktu dunia. Sebelumnya awan diam kalau waktu dunia tidak berjalan dan hanya terlihat "jalan" saat karakter bergerak. Laju dikunci agar tidak ada lompatan pola saat `frameTimeCounter` melilit (3600 s).
- **Temporal awan ikut angin**: history awan di `Deferred2` digeser sesuai kecepatan angin. Sebelumnya history berbobot besar saat kamera diam menahan awan di tempat dan baru dibuang saat kamera bergerak.
Baru (cahaya)
- **Colored Block Light** (`lib/Lighting/ColoredBlocklight.glsl`): cahaya blok mengikuti warna sumbernya (lava oranye, obor jiwa biru, sea lantern sian, redstone merah, froglight, dst.), bukan satu warna global. Pencarian sumber screen-space; luminans tetap, hanya rona yang berganti. Sumber di balik dinding / di luar layar memakai warna global.
Perbaikan (noise GI)
- **SSGI Method 0 (gather)**: SSGI sekarang mengumpulkan `Steps x Rays` sampel tetap per piksel (spiral, diputar blue noise) menggantikan 1 sinar acak. Varians jauh lebih kecil. Metode lama tetap ada di `SSGI_METHOD 1`. Jika terlalu gelap/terang, atur SSGI Strength.
- **GI (RSM)**: dither memakai blue noise temporal (golden ratio) menggantikan white noise.
Baru (air)
- Gelombang ditulis ulang: jumlah komponen Gerstner (puncak runcing, lembah datar) 8/14/20 menurut Water Quality, tersebar dari swell ~40 blok sampai riak ~0.4 blok, arah mengikuti angin (spreading), dispersi air dalam + kapiler, normal analitik.
- **Tubuh air**: laut dalam = swell penuh; danau/genangan dangkal = tenang (hanya riak kecil); air miring (mengalir) mengalir searah kemiringan dan tanpa swell. Opsi `WATER_STREAM_FLOW` untuk memaksa air dangkal ikut mengalir (sungai vanilla datar, tidak ada data arah).
- **Whitecaps**, **Shoreline Waves** (ombak mengecil lalu pecah jadi pita busa di pantai), **Wave SSS** (cahaya menembus ujung gelombang tipis). Menu: Water > Ocean.
- Sudah ada sebelumnya dan tidak diubah: transparansi berdasar kedalaman (`WaterFog`) dan caustics (shadow pass).

## NEBULA REALISM v1.2
Baru (awan)
- **Cloud Sharpness**: tepi awan lebih tegas seperti foto cumulus (gradien kerapatan dinaikkan di tepi).
- **Cloud Noise Reduction**: history temporal dipertahankan saat kamera bergerak (awan jauh), sampel dihaluskan 4 tetangga, jitter ray dan noise cahaya dikurangi. 0 = mati.
- **Cumulus Tower Height** dan **Cloud Brightness**. Menu: Clouds (paling atas). Semua bernilai 1.0 = perilaku lama (kecuali Sharpness/Denoise default 1.0 yang aktif).

## NEBULA REALISM v1.1
Baru
- **Mirror Reflection (ON/OFF)**: air memantulkan block/pohon seperti cermin. Menu: Water > Appearance > *Mirror Reflection*. Opsi: Mirror Strength, Mirror Clarity, Mirror Ray Steps, Mirror on Glass and Ice.
- Mekanisme: permukaan air diratakan untuk arah pantulan (Clarity), pantulan minimum dinaikkan (Strength, Fresnel tidak lagi hampir nol saat melihat tegak lurus), dan ray SSR diperpanjang (Ray Steps). Berlaku juga untuk air LOD Distant Horizons.
- Matikan dengan menonaktifkan *Mirror Reflection*: perilaku kembali identik dengan v1.0.

## NEBULA REALISM v1.0
Baru
- `SunriseLook.glsl`: `SunriseSky`, `SunriseCloudGrade`, cincin halo; dipanggil di `Deferred0` (langit utama + awan) dan `Deferred1` (sky capture untuk pantulan air dan awan).
- Opsi `SUNRISE_LOOK`, `SUNRISE_INTENSITY`, `SUNSET_INTENSITY` (menu Atmospherics). Sunset mengatur kekuatan dan kejenuhan twilight sore (`TwilightSky`) dan emas sore (`DaySky`).
- Profile Potato / Low / Medium / High / Ultra / Cinematic (`shaders.properties`), ditulis lengkap tanpa pewarisan profile.
- Label menu: INFO = NEBULA REALISM; `NIGHT_BRIGHTNESS` tampil sebagai "Night Exposure".
Tidak berubah
- Semua pipeline Derivative / build sebelumnya (lihat `docs/OCEAN_WATER_CHANGES.md` untuk riwayat air dan awan NUBIS).
