# clouds model — bedah kode awan Iterationt by Aether 3.2.0

Semua kode yang berhubungan dengan awan dari `iterationt_by_aether_3_2_0.zip`, dikumpulkan dan dikelompokkan. File di folder 1, 2 dan 4 adalah salinan utuh. File di folder 3, 5, 6, 7 adalah potongan, dan tiap file punya header yang menyebut file asli dan nomor barisnya.

Catatan: typo `Founctions` dan `COVERY` memang dari pack aslinya, jangan "dibetulkan" kalau mau ditempel balik.

## Isi folder

| Folder | File | Asal di pack | Fungsi |
|---|---|---|---|
| 1_inti_awan | NUBIS.glsl | Lib/IndividualFounctions/ | Awan volumetrik cumulus (raymarch 3D) + peta bayangan awan |
| 1_inti_awan | PlanarClouds.glsl | Lib/IndividualFounctions/ | Awan tipis 2D tinggi (lapisan cirrus di 6000 m) |
| 1_inti_awan | CloudShadow.glsl | Lib/IndividualFounctions/ | Baca peta bayangan awan ke dunia + bayangan global halus |
| 2_program_pass | deferred3.fsh/.vsh | shaders/ | Pass utama: gambar awan ke langit, ke sky image (pantulan), dan bikin peta bayangan awan |
| 2_program_pass | deferred4 & deferred5 | shaders/ | Blur Gaussian horizontal (4) dan vertikal (5) untuk peta bayangan awan |
| 3_setting | Settings_awan.glsl | Lib/Settings.glsl | Semua `#define` awan |
| 3_setting | shaders_properties_awan.txt | shaders.properties | Matikan awan vanilla, load tekstur noise 3D, menu slider |
| 3_setting | lang_*_awan.lang | lang/ | Nama opsi awan di menu (EN & ZH) |
| 4_tekstur_noise | CloudNoise_128_128_128.bin | texture/ | Noise 3D dasar 128³ RGBA → `colortex4` |
| 4_tekstur_noise | CloudNoise2_32_32_32.bin | texture/ | Noise 3D detail 32³ RGB → `colortex6` |
| 4_tekstur_noise | noise.png | texture/ | `noisetex`: curl noise awan volumetrik + seluruh noise PlanarClouds |
| 5_integrasi_snippet | composite.fsh_awan | composite.fsh | Bayangan awan ke terrain + skylight ikut coverage |
| 5_integrasi_snippet | composite2 / composite5 | shaders/ | Bayangan awan global ke fog, pantulan, refraksi air |
| 5_integrasi_snippet | CompositeVS_awan | Lib/Programs/ | Awan nutup matahari → lens flare/glare redup |
| 5_integrasi_snippet | VolumetricFog / Underwater | Lib/IndividualFounctions/ | Fog ikut bayangan & kecepatan angin awan |
| 5_integrasi_snippet | MotionBlur_awan | Lib/IndividualFounctions/ | Simpan nilai bayangan awan global yang dihaluskan |
| 5_integrasi_snippet | UniformDeclare_awan | Lib/ | `colortex4/6` jadi `sampler3D` |
| 5_integrasi_snippet | PrecomputedAtmosphere_GetSkyRadianceToPoint | Lib/BasicFounctions/ | Aerial perspective (awan jauh memudar ke warna langit) |
| 6_dependensi_helper | Utilities_helper_awan.glsl | Lib/Utilities.glsl | `saturate`, `curve`, `fsqrt`, `remapSaturate`, `RaySphereIntersection`, `MiePhaseFunction` |
| 7_end_dimension | EndSky_CloudFBM.glsl | Lib/IndividualFounctions/EndSky.glsl | Namanya "Cloud" tapi dipakai untuk piringan black hole di End, bukan awan langit |

## Alur render (urutan kerja)

1. **shaders.properties** — `clouds=off` mematikan awan kotak vanilla. Tekstur `.bin` di-load sebagai tekstur 3D ke `colortex4` dan `colortex6` khusus tahap deferred.
2. **deferred3.fsh** — hitung `cloudAltitude` (campur clear/hujan pakai `wetness`) dan `windDirection`. Untuk piksel langit (`depth == 1.0`): atmosfer → `NubisCumulus()` → `PlanarClouds()` → bintang/matahari/bulan diredupkan oleh `cloudTransmittance`. Hal yang sama diulang untuk *sky image* (panorama buat pantulan), dan alpha-nya menyimpan transmitansi awan. Kalau `CLOUD_SHADOW` aktif, peta bayangan awan ditulis ke pojok `colortex2.r` lewat `CloudShadowTex()`.
3. **deferred4 + deferred5** — blur peta bayangan tadi (hanya jalan kalau `CLOUD_SHADOW` aktif).
4. **composite.fsh** — `CloudShadowFromTex(worldPos)` memproyeksikan posisi blok ke arah matahari, baca peta bayangan, lalu kalikan ke sinar matahari.
5. **MotionBlur.glsl** — simpan bayangan awan di posisi kamera ke piksel `(40, layar.y-1)` secara halus, lalu dibaca `GetSmoothCloudShadow()` untuk fog di composite2/5.
6. **CompositeVS.glsl** — baca alpha sky image ke arah matahari, jadi `cloudVisibility` untuk lens flare/glare.

## Cara kerja NUBIS (awan volumetrik)

- **SampleDensity** — noise dasar `colortex4` (kanal yzw digabung jadi FBM, lalu dipakai untuk me-remap kanal x — pola khas Nubis Perlin-Worley) dibentuk oleh kurva tinggi (`shapeCurve`) supaya bawah datar dan atas membulat. Lalu dipotong noise coverage skala besar (`CLOUD_*_COVERY`). Kalau ada isinya, tepinya digerus curl noise + noise detail `colortex6`.
- **CloudLighting** — 5 langkah ke arah matahari (panjang mulai 28, ×1.5 tiap langkah) untuk hitung kepadatan yang menghalangi cahaya. Hamburan pakai Henyey-Greenstein g=0.7 (silver lining) dan g=0.2, ditambah cahaya langit ambient.
- **NubisCumulus** — awan di cangkang bola planet (ray-sphere intersection), jumlah langkah 12–20 × `CLOUD_QUALITY`, berhenti kalau transmitansi < 0.0001, lalu aerial perspective + fade jarak (`CLOUD_FADE`).

PlanarClouds memakai FBM 2D dengan rotasi golden angle, 4 langkah pencahayaan, fase Mie. Saat hujan dan volumetrik aktif, lapisan ini otomatis hilang (`cloudTransmittance *= 1.0 - wetness`).

## Mau ubah apa → edit di mana

| Mau ubah | Tempat |
|---|---|
| Tinggi & ketebalan | `CLOUD_CLEAR_ALTITUDE`, `CLOUD_CLEAR_THICKNESS` (dan versi `RAIN_`) |
| Banyak/sedikit awan | `CLOUD_CLEAR_COVERY` / `CLOUD_RAIN_COVERY` |
| Ukuran gumpalan | `CLOUD_CLEAR_SCALE`, `CLOUD_BASE_NOISE_SCALE` |
| Tepi lebih halus/kasar | `CLOUD_DETAILED_NOISE_STRENGTH`, `CLOUD_DETAILED_NOISE_SCALE` |
| Bentuk vertikal (bawah datar, atas bulat) | `shapeCurve` di `SampleDensity` (NUBIS.glsl) |
| Terang sisi kena matahari | `* 36.0` di `CloudLighting`, `CLOUD_CLEAR_SUNLIGHTING` |
| Terang bagian bawah | `CLOUD_BOTTOM_BRIGHTNESS`, `CLOUD_OUTSCATTER_FACTOR` |
| Silver lining / pinggiran bersinar | `HenyeyGreenstein(VdotL, 0.7)` di `CloudLighting` |
| Warna ambient awan | `* 0.35` pada `colorSkylight` di `CloudLighting` |
| Kecepatan & arah angin | `CLOUD_SPEED`, baris `wind` dan `windDirection` di deferred3.fsh (~baris 138–139) |
| Kualitas vs FPS | `CLOUD_QUALITY`, rumus `marchingSteps` di `NubisCumulus` |
| Awan tipis atas | `PC_COVERAGE`, `PC_NOISE_SCALE`, `PC_ALTITUDE` |
| Bayangan awan | `CLOUD_SHADOW_RANGE`, `CLOUD_SHADOWTEX_SIZE`, `RAIN_SHADOW` |

## Kalau mau dipindah ke shader lain

Folder ini bukan shader pack yang bisa langsung jalan. Kode awan masih butuh dari pack asli:

- Variabel dari vertex shader (`CompositeVS.glsl`): `worldShadowVector`, `worldSunVector`, `worldMoonVector`, `colorShadowlight`, `colorSkylight`.
- Seluruh `PrecomputedAtmosphere.glsl` beserta `texture/AtmoData_620_540_440_n4.bin` (34 MB, tidak disertakan karena itu data atmosfer langit, bukan awan) — dibutuhkan `GetSkyRadianceToPoint` dan `atmosphereModel_bottom_radius`.
- `TemporalNoise.glsl` untuk `BlueNoiseTemproal()` dan `bayer64()` di `Utilities.glsl` (dither langkah raymarch).
- Uniform standar OptiFine/Iris: `cameraPosition`, `frameTimeCounter`, `wetness`, `screenSize`, `pixelSize`.

`CLOUD_LOCAL_LIGHTING` di PrecomputedAtmosphere tidak pernah di-define di mana pun, jadi cabang itu mati.
