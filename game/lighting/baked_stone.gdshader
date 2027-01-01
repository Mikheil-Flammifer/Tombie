shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, diffuse_lambert;

// Packed linear data. Red stores surface wear and green/blue encode the slope.
uniform sampler2D sandstone : repeat_enable, filter_linear_mipmap;

varying float relief;

void vertex() {
	// Preserve visibility of floor seams and trap warnings on horizontal surfaces.
	relief = 1.0 - 0.61 * abs(NORMAL.y);
	// Vary the sample between successive 5 m sections without scrolling as the camera moves.
	UV += fract(MODEL_MATRIX[3].xz * vec2(0.19, 0.117) + MODEL_MATRIX[3].zx * 0.079);
}

void fragment() {
	vec3 detail = texture(sandstone, UV).rgb;
	float wear = clamp(1.0 + (detail.r - 0.5) * 1.5 * relief, 0.32, 1.5);
	vec3 stone = COLOR.rgb * wear;
	NORMAL_MAP = vec3(detail.gb, 1.0);
	NORMAL_MAP_DEPTH = 0.68 * relief;
	EMISSION = stone * 0.70;
	ALBEDO = stone * 0.53;
}
