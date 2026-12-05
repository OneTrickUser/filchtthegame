// Vorgetäuschter Gang hinter einer Geheimtür: Steinwände laufen perspektivisch nach hinten ins Dunkel.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;

uniform float open_k : hint_range(0.0, 1.0) = 0.0;
uniform vec3 stone : source_color = vec3(0.30, 0.26, 0.22);

void fragment() {
	vec2 p = UV * 2.0 - 1.0;          // x: -1..1, y: -1 (oben) .. 1 (unten)
	float s = 0.38;
	float t = max(abs(p.x), abs(p.y));
	vec3 col;
	if (t < s) {
		col = vec3(0.012, 0.01, 0.01);                   // Ende des Gangs: dunkel
	} else {
		float depth = (1.0 - t) / (1.0 - s);             // 0 vorn … 1 hinten
		bool side = abs(p.x) > abs(p.y);
		float shade = side ? 0.55 : (p.y > 0.0 ? 0.8 : 0.35);   // Boden heller, Decke dunkler
		// Fugen: quer zur Tiefe und längs
		float along = side ? p.y : p.x;
		float joints = smoothstep(0.0, 0.06, abs(fract(depth * 5.0) - 0.5) * 2.0) * smoothstep(0.0, 0.05, abs(fract(along * 3.0 / max(t, 0.2)) - 0.5) * 2.0);
		col = stone * shade * (0.55 + 0.45 * joints) * pow(1.0 - depth, 1.6);
	}
	ALBEDO = col;
	ALPHA = open_k;
}
