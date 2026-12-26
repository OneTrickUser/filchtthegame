// Fell aus Schalen: Grundschicht + N versetzte Schalen, Haare per Zufallsraster in der Ruhelage (COLOR = Ruhelage).
shader_type spatial;
render_mode cull_back, depth_draw_opaque;

uniform float shell = 0.0;
uniform float fur_len = 0.017;
uniform vec3 col_a : source_color = vec3(0.47, 0.41, 0.35);
uniform vec3 col_b : source_color = vec3(0.19, 0.16, 0.14);
uniform vec3 col_light : source_color = vec3(0.66, 0.6, 0.53);
uniform float streifen = 1.0;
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

const vec3 EYE = vec3(0.0232, 0.3365, 0.2265);
void vertex() {
	rest = COLOR.rgb * extent + lo;
	vec3 m = vec3(abs(rest.x), rest.yz);
	float len = fur_len;
	len *= mix(1.0, 0.30, smoothstep(0.17, 0.215, rest.z));                       // Gesicht kurz
	len *= mix(0.35, 1.0, smoothstep(0.03, 0.15, rest.y));                        // Pfoten kurz
	len *= 1.0 + 0.6 * smoothstep(0.05, 0.0, length(m - vec3(0.03, 0.29, 0.15)) - 0.02);   // Backenbart / Halskrause
	len *= 1.0 + 0.9 * smoothstep(-0.18, -0.26, rest.z);                          // buschiger Schwanz
	len *= smoothstep(0.0095, 0.020, length(m - EYE)) * smoothstep(0.004, 0.012, length(m - vec3(0.0, 0.3145, 0.2475)));
	len *= mix(1.0, 0.35, smoothstep(0.365, 0.385, rest.y) * step(0.1, rest.z)) * mix(1.0, 0.0, smoothstep(0.392, 0.405, rest.y) * step(0.1, rest.z)); // Ohren
	len *= 0.75 + 0.5 * vnoise(rest * 60.0);
	vec3 comb = normalize(vec3(0.0, -0.45, -1.0)); comb -= NORMAL * dot(comb, NORMAL);
	VERTEX += NORMAL * len * shell * 0.85 + comb * len * shell * shell * 0.75;
	tipw = shell;
}

void fragment() {
	vec3 p = rest; vec3 m = vec3(abs(p.x), p.yz);
	float n = vnoise(p * 40.0) * 0.6 + vnoise(p * 130.0) * 0.4;
	float head = smoothstep(0.150, 0.175, p.z);
	float st = sin(p.z * 95.0 + (vnoise(p * 22.0) - 0.5) * 5.5 + abs(p.x) * 30.0 - p.y * 18.0);
	if (p.z < -0.18) { st = sin(length(p - vec3(0.0, 0.3, -0.3)) * 120.0); }
	if (p.y < 0.17 && p.z > -0.16) { st = sin(p.y * 130.0 + (n - 0.5) * 3.0); }
	float stripe = smoothstep(0.25, 0.8, st) * 0.8 * (1.0 - head);
	// Kopf: „M“ auf der Stirn, Wangenstreifen
	float fm = smoothstep(0.35, 0.8, sin(m.x * 330.0 + 1.2)) * smoothstep(0.345, 0.355, p.y) * step(0.16, p.z);
	float ck = smoothstep(0.4, 0.85, sin(p.y * 330.0 - m.x * 120.0)) * smoothstep(0.026, 0.036, m.x) * step(p.y, 0.335) * step(p.z, 0.222);
	stripe += head * (fm * 0.75 + ck * 0.6);
	float back = smoothstep(0.27, 0.31, p.y) * 0.4 * (1.0 - head);
	float belly = smoothstep(0.21, 0.17, p.y) * step(0.12, p.y) * smoothstep(0.045, 0.02, abs(p.x));
	belly = max(belly, smoothstep(0.018, 0.010, length((m - vec3(0.008, 0.302, 0.234)) * vec3(0.8, 1.0, 0.7))));   // Schnauze/Kinn hell
	belly = max(belly, smoothstep(0.045, 0.02, length(p - vec3(0.0, 0.265, 0.165))) * 0.8);                      // Kehle
	float ringe = smoothstep(0.0165, 0.0125, length(m - EYE)); float liner = smoothstep(0.0128, 0.0108, length(m - EYE));
	vec3 c = mix(col_a, col_b, clamp(stripe * streifen + back, 0.0, 1.0));
	c = mix(c, col_light, clamp(belly * 0.8 + ringe * 0.6, 0.0, 1.0));
	c = mix(c, vec3(0.02, 0.015, 0.012), liner);
	c = mix(c, vec3(0.05, 0.035, 0.03), smoothstep(0.0022, 0.0008, abs(p.x)) * step(0.236, p.z) * step(p.y, 0.311) * 0.8);     // Mundfalte
	c *= 0.8 + 0.4 * n;
	if (shell > 0.0) {
		// Strähnen: Haare stehen in kleinen Büscheln zusammen
		vec3 q = p * 1150.0 + (vnoise(p * 180.0) - 0.5) * 1.6 * shell;
		float h = hash(floor(q)); float cl = vnoise(p * 210.0);
		if (h * 0.75 + cl * 0.4 < shell * 0.92) { discard; }
		c *= mix(0.5, 1.2, shell);
	} else { c *= 0.45; }
	ALBEDO = c; ROUGHNESS = 0.85; SPECULAR = 0.18; BACKLIGHT = c * 0.35 * tipw;
	AO = mix(0.45, 1.0, shell); AO_LIGHT_AFFECT = 0.4;
}
