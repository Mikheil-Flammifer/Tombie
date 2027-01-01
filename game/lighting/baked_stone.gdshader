shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, diffuse_lambert;

// The vertex colors carry torchlight, including the diffuse bounce, from Cycles.
// Keep the live response low so a passing light never erases the carved detail.
void fragment() {
	vec3 stone = COLOR.rgb;
	EMISSION = stone * 0.70;
	ALBEDO = stone * 0.53;
}
