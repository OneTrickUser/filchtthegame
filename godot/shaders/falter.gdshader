// Schmetterling und Fledermaus: Flügel schlagen um die Längsachse (UV.x: Vorzeichen = Seite, Betrag = Anteil)
shader_type spatial;
render_mode cull_disabled;
instance uniform float schlag = 0.0;      // Winkel in Radiant
uniform float rau = 0.8;
uniform float knick = 0.0;                // Fledermaus: Flügelspitzen ziehen nach
varying vec3 col;
void vertex() {
	float s = sign(UV.x), a = schlag * (knick > 0.0 ? 0.55 + 0.45 * abs(UV.x) : 1.0);
	if (UV.x != 0.0) { float l = abs(VERTEX.x); VERTEX = vec3(s * l * cos(a), VERTEX.y + l * sin(a), VERTEX.z - knick * abs(UV.x) * max(0.0, sin(a)) * 0.04); }
	col = COLOR.rgb;
}
void fragment() { ALBEDO = col; ROUGHNESS = rau; SPECULAR = 0.2; BACKLIGHT = col * 0.5; if (!FRONT_FACING) { NORMAL = -NORMAL; } }
