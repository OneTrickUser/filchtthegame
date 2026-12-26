// Kerzenflamme mit weichem Schein: Billboard-Quad (Flammenfuß in Bildmitte), je Instanz eigenes Flackern; bob = schwebt mit
shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform float bob = 0.0;
uniform float hof = 0.10;       // Stärke des Scheins
uniform float kraft = 2.4;
varying flat float sd;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; sd = fract(sin(dot(o, vec3(12.99, 78.23, 37.7))) * 4375.85) * 40.0 + INSTANCE_CUSTOM.x;
	float s = length(MODEL_MATRIX[0].xyz); o.y += sin(TIME * 0.7 + INSTANCE_CUSTOM.x) * bob;
	vec4 c = VIEW_MATRIX * vec4(o, 1.0); vec3 up = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz + vec3(0.0, 0.0001, 0.0)); vec3 re = normalize(cross(up, normalize(-c.xyz)) * -1.0);
	POSITION = PROJECTION_MATRIX * (c + vec4((re * VERTEX.x + up * VERTEX.y) * s + vec3(0.0, 0.0, 0.02), 0.0));
}
void fragment() {
	vec2 p = (UV - 0.5) * vec2(2.0, -2.0);       // -1..1, Flamme 0..0.30
	float fl = 0.88 + 0.12 * sin(TIME * 11.0 + sd) * sin(TIME * 6.3 + sd * 1.7);
	float h = p.y / (0.30 * fl); float x = p.x + sin(TIME * 5.0 + sd + h * 2.0) * 0.012 * max(h, 0.0);
	float w = 0.075 * sqrt(max(h + 0.03, 0.0)) * pow(max(1.0 - h, 0.0), 0.75) * 1.9;
	float b = smoothstep(w, w * 0.35, abs(x)) * step(0.0, h + 0.03) * step(h, 1.0);
	vec3 c = mix(vec3(0.35, 0.45, 1.2), vec3(1.0, 0.72, 0.30), smoothstep(-0.02, 0.22, h)) * b * kraft;
	float r = length(p - vec2(0.0, 0.12)); c += vec3(1.0, 0.55, 0.20) * hof * fl * (exp(-r * 6.5) - 0.006) * smoothstep(1.0, 0.6, r);
	ALBEDO = max(c, vec3(0.0));
}
