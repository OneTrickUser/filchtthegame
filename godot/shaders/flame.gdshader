// Fackelflamme: Billboard, additiv, flackernd
shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform float seed = 0.0;
uniform float strength = 1.6;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0, 0, 0), vec4(0, length(MODEL_MATRIX[1].xyz), 0, 0), vec4(0, 0, 1, 0), vec4(0, 0, 0, 1));
}
void fragment() {
	vec2 uv = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y); // x -1..1, y 0 (unten) .. 1 (oben)
	float t = TIME * 3.0 + seed;
	float n = noise(vec2(uv.x * 3.0, uv.y * 4.0 - t * 2.0)) - 0.5;
	float x = uv.x + n * 0.45 * uv.y;
	float w = mix(0.62, 0.02, pow(uv.y, 0.8));
	float body = smoothstep(w, w * 0.15, abs(x)) * smoothstep(0.0, 0.12, uv.y) * smoothstep(1.0, 0.55 + n * 0.3, uv.y);
	float core = smoothstep(w * 0.55, 0.0, abs(x)) * smoothstep(0.65, 0.1, uv.y);
	vec3 col = mix(vec3(1.0, 0.28, 0.04), vec3(1.0, 0.75, 0.3), body) + vec3(1.0, 0.95, 0.75) * core;
	ALBEDO = col * body * strength;
}
