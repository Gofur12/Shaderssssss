// Dukungan Voxy (LOD) untuk pack ini. Kontrak: Voxy memanggil voxy_emitFragment() untuk tiap fragmen LOD,
// dan patch ini menulis ke g-buffer yang SAMA dengan gbuffers_terrain, supaya pencahayaan, bayangan, awan, kabut,
// SSGI, dan efek pack lainnya berlaku juga ke terrain LOD.
//   opaqueDrawBuffers [6, 7, 3]  ->  location 0 = colortex6 (albedo), 1 = colortex7 (lightmap + material ID), 2 = colortex3 (normal + specular)
// Uniform dan struct VoxyFragmentParameters disuntikkan Voxy; jangan dideklarasikan di sini.

layout(location = 0) out vec3 vxAlbedoData;
layout(location = 1) out vec3 vxLightData;
layout(location = 2) out vec4 vxNormalData;

vec2 vxEncodeNormal(in vec3 n) {
	n.xy /= abs(n.x) + abs(n.y) + abs(n.z);
	if (n.z <= 0.0) {
		n.xy = (vec2(1.0) - abs(n.yx)) * (step(0.0, n.xy) * 2.0 - 1.0);
	}
	return n.xy * 0.5 + 0.5;
}

float vxPackUnorm2x8(in vec2 xy) {
	return dot(floor(255.0 * xy + 0.5), vec2(1.0 / 65535.0, 256.0 / 65535.0));
}

void voxy_emitFragment(VoxyFragmentParameters parameters) {
	vec4 albedo = parameters.sampledColour * parameters.tinting;
	if (albedo.a < 0.1) discard;

	// normal dari indeks sisi (sumbu dunia), lalu ke ruang view seperti normal terrain biasa
	uint face = parameters.face;
	vec3 worldNormal = vec3(uint((face >> 1) == 2), uint((face >> 1) == 0), uint((face >> 1) == 1)) * (float(int(face) & 1) * 2.0 - 1.0);
	vec3 viewNormal = normalize(mat3(gbufferModelView) * worldNormal);

	// ID material = ID block.properties (customId sama dengan modelId Iris), sama seperti Terrain.vert
	uint materialID = uint(max(float(parameters.customId) - 1e4, 0.0));
	if (materialID > 0u) materialID = max(materialID, 6u);

	// lightMap dari Voxy berupa koordinat tekstur lightmap (0..1, dengan setengah texel); kembalikan ke 0..1 penuh
	vec2 lightmap = clamp((parameters.lightMap - 0.5 / 16.0) * (16.0 / 15.0), 0.0, 1.0);

	// subsurface scattering untuk tanaman dan daun (sama dengan Terrain.frag tanpa specular map)
	float subsurface = 0.0;
	if (materialID == 6u) subsurface = 0.45;
	if (materialID == 7u || materialID == 10u) subsurface = 0.7;

	vxAlbedoData = albedo.rgb;
	vxLightData = vec3(lightmap, (float(materialID) + 0.1) / 255.0);
	vxNormalData = vec4(vxEncodeNormal(viewNormal), vxPackUnorm2x8(vec2(0.0)), vxPackUnorm2x8(vec2(0.0, subsurface)));
}
