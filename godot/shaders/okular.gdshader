shader_type canvas_item;
// Blick durchs Fernrohr: schwarz außen, weicher Rand, Messingring, leichte Farbsäume am Glasrand
uniform float radius = 0.44;      // in Bildhöhen
uniform float seite = 1.7778;
void fragment() {
	vec2 p = (UV - 0.5) * vec2(seite, 1.0); float d = length(p) / radius;
	float a = smoothstep(0.80, 1.0, d);
	vec3 c = vec3(0.0);
	float w = atan(p.y, p.x);
	float ring = smoothstep(1.0, 1.006, d) * (1.0 - smoothstep(1.052, 1.058, d));
	vec3 mess = vec3(0.42, 0.28, 0.10) * (0.35 + 0.65 * pow(0.5 + 0.5 * cos(w * 2.0 + 1.1), 2.0)) * (0.55 + 0.45 * sin((d - 1.0) * 57.0));
	c = mix(c, mess, ring);
	c += vec3(0.10, 0.16, 0.34) * smoothstep(0.93, 0.985, d) * (1.0 - smoothstep(0.985, 1.0, d));
	COLOR = vec4(c, max(a, ring));
}
