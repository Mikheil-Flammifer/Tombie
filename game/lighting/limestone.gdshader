shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

uniform sampler2D sandstone : repeat_enable, filter_linear_mipmap;

void fragment() {
	// The warden's vertex paint already includes occlusion in the carved folds.
	vec3 detail = texture(sandstone, UV).rgb;
	ALBEDO = COLOR.rgb * clamp(1.0 + (detail.r - 0.5) * 1.8, 0.48, 1.45);
	NORMAL_MAP = vec3(detail.gb, 1.0);
	NORMAL_MAP_DEPTH = 0.47;
}
