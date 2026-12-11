#version 450 compatibility


flat out vec3 directIlluminance;
flat out vec3 skyIlluminance;

#include "/lib/Head/Common.inc"
#include "/lib/Head/Uniforms.inc"

void main() {
	gl_Position = vec4(gl_Vertex.xy * 2.0 - 1.0, 0.0, 1.0);

	directIlluminance = texelFetch(colortex5, ivec2(skyCaptureRes.x, 0), 0).rgb;
	skyIlluminance = texelFetch(colortex5, ivec2(skyCaptureRes.x, 1), 0).rgb;
}
