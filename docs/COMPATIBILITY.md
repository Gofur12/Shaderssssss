# Kompatibilitas dan batasan (apa adanya)

**Belum ada yang diuji di GPU / Iris / MobileGlues pada build ini.** Tabel ini dari pembacaan kode, bukan hasil uji.

| Target | Status |
|---|---|
| Iris 1.7.6 | Dasar kode dibuat untuk Iris; perubahan v1.0 kecil dan tidak menambah fitur Iris baru. Belum dimuat. |
| MobileGlues / Android | Jalur compute shader dimatikan sejak v2 (`COMPUTE_FILTERS` mati). Preset Potato-Medium menurunkan sampel/shadow. Belum diuji di Poco X3 Pro. |
| OptiFine | Tidak ada build terpisah. Pack memakai tekstur 3D, uniform kustom dan jalur Iris; **kemungkinan tidak jalan penuh**. Tidak diuji. |
| Sodium | Lewat Iris; tidak diuji. |
| Distant Horizons | Program `dh_*` ada; `DH_SHADOW` mati secara default. Tidak diuji. |
| Voxy | `voxy.json`, `voxy_opaque/translucent.glsl`, `VOXY_FALLBACK` ada. Air/kaca LOD diblend ke albedo LOD (tanpa gelombang/pantulan). Kompatibilitas penuh **tidak** diklaim. |
| MC 1.21.x | Hanya 1.20.1 yang menjadi acuan pengguna; versi lain belum divalidasi. |

Hal di spesifikasi yang **tidak** ada atau hanya aproksimasi
- Tidak ada path tracing sungguhan: SSR/SSGI satu pantulan di ruang layar + GI berbasis shadow map (`GI_ENABLED`, berat).
- Tidak ada build terpisah per renderer; hanya satu pack dengan preset.
- Screenshot sunrise/noon/sunset/twilight/malam/air/bawah air: **belum ada** (tidak bisa dirender di lingkungan pembuatan).
- Profil performa nyata: belum ada.

Lisensi: dasar kode *Derivative* (HaringPro, All Rights Reserved). Build pribadi saja.
