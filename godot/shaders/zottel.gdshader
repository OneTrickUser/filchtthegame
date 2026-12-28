// Zottelfell in Schalen (Fluffy): next_pass-Kette, schale 0 = Haut … 1 = Haarspitze. Länge, Strich und Farbe hängen an der Körperstelle.
shader_type spatial;
uniform int teil = 0;                     // 0 Körper, 1 Kopf, 2 Unterkiefer, 3 Lid
uniform float schale = 0.0;
varying vec3 p0;
varying vec3 n0;
float h3(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float n3(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h3(i), h3(i + vec3(1,0,0)), f.x), mix(h3(i + vec3(0,1,0)), h3(i + vec3(1,1,0)), f.x), f.y), mix(mix(h3(i + vec3(0,0,1)), h3(i + vec3(1,0,1)), f.x), mix(h3(i + vec3(0,1,1)), h3(i + vec3(1,1,1)), f.x), f.y), f.z); }
float laenge(vec3 p) {
	if (teil == 0) { return mix(0.028, 0.15, smoothstep(0.20, 0.60, p.y)) * smoothstep(0.0, 0.10, p.y); }
	if (teil == 1) {
		float l = mix(0.12, 0.014, smoothstep(0.15, 0.80, p.z));
		l *= smoothstep(0.055, 0.11, distance(vec3(abs(p.x), p.y, p.z), vec3(0.150, 0.215, 0.965)));      // Augen frei
		return l * smoothstep(0.08, 0.15, distance(p, vec3(0.0, 0.115, 1.455)));                          // Nase frei
	}
	return teil == 2 ? 0.035 * smoothstep(-0.03, -0.08, p.y) : 0.0;
}
vec3 strich(vec3 p) {
	if (teil == 0) { return p.z < 0.5 ? vec3(p.x * 0.35, -0.55, -0.9) : (p.y < 0.5 ? vec3(0.0, -0.3, 0.9) : vec3(p.x * 0.3, -0.7, -0.6)); }
	return vec3(p.x * 0.5, -0.45, -0.9);
}
void vertex() {
	p0 = VERTEX; n0 = NORMAL;
	float l = laenge(p0) * smoothstep(34.0, 16.0, length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz));
	l *= 0.65 + 0.7 * n3(p0 * 5.0);
	vec3 zug = strich(p0) + (vec3(n3(p0 * 7.0), n3(p0 * 7.0 + 31.0), n3(p0 * 7.0 + 57.0)) - 0.5) * 1.5;      // Strähnen fallen durcheinander
	zug = normalize(zug - NORMAL * dot(zug, NORMAL) + vec3(0.0001));
	VERTEX += NORMAL * l * schale * 0.62 + zug * l * schale * schale * 0.95;
	NORMAL = normalize(NORMAL + zug * schale * 0.45);
}
void fragment() {
	float straehne = n3(p0 * 34.0);
	float fein = h3(floor(p0 * 210.0));
	float hoehe = straehne * 0.62 + fein * 0.52;            // so weit reicht das Haar an dieser Stelle
	if (schale > 0.0 && hoehe < schale * 0.96 + 0.02) { discard; }
	float fleck = n3(p0 * 2.6);
	vec3 c = mix(vec3(0.014, 0.010, 0.008), vec3(0.052, 0.033, 0.021), fleck * 0.6 + straehne * 0.4);
	c = mix(c, vec3(0.080, 0.054, 0.034), smoothstep(-0.2, -0.8, n0.y) * 0.5);                                // Bauch und Kehle heller
	if (teil == 1) { c = mix(c, vec3(0.008, 0.007, 0.007), smoothstep(0.80, 1.05, p0.z) * 0.85); }           // dunkle Maske
	if (teil == 2) { c = mix(c, vec3(0.008, 0.007, 0.007), smoothstep(0.15, 0.35, p0.z) * 0.8); }
	if (teil == 3) { c *= 0.45; }
	c *= mix(0.30, 1.45, schale) * (0.8 + 0.4 * fein);
	if (schale == 0.0 && teil != 3) { c *= mix(1.0, 2.6, smoothstep(0.05, 0.02, laenge(p0))); }              // wo das Haar kurz ist, kein schwarzer Grund
	ALBEDO = c;
	ROUGHNESS = 0.82; SPECULAR = 0.30; RIM = 0.08; RIM_TINT = 0.8;
	AO = mix(0.35, 1.0, schale);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(vec3(n3(p0 * 60.0), n3(p0 * 60.0 + 9.0), n3(p0 * 60.0 + 17.0)) - 0.5, 0.0)).xyz * 0.7);
}
