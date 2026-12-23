// Läufer im Korridor: Feld mit Rautenmuster, Bordüren, abgetretene Mitte, Wollfasern (Normal aus wool_boucle).
shader_type spatial;
uniform sampler2D fibre_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D fibre_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float half_w = 1.1;
uniform vec3 field : source_color = vec3(0.32, 0.05, 0.05);
uniform vec3 field2 : source_color = vec3(0.2, 0.03, 0.04);
uniform vec3 border : source_color = vec3(0.07, 0.08, 0.16);
uniform vec3 gold : source_color = vec3(0.55, 0.38, 0.14);
varying vec3 wp;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float x = abs(wp.x) / half_w;           // 0 Mitte .. 1 Rand
	float z = wp.z;
	vec3 c = field;
	// Rautenfeld
	vec2 q = vec2(wp.x * 2.2, z * 1.1);
	float dia = abs(fract(q.x + q.y) - 0.5) + abs(fract(q.x - q.y) - 0.5);
	c = mix(c, field2, smoothstep(0.42, 0.46, dia));
	c = mix(c, gold * 0.7, smoothstep(0.06, 0.03, abs(dia - 0.62)) * 0.6);
	// Medaillons
	float m = length(vec2(wp.x, fract(z / 3.2 + 0.5) * 3.2 - 1.6) * vec2(1.0, 0.7));
	c = mix(c, border, smoothstep(0.42, 0.4, m) * (1.0 - smoothstep(0.3, 0.28, m)));
	c = mix(c, gold, smoothstep(0.2, 0.18, m) * 0.8);
	// Bordüren
	float b1 = step(0.78, x) * step(x, 0.95);
	c = mix(c, border, b1);
	float zig = abs(fract(z * 4.0) - 0.5) * 0.08;
	c = mix(c, gold, b1 * smoothstep(0.015, 0.0, abs(x - 0.865 - zig + 0.02)));
	c = mix(c, gold * 0.8, smoothstep(0.012, 0.0, abs(x - 0.76)) + smoothstep(0.012, 0.0, abs(x - 0.965)));
	// Abnutzung: Mitte heller/flacher, Fransen dunkler, Fleckigkeit
	float wear = (1.0 - smoothstep(0.0, 0.45, x)) * (0.55 + 0.45 * noise(vec2(z * 0.7, 3.0)));
	c = mix(c, c * 1.35 + vec3(0.04, 0.03, 0.02), wear * 0.45);
	c *= 0.8 + 0.4 * noise(wp.xz * 3.0);
	vec3 fa = texture(fibre_a, wp.xz * 2.5).rgb;
	c *= 0.75 + 0.5 * dot(fa, vec3(0.33));
	ALBEDO = c;
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
	NORMAL_MAP = texture(fibre_n, wp.xz * 2.5).rgb;
	NORMAL_MAP_DEPTH = 1.2 * (1.0 - wear * 0.6);
	BACKLIGHT = c * 0.1;
}
