// Biegsame lange Dinge (Angelrute, Krakenarm): Krümmung entlang +y in Richtung +z, dazu eine seitliche Welle
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform float laenge = 3.2;
uniform float k0 = 0.0;            // Krümmung am Fuß (1/m)
uniform float k1 = 0.0;            // zusätzlich zur Spitze hin
uniform float hoch = 2.0;
uniform float welle = 0.0;
uniform float tempo = 1.6;
uniform vec3 farbe : source_color = vec3(0.3, 0.18, 0.08);
uniform vec3 farbe2 : source_color = vec3(0.2, 0.1, 0.05);
uniform float rau = 0.4;
uniform float haut = 0.0;          // 1 = Krakenhaut (Flecken, nass)
uniform sampler2D narbe : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D fleck : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 ort;
void vertex() {
	ort = VERTEX;
	float y = max(VERTEX.y, 0.0); float a = 0.0; vec2 p = vec2(min(VERTEX.y, 0.0), 0.0); float dy = y / 20.0;
	for (int i = 0; i < 20; i++) { float t = (float(i) + 0.5) * dy / laenge; a += (k0 + k1 * pow(t, hoch) + welle * 0.55 * sin(t * 7.0 - TIME * tempo) * t) * dy; p += vec2(cos(a), sin(a)) * dy; }
	float s = sin(a), c = cos(a); float t2 = y / laenge;
	VERTEX = vec3(VERTEX.x + welle * laenge * 0.16 * t2 * sin(t2 * 5.0 - TIME * tempo * 0.8), p.x - VERTEX.z * s, p.y + VERTEX.z * c);
	NORMAL = vec3(NORMAL.x, NORMAL.y * c - NORMAL.z * s, NORMAL.y * s + NORMAL.z * c);
	TANGENT = vec3(TANGENT.x, TANGENT.y * c - TANGENT.z * s, TANGENT.y * s + TANGENT.z * c); BINORMAL = normalize(cross(NORMAL, TANGENT));
}
void fragment() {
	ALBEDO = farbe; ROUGHNESS = rau;
	if (haut > 0.5) {
		vec2 uv = vec2(UV.x * 2.0, UV.y * 9.0); float f = texture(fleck, uv * 0.6).g; float g = texture(fleck, uv * 2.3 + 0.37).g;
		float unten = smoothstep(0.62, 1.0, cos(UV.x * 6.28318));      // Saugnapfseite heller
		vec3 c = mix(farbe2, farbe, smoothstep(0.25, 0.62, f * 0.7 + g * 0.3)); ALBEDO = mix(c, vec3(0.50, 0.30, 0.24), unten * 0.75);
		NORMAL_MAP = texture(narbe, uv * 1.6).rgb; NORMAL_MAP_DEPTH = 0.9; ROUGHNESS = mix(0.16, 0.42, g); SPECULAR = 0.75; CLEARCOAT = 0.6; CLEARCOAT_ROUGHNESS = 0.12; RIM = 0.25;
	}
}
