# Pengujian

## Sudah dilakukan (statis, di luar game)
- Semua `#include` di seluruh pack menunjuk ke file yang ada.
- `#if/#endif`, `{ }`, `( )`, `[ ]` seimbang pada file yang diubah. Satu pengecualian: `program/Deferred1.glsl` punya 21 `{` vs 20 `}` -- **sama persis dengan file aslinya** (kemungkinan karena cabang `#if`); bukan dari perubahan v1.0.
- Setiap opsi di keenam profile ada sebagai `#define`/`const` di pack, dan setiap nilai bertanda `=` termasuk daftar nilai yang diizinkan.
- Kunci bahasa untuk opsi baru dan keenam profile ada di `en_us.lang`.
- Port numerik `SunriseSky` (Python): 0 hasil NaN/negatif pada 25 sudut matahari x 19 elevasi x 25 azimut. `docs/` tidak memuat screenshot; `sunrise_palette_preview.png` hanya pratinjau warna dengan model kecerahan kasar, **bukan** tangkapan layar game.

## Belum dilakukan
Kompilasi GLSL di GPU, pemuatan Iris 1.7.6 / OptiFine, MobileGlues, Android, air, bawah air, siklus penuh, awan, DH, Voxy, profil performa.

## Daftar tes untukmu (berurutan)
1. Muat pack dengan preset **Low**. Kalau ada error, kirim teks lengkapnya.
2. `/time set 23000`, `/time set 0`, `/time set 500`, `/time set 1500`: cek sunrise (langit, awan bertepi emas, halo). Geser Sunrise Intensity 0 / 1 / 2.
3. `/time set 12000`, `13000`, `13500`: sunset dan twilight; geser Sunset Intensity.
4. Naikkan preset satu tingkat demi satu sambil lihat FPS.
5. Air + menyelam, hujan (`/weather rain`).

## Tes awan v1.6 (belum diuji di GPU, tolong dicoba)
1. Menu Clouds: pastikan **Volumetric Clouds ON** (di file pengaturan lama nilainya mati). Preset Medium atau High.
2. Lihat ke atas kepala: awan harus jarang dan tipis. Lihat ke arah ufuk: tumpukan cumulus penuh dengan bayangan berpita (gaya lukisan).
3. Gerak awan: diam di tempat 20 detik di resolusi render kecil (mis. 50%) dan di 100%. Awan harus bergeser jelas di keduanya. Jika terlalu cepat turunkan Clouds Speed (8 -> 4).
4. Noise: perhatikan awan dekat ufuk saat kamera berputar. Jika masih berbutir naikkan Cloud History Length (12 -> 16), jika terasa lengket / hantu turunkan (12 -> 8).
5. FPS: bandingkan dengan v1.5 di tempat dan arah pandang yang sama. Jika masih berat turunkan Cloud Cumulus Samples (20 -> 14) atau naikkan Temporal Upscaling (2 -> 3).
6. Hujan: awan tidak boleh kosong di atas kepala (efek tipis otomatis mengecil saat hujan).
