// Regentropfen als dünne Striche: drehen sich zur Kamera, bleiben draußen (nicht unter dem Dach des Korridors)
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 farbe : source_color = vec3(0.72, 0.78, 0.86);
varying float da;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 zur = normalize(CAMERA_POSITION_WORLD - o);
	vec3 hoch = normalize(vec3(-0.10, 1.0, -0.04));
	vec3 seit = normalize(cross(hoch, zur));
	vec3 w = o + seit * VERTEX.x + hoch * VERTEX.y;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	da = (o.y < -200.0 || (o.y > -0.1 && o.z > -20.4)) ? 1.0 : 0.0;
	da *= smoothstep(1.4, 3.2, distance(CAMERA_POSITION_WORLD, o));
}
void fragment() {
	ALBEDO = farbe;
	ALPHA = da * 0.30 * (1.0 - abs(UV.x * 2.0 - 1.0)) * smoothstep(0.0, 0.3, UV.y) * smoothstep(1.0, 0.6, UV.y);
}
