// ============================================================
// SUMBER : shaders/Lib/UniformDeclare.glsl
// ISI    : colortex4/colortex6 jadi sampler3D saat COLORTEX_CLOUDNOISE
// Potongan kode (bukan file utuh). Nomor baris = baris asli.
// ============================================================

// ---------- baris 74-80 ----------
#ifdef COLORTEX_CLOUDNOISE
	uniform sampler3D colortex4;
	uniform sampler3D colortex6;
#else
	uniform sampler2D colortex4;
	uniform sampler2D colortex6;
#endif
