// LOD translusen (air, kaca, es) untuk Voxy.
// Urutan render Voxy: terrain vanilla -> Voxy opaque -> Voxy translucent -> baru stage Iris lain (deferred, gbuffers_water, composite).
// Jadi fragmen translusen LOD ditulis SEBELUM pipeline air pack ini (gbuffers_water + refraksi/pantulan di composite) berjalan, dan
// pipeline itu tidak bisa dipakai untuk LOD. Sebagai gantinya, air/kaca LOD dicampur (alpha blend) ke albedo dasar LOD
// (colortex6, buffer yang sama dengan voxy_opaque) memakai warna tekstur x tint biome. Dasar laut tetap terlihat samar di bawahnya, dan
// seluruh pencahayaan, bayangan, awan, kabut, dan SSGI pack berlaku seperti pada terrain LOD biasa.
// Tidak ada gelombang, pantulan, atau refraksi pada air LOD (hanya air dekat yang pakai pipeline air penuh).
// Blending diatur di voxy.json ("blending"): SRC_ALPHA ONE_MINUS_SRC_ALPHA untuk RGB, alpha buffer tidak diubah.

layout(location = 0) out vec4 vxTranslucentAlbedo;

void voxy_emitFragment(VoxyFragmentParameters parameters) {
	vec4 color = parameters.sampledColour * parameters.tinting;

	// ID material = ID block.properties (customId sama dengan modelId Iris); air = 17
	uint materialID = uint(max(float(parameters.customId) - 1e4, 0.0));

	float alpha = color.a;
	if (materialID == 17u) {
		// air LOD: cukup pekat supaya danau/laut terbaca dari jauh, dasar tetap samar terlihat
		alpha = max(alpha, 0.8);
	}
	if (alpha < 0.02) discard;

	vxTranslucentAlbedo = vec4(color.rgb, alpha);
}
