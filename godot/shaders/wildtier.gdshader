// Hase und Fuchs: Fellfarbe nach Körperstelle, Beine, Kopf und Schwanz bewegt der Shader
shader_type spatial;
uniform int art = 0;                      // 0 Hase, 1 Fuchs, 2 Niffler (Fell), 3 Niffler (Haut), 4 Niffler (Auge)
uniform float schale = 0.0;               // Fellschalen (next_pass): 0 Haut … 1 Haarspitze
uniform float fell = 0.0;                 // Haarlänge
uniform vec4 bein = vec4(0.17, 0.09, -0.12, 0.0);      // Hüfthöhe, z vorn, z hinten
uniform vec3 hals = vec3(0.23, 0.13, 0.07);            // y, z, Übergang
instance uniform float phase = 0.0;
instance uniform float gang = 0.0;        // Schrittweite
instance uniform float hop = 0.0;         // 0 Trab, 1 Sprünge
instance uniform vec2 kopf = vec2(0.0);   // nicken, drehen
varying vec3 p0;
varying vec3 n0;
float h3(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float n3(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h3(i), h3(i + vec3(1,0,0)), f.x), mix(h3(i + vec3(0,1,0)), h3(i + vec3(1,1,0)), f.x), f.y), mix(mix(h3(i + vec3(0,0,1)), h3(i + vec3(1,0,1)), f.x), mix(h3(i + vec3(0,1,1)), h3(i + vec3(1,1,1)), f.x), f.y), f.z); }
mat2 dreh(float a) { return mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))); }
void vertex() {
	p0 = VERTEX; n0 = NORMAL;
	vec3 v = VERTEX;
	float vorn = step((bein.y + bein.z) * 0.5, v.z);
	float hz = mix(bein.z, bein.y, vorn);
	float w = smoothstep(bein.x, bein.x * 0.45, v.y) * (1.0 - smoothstep(0.10, 0.16, abs(v.z - hz)) * step(0.3, v.y));
	float off = mix(PI * abs(step(0.0, v.x) - vorn), vorn * 2.3, hop);
	float a = gang * sin(phase + off) * w;
	vec2 q = dreh(a) * vec2(v.z - hz, v.y - bein.x);
	v.z = hz + q.x; v.y = bein.x + q.y + max(0.0, cos(phase + off)) * gang * bein.x * 0.5 * smoothstep(bein.x * 0.8, 0.0, p0.y);
	v.y += hop * gang * 0.10 * sin(phase + 1.0 + p0.z * 7.0) * (1.0 - w) * bein.x * 2.0 + (1.0 - hop) * gang * 0.012 * sin(phase * 2.0) * (1.0 - w);
	float k = smoothstep(hals.y - hals.z, hals.y + hals.z, p0.z) * smoothstep(hals.x - hals.z * 1.6, hals.x, p0.y);
	vec3 u = v - vec3(0.0, hals.x, hals.y);
	u.zy = dreh(-kopf.x * k) * u.zy; u.xz = dreh(-kopf.y * k) * u.xz;
	v = u + vec3(0.0, hals.x, hals.y);
	if (art == 1) { float s = smoothstep(-0.28, -0.7, p0.z); v.x += s * 0.07 * sin(TIME * 2.3 + p0.z * 5.0 + phase * 0.5); v.y += s * gang * 0.16; }
	if (schale > 0.0) {                     // Haare: nach außen und nach hinten gekämmt, im Gesicht und an den Pfoten kurz
		float l = fell;
		if (art == 2) { l *= mix(1.0, 0.35, smoothstep(0.10, 0.17, p0.z)) * smoothstep(0.012, 0.06, p0.y); }
		else {                              // Beine und Gesicht kurz, Lunte buschig; in der Ferne glatt
			l *= mix(0.25, 1.0, smoothstep(bein.x * 0.7, bein.x * 1.1, p0.y + smoothstep(-0.30, -0.40, p0.z))) * mix(1.0, 0.28, smoothstep(hals.y + 0.04, hals.y + 0.12, p0.z));
			if (art == 1) { l *= mix(1.0, 1.9, smoothstep(-0.33, -0.48, p0.z)); }
			else { l *= mix(1.0, 0.2, smoothstep(0.29, 0.33, p0.y)); }
			l *= smoothstep(0.010, 0.028, distance(vec3(abs(p0.x), p0.y, p0.z), art == 1 ? vec3(0.032, 0.553, 0.392) : vec3(0.036, 0.283, 0.185)));      // Augen frei
			l *= smoothstep(26.0, 9.0, length((MODELVIEW_MATRIX * vec4(v, 1.0)).xyz));
		}
		vec3 zug = vec3(0.0, -0.5, -1.0); zug -= NORMAL * dot(zug, NORMAL);
		v += NORMAL * l * schale * 0.8 + zug * l * schale * schale * 0.8;
	}
	VERTEX = v;
}
void fragment() {
	float r = n3(p0 * vec3(260.0, 160.0, 60.0)) * 0.6 + n3(p0 * 38.0) * 0.4;
	vec3 c;
	if (art == 1) {
		c = mix(vec3(0.21, 0.058, 0.014), vec3(0.38, 0.125, 0.034), r) * mix(0.72, 1.0, smoothstep(0.9, 0.2, n0.y));      // Rücken dunkler
		float weiss = max(smoothstep(-0.25, -0.7, n0.y) * step(0.30, p0.y) * step(-0.36, p0.z), smoothstep(0.012, -0.012, p0.y - 0.497 - abs(p0.x) * 0.5 + (r - 0.5) * 0.02) * smoothstep(0.29, 0.33, p0.z));
		weiss = max(weiss, smoothstep(0.058, 0.036, abs(p0.x) + (r - 0.5) * 0.02) * smoothstep(0.15, 0.22, p0.z) * smoothstep(0.33, 0.38, p0.y) * smoothstep(0.1, 0.4, n0.z) * step(p0.y, 0.53));      // Latz
		weiss = max(weiss, smoothstep(-0.60, -0.66, p0.z + (r - 0.5) * 0.06));
		c = mix(c, vec3(0.46, 0.41, 0.34) * (0.8 + 0.4 * r), weiss);
		float schwarz = max(smoothstep(0.22, 0.15, p0.y + (r - 0.5) * 0.05) * step(-0.42, p0.z), smoothstep(0.605, 0.63, p0.y) * step(n0.z, 0.2));
		c = mix(c, vec3(0.022, 0.016, 0.014), schwarz);
	} else {
		c = mix(vec3(0.10, 0.066, 0.036), vec3(0.27, 0.19, 0.11), r);
		c = mix(c, vec3(0.50, 0.45, 0.38), max(smoothstep(-0.1, -0.7, n0.y) * step(0.05, p0.y), smoothstep(-0.215, -0.235, p0.z)));
		c = mix(c, vec3(0.02), smoothstep(0.425, 0.44, p0.y));
	}
	if (art < 2 && fell > 0.0) {
		c *= 0.62 + 0.62 * schale;
		if (schale > 0.0) {
			float h = h3(floor(p0 * 700.0)); float b = n3(p0 * 130.0);
			if (h * 0.75 + b * 0.4 < schale * 0.9) { discard; }
		}
	}
	ROUGHNESS = 0.95; SPECULAR = 0.12;
	RIM = 0.35; RIM_TINT = 0.8;
	if (art == 2) {
		c = mix(vec3(0.010, 0.008, 0.014), vec3(0.048, 0.036, 0.050), r) * (0.45 + 0.9 * schale);
		c = mix(c, vec3(0.10, 0.085, 0.08) * (0.5 + 0.7 * schale), smoothstep(0.0, -0.8, n0.y) * 0.6);
		SPECULAR = 0.3; ROUGHNESS = 0.7;
		if (schale > 0.0) {
			float h = h3(floor(p0 * 1000.0)); float b = n3(p0 * 190.0);
			if (h * 0.75 + b * 0.4 < schale * 0.9) { discard; }
		}
	} else if (art == 3) {
		c = mix(vec3(0.20, 0.12, 0.115), vec3(0.34, 0.21, 0.19), r) * mix(1.0, 0.75, smoothstep(0.24, 0.26, p0.z));
		ROUGHNESS = 0.38; SPECULAR = 0.5; RIM = 0.1;
	} else if (art == 4) {
		c = vec3(0.006); ROUGHNESS = 0.05; SPECULAR = 0.7; RIM = 0.0;
	}
	ALBEDO = c;
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(vec3(n3(p0 * 210.0), n3(p0 * 210.0 + 9.0), n3(p0 * 210.0 + 17.0)) - 0.5, 0.0)).xyz * (art >= 3 ? 0.06 : 0.45));
}
