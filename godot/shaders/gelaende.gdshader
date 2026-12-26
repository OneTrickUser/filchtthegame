// Großes Gelände: Gras auf Flachem, Fels an steilen und hohen Stellen, Erde/Kies unten und nach Vertexfarbe G; Schnee über schnee_y
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D gras : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gras_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D fels : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D fels_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D erde : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 gras_tint : source_color = vec3(1.0);
uniform vec3 gras_tint2 : source_color = vec3(1.0);
uniform vec3 fels_tint : source_color = vec3(1.0);
uniform vec3 erde_tint : source_color = vec3(1.0);
uniform float fels_scale = 0.05;
uniform float steil = 0.72;       // Normalen-y, unter der Fels beginnt
uniform float schnee_y = 9999.0;
global uniform float nass;
varying vec3 wp;
varying vec3 wn;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec3 n = normalize(wn);
	float b = vn(wp.xz * 0.021) * 0.5 + vn(wp.xz * 0.083) * 0.3 + vn(wp.xz * 0.37) * 0.2;
	// zwei Kachelgrößen gegen sichtbare Wiederholung
	vec3 g = mix(texture(gras, wp.xz * 0.31).rgb, texture(gras, wp.zx * 0.053).rgb, 0.45) * mix(gras_tint, gras_tint2, smoothstep(0.35, 0.65, b)) * (0.72 + 0.56 * vn(wp.xz * 0.6));
	vec3 w = pow(abs(n), vec3(4.0)); w /= w.x + w.y + w.z;
	vec3 p = wp * fels_scale;
	vec3 f = (texture(fels, p.zy).rgb * w.x + texture(fels, p.xz).rgb * w.y + texture(fels, p.xy).rgb * w.z);
	f = mix(f, (texture(fels, p.zy * 4.3).rgb * w.x + texture(fels, p.xz * 4.3).rgb * w.y + texture(fels, p.xy * 4.3).rgb * w.z), 0.4) * fels_tint;
	vec3 e = texture(erde, wp.xz * 0.27).rgb * erde_tint * (0.75 + 0.5 * vn(wp.xz * 0.9));
	float kf = smoothstep(steil + 0.1, steil - 0.06, n.y + (b - 0.5) * 0.3);
	float ke = smoothstep(0.35, 0.65, COLOR.g + (vn(wp.xz * 0.45) - 0.5) * 0.5);
	vec3 a = mix(mix(g, e, ke), f, kf);
	float ks = smoothstep(schnee_y - 12.0, schnee_y + 14.0, wp.y + (b - 0.5) * 50.0) * smoothstep(0.35, 0.65, n.y);
	a = mix(a, vec3(0.62, 0.65, 0.72), ks);
	ALBEDO = a;
	float na = nass * (wp.y < -250.0 ? 1.0 : 0.6) * (1.0 - ks);
	ALBEDO = a * (1.0 - na * 0.34);
	ROUGHNESS = mix(0.95, 0.55, na * (1.0 - kf * 0.3)); SPECULAR = mix(0.2, 0.42, na);
	vec3 nt = texture(gras_n, wp.xz * 0.31).xyz * 2.0 - 1.0;
	vec3 nf = (texture(fels_n, p.zy).xyz * w.x + texture(fels_n, p.xz).xyz * w.y + texture(fels_n, p.xy).xyz * w.z) * 2.0 - 1.0;
	vec3 d = mix(vec3(nt.x, 0.0, -nt.y) * 0.6, vec3(nf.x, nf.y * 0.5, -nf.y) * 1.3, max(kf, ks * 0.4));
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(n + d), 0.0)).xyz);
}
