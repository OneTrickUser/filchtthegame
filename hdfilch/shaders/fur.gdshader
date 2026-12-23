// Fell aus Schalen: Grundschicht + N versetzte Schalen, Haare per Zufallsraster in der Ruhelage (COLOR = Ruhelage).
shader_type spatial;
render_mode cull_back, depth_draw_opaque;

uniform float shell = 0.0;
uniform float fur_len = 0.013;
uniform vec3 col_a : source_color = vec3(0.47, 0.41, 0.35);
uniform vec3 col_b : source_color = vec3(0.19, 0.16, 0.14);
uniform vec3 col_light : source_color = vec3(0.66, 0.6, 0.53);
uniform vec3 extent = vec3(0.24, 0.51, 0.8);
uniform vec3 lo = vec3(-0.12, -0.01, -0.5);
varying vec3 rest;
varying float tipw;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.71, 0.113, 0.419));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}
float vnoise(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1,0,0)), f.x), mix(hash(i + vec3(0,1,0)), hash(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(hash(i + vec3(0,0,1)), hash(i + vec3(1,0,1)), f.x), mix(hash(i + vec3(0,1,1)), hash(i + vec3(1,1,1)), f.x), f.y), f.z);
}

void vertex() {
	rest = COLOR.rgb * extent + lo;
	float len = fur_len;
	// kurzes Fell an Gesicht und Pfoten, länger am Schwanz
	if (rest.z > 0.17 || rest.y < 0.07) { len *= 0.5; }
	if (rest.z < -0.2) { len *= 1.5; }
	VERTEX += NORMAL * len * shell;
	VERTEX.y -= shell * shell * len * 0.3;
	tipw = shell;
}

void fragment() {
	vec3 p = rest;
	float n = vnoise(p * 40.0) * 0.6 + vnoise(p * 120.0) * 0.4;
	// Tabby-Streifen quer zum Körper + Ringe am Schwanz + dunkler Rücken
	float st = sin(p.z * 70.0 + (n - 0.5) * 5.0 + abs(p.x) * 25.0);
	if (p.z < -0.18) { st = sin(length(p - vec3(0.0, 0.3, -0.3)) * 120.0); }
	float stripe = smoothstep(0.1, 0.7, st) * 0.75;
	float back = smoothstep(0.24, 0.31, p.y) * 0.35;
	float belly = smoothstep(0.22, 0.16, p.y) * step(0.07, p.y) * step(abs(p.x), 0.05) * step(p.z, 0.12) * step(-0.14, p.z);
	vec3 c = mix(col_a, col_b, clamp(stripe + back, 0.0, 1.0));
	c = mix(c, col_light, belly * 0.7);
	c *= 0.85 + 0.3 * n;
	if (shell > 0.0) {
		float h = hash(floor(p * 1300.0));
		if (h < shell * 0.95) { discard; }
		c *= mix(0.55, 1.15, shell);
	} else {
		c *= 0.5;
	}
	ALBEDO = c;
	ROUGHNESS = 0.8;
	SPECULAR = 0.25;
	BACKLIGHT = c * 0.4 * tipw;
}
