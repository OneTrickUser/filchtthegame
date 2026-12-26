// Das Dunkle Mal am Himmel: grüner Rauch in Schädelform, der wabert und an den Rändern verweht
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
uniform sampler2D bild : source_color, filter_linear_mipmap, repeat_disable;
uniform float staerke = 1.0;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { return vn(p) * 0.5 + vn(p * 2.1 + 3.0) * 0.28 + vn(p * 4.3 + 9.0) * 0.15 + vn(p * 8.9) * 0.07; }
void fragment() {
	vec2 w = vec2(fbm(UV * 5.0 + vec2(TIME * 0.11, TIME * 0.17)), fbm(UV * 5.0 + vec2(7.0 - TIME * 0.13, TIME * 0.2))) - 0.5;
	vec2 uv = (UV - 0.5) * 1.12 + 0.5 + w * 0.035;
	float v = texture(bild, uv).a;
	float fahne = texture(bild, uv + vec2(w.x * 0.10, 0.045 + w.y * 0.06)).a;       // aufsteigender Rauch
	float rauch = fbm(UV * 9.0 + vec2(0.0, TIME * 0.35));
	float g = v * (0.55 + 0.75 * rauch) + fahne * rauch * 0.35;
	ALBEDO = mix(vec3(0.03, 0.55, 0.12), vec3(0.45, 1.0, 0.45), clamp(g * 1.1, 0.0, 1.0)) * g * 1.9 * staerke;
	ALPHA = clamp(g * staerke, 0.0, 1.0);
}
