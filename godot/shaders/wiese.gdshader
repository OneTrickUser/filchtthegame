// Gräser und Blumen aus echter Geometrie: Farbe = Vertexfarbe, UV.x = Windanteil (0 Wurzel … 1 Spitze).
// Wächst am Rand der Reichweite weich ein und aus (jedes Büschel in anderer Entfernung) und biegt sich um Filchs Füße.
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec2 aus = vec2(16.0, 23.0);      // ausblenden von … bis
uniform vec2 ein = vec2(-2.0, -1.0);      // einblenden von … bis (Fernbüschel)
uniform vec3 wer = vec3(0.0, -9999.0, 0.0);
uniform float gras = 1.0;                 // 1: Farbe wechselt mit dem Boden, 0: Blumen
uniform float hell = 1.0;
global uniform float nass;
varying vec3 col;
varying float hoch;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	vec3 b = MODEL_MATRIX[3].xyz;
	float r = h2(b.xz * 3.7);
	float d = distance(b.xz, CAMERA_POSITION_WORLD.xz);
	float s = (1.0 - smoothstep(0.0, 1.0, (d - mix(aus.x, aus.y - 2.5, r)) / 2.5)) * smoothstep(0.0, 1.0, (d - mix(ein.x, ein.y, r)) / 2.0);
	vec3 p = (MODEL_MATRIX * vec4(VERTEX * s, 1.0)).xyz;
	float t = TIME;
	float boe = 0.35 + 0.65 * vn(b.xz * 0.11 - vec2(t * 0.55, t * 0.2));      // Böen ziehen über die Wiese
	float k = UV.x * (0.35 + 0.65 * UV.x) * s;
	vec2 w = vec2(0.10, 0.045) * boe + 0.022 * vec2(sin(t * 3.1 + b.x * 2.3 + r * 9.0), cos(t * 2.7 + b.z * 2.1 + r * 7.0)) * (0.4 + boe);
	p.xz += w * k; p.y -= dot(w, w) * k * 1.6;
	vec2 weg = p.xz - wer.xz; float nah = (1.0 - smoothstep(0.15, 0.75, length(weg))) * step(abs(b.y - wer.y), 1.2);
	p.xz += normalize(weg + vec2(0.0001)) * nah * 0.26 * UV.x; p.y -= nah * UV.x * 0.62 * max(0.0, p.y - b.y);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(p, 1.0)).xyz;
	float f = vn(b.xz * 0.021) * 0.5 + vn(b.xz * 0.083) * 0.3 + vn(b.xz * 0.37) * 0.2;      // dieselben Flecken wie im Boden
	vec3 c = COLOR.rgb;
	c *= mix(vec3(1.0), mix(vec3(0.86, 1.0, 0.72), vec3(1.30, 1.12, 0.80), smoothstep(0.35, 0.65, f)) * (0.78 + 0.44 * r), gras);
	col = c * hell; hoch = UV.x;
}
void fragment() {
	ALBEDO = col * (1.0 - nass * 0.25);
	ROUGHNESS = mix(0.72, 0.42, nass); SPECULAR = 0.22;
	NORMAL = normalize(mix(NORMAL * (FRONT_FACING ? 1.0 : -1.0), (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, 0.55));
	BACKLIGHT = col * 0.45 * hoch;
	AO = 0.35 + 0.65 * hoch; AO_LIGHT_AFFECT = 0.4;
}
