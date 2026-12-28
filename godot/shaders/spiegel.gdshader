// Echter Wandspiegel: zeigt das Bild der gespiegelten Kamera (scripts/spiegel.gd), leicht getönt, mit blinden Flecken am Rand.
shader_type spatial;
render_mode unshaded, fog_disabled;
uniform sampler2D bild : source_color, filter_linear, repeat_disable;
uniform vec4 fenster = vec4(0.0, 0.0, 1.0, 1.0);   // x0, y0, Breite, Höhe des Spiegelstreifens in Weltkoordinaten
uniform float an = 0.0;
uniform mat3 dreh = mat3(1.0);                     // Welt → Raum des Spiegels
varying vec3 welt;
float r(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(r(i), r(i + vec2(1, 0)), f.x), mix(r(i + vec2(0, 1)), r(i + vec2(1, 1)), f.x), f.y); }
void vertex() { welt = dreh * (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 uv = vec2((welt.x - fenster.x) / fenster.z, 1.0 - (welt.y - fenster.y) / fenster.w);
	uv += (vec2(n(welt.xy * 9.0), n(welt.yx * 9.0 + 7.0)) - 0.5) * vec2(0.0006, 0.004);
	vec3 c = texture(bild, uv).rgb * vec3(0.90, 0.93, 0.90);
	float fleck = smoothstep(0.62, 0.9, n(welt.xy * 14.0) * 0.6 + n(welt.xy * 47.0) * 0.4);
	c = mix(c, vec3(0.05, 0.045, 0.035), fleck * 0.55);
	ALBEDO = mix(vec3(0.06, 0.055, 0.05), c, an) + vec3(0.006);
}
