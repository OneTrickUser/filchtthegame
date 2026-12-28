// Schlagende Flügel der Schlüssel: alles neben der Achse (x) klappt auf und ab, jede Instanz in ihrem eigenen Takt (INSTANCE_CUSTOM.x), matt = lahm (y)
shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform float tempo = 17.0;
uniform vec3 farbe : source_color = vec3(1.0);
void vertex() {
	float w = sin(TIME * tempo * (0.85 + 0.3 * INSTANCE_CUSTOM.x) + INSTANCE_CUSTOM.x * 40.0) * mix(0.85, 0.25, INSTANCE_CUSTOM.y) + 0.12;
	float s = sign(VERTEX.x);
	float r = abs(VERTEX.x);
	w *= 0.7 + 3.0 * r;
	float hoch = VERTEX.y;
	VERTEX.x = s * (r * cos(w) - hoch * sin(w));
	VERTEX.y = r * sin(w) + hoch * cos(w);
	NORMAL = normalize(vec3(NORMAL.x - s * sin(w) * NORMAL.y, NORMAL.y * cos(w), NORMAL.z));
}
void fragment() {
	ALBEDO = COLOR.rgb * farbe;
	ROUGHNESS = 0.8;
	SPECULAR = 0.25;
	BACKLIGHT = COLOR.rgb * 0.25;
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
}
