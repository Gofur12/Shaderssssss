// ============================================================
// SUMBER : shaders/Lib/BasicFounctions/PrecomputedAtmosphere.glsl
// ISI    : Aerial perspective untuk awan (dipanggil NUBIS & PlanarClouds). CLOUD_LOCAL_LIGHTING tidak pernah di-define
// Potongan kode (bukan file utuh). Nomor baris = baris asli.
// ============================================================

// ---------- baris 428-493 ----------
vec3 GetSkyRadianceToPoint(
	vec3 camera,
	vec3 point,
	vec3 sun_direction,
	vec3 moon_direction,
	out vec3 transmittance
	){
		vec3 view_ray = normalize(point - camera);
		float r = length(camera);
		float rmu = dot(camera, view_ray);
		float distance_to_top_atmosphere_boundary = -rmu - sqrt(rmu * rmu - r * r + atmosphereModel_top_radius * atmosphereModel_top_radius);

		if (distance_to_top_atmosphere_boundary > 0.0){
			camera = camera + view_ray * distance_to_top_atmosphere_boundary;
			r = atmosphereModel_top_radius;
			rmu += distance_to_top_atmosphere_boundary;
		}

		float mu = rmu / r;
		float sun_mu_s = dot(camera, sun_direction) / r;
		float sun_nu = dot(view_ray, sun_direction);
		float moon_mu_s = dot(camera, moon_direction) / r;
		float moon_nu = dot(view_ray, moon_direction);
		float d = length(point - camera);

		#ifdef CLOUD_LOCAL_LIGHTING
			bool ray_r_mu_intersects_ground = RayIntersectsGround(r, mu);
		#else
			bool ray_r_mu_intersects_ground = false;
		#endif

		transmittance = GetTransmittance(r, mu, d, ray_r_mu_intersects_ground);

		vec3 sun_single_mie_scattering;
		vec3 sun_scattering = GetCombinedScattering(r, mu, sun_mu_s, sun_nu, ray_r_mu_intersects_ground, sun_single_mie_scattering);
		vec3 moon_single_mie_scattering;
		vec3 moon_scattering = GetCombinedScattering(r, mu, moon_mu_s, moon_nu, ray_r_mu_intersects_ground, moon_single_mie_scattering);

		float r_p = ClampRadius(sqrt(d * d + 2.0 * r * mu * d + r * r));
		float mu_p = (r * mu + d) / r_p;
		float sun_mu_s_p = (r * sun_mu_s + d * sun_nu) / r_p;
		float moon_mu_s_p = (r * moon_mu_s + d * moon_nu) / r_p;

		vec3 sun_single_mie_scattering_p;
		vec3 sun_scattering_p = GetCombinedScattering(r_p, mu_p, sun_mu_s_p, sun_nu, ray_r_mu_intersects_ground, sun_single_mie_scattering_p);
		vec3 moon_single_mie_scattering_p;
		vec3 moon_scattering_p = GetCombinedScattering(r_p, mu_p, moon_mu_s_p, moon_nu, ray_r_mu_intersects_ground, moon_single_mie_scattering_p);

		sun_scattering = sun_scattering - transmittance * sun_scattering_p;
		sun_single_mie_scattering = sun_single_mie_scattering - transmittance * sun_single_mie_scattering_p;
		moon_scattering = moon_scattering - transmittance * moon_scattering_p;
		moon_single_mie_scattering = moon_single_mie_scattering - transmittance * moon_single_mie_scattering_p;

		sun_single_mie_scattering = sun_single_mie_scattering * smoothstep(0.0, 0.01, sun_mu_s);
		moon_single_mie_scattering = moon_single_mie_scattering * smoothstep(0.0, 0.01, moon_mu_s);

		vec3 rayleigh = sun_scattering * RayleighPhaseFunction(sun_nu)
					 + moon_scattering * RayleighPhaseFunction(moon_nu) * NIGHT_BRIGHTNESS;

		vec3 mie = sun_single_mie_scattering * MiePhaseFunction(atmosphereModel_mie_phase_function_g, sun_nu)
				+ moon_single_mie_scattering * MiePhaseFunction(atmosphereModel_mie_phase_function_g, moon_nu) * NIGHT_BRIGHTNESS;

		rayleigh = mix(rayleigh, vec3(Luminance(rayleigh)) * atmosphereModel_solar_irradiance, wetness * 0.5);

		return (rayleigh + mie) * (1.0 - wetness * 0.4) * LMS;
}
