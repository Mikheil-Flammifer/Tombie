shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, blend_add, depth_draw_never, fog_disabled;

// One quad combines the fire and its local glow. Keep the flame upright.
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(INV_VIEW_MATRIX[0].xyz, 0.0),
		vec4(0.0, 1.0, 0.0, 0.0), vec4(INV_VIEW_MATRIX[2].xyz, 0.0), MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = (UV - vec2(0.5, 0.625)) * vec2(2.0, -2.0);
	float t = TIME * 4.0 + MODEL_MATRIX[3].z + MODEL_MATRIX[3].x * 9.0;
	float h = p.y * (1.56 + 0.11 * sin(1.8 * t));
	float x = p.x + h * (0.069 * sin(t - h * 6.0) + 0.04 * cos(t * 1.7));
	float edge = abs(x) + 0.225 * h;
	float fire = (1.0 - smoothstep(0.17, 0.24, edge)) * smoothstep(-0.04, 0.03, p.y);
	float core = 1.0 - smoothstep(0.07, 0.16, edge);
	float glow = max(0.0, 1.0 - length(p - vec2(0.0, 0.21)));
	ALBEDO = mix(vec3(0.63, 0.24, 0.035), vec3(0.79, 0.57, 0.27), core) * fire
		+ vec3(0.37, 0.16, 0.043) * glow * glow * glow;
	ALPHA = 1.0;
}
