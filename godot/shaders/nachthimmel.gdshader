shader_type canvas_item;
// Himmel im Fernrohr: tiefes Blau, Milchstraße, ziehende Schleierwolken. blick = Himmelsort der Bildmitte in Punkten
uniform vec2 blick = vec2(0.0);
uniform vec2 groesse = vec2(1600.0, 900.0);
uniform float wolken = 0.35;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float s = 0.0, a = 0.5; for (int i = 0; i < 6; i++) { s += a * n2(p); p = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * p * 2.03 + 7.1; a *= 0.5; } return s; }
void fragment() {
	vec2 q = (UV - 0.5) * groesse + blick; vec2 p = q / 1000.0;
	vec3 c = mix(vec3(0.010, 0.017, 0.050), vec3(0.020, 0.034, 0.085), fbm(p * 1.3 + 3.0));
	float quer = dot(p, normalize(vec2(-0.42, 0.9))) + (fbm(p * 1.1) - 0.5) * 0.5;
	float band = exp(-quer * quer * 9.0); float st = fbm(p * 4.2 + 11.0); float dunst = smoothstep(0.42, 0.72, fbm(p * 5.0 + 31.0));
	c += band * (vec3(0.085, 0.090, 0.135) * st * 1.5 + vec3(0.075, 0.045, 0.060) * st * st) * (1.0 - 0.72 * dunst * band);
	vec2 g = floor(q / 2.2); float s = hash(g); c += vec3(0.55, 0.60, 0.72) * step(0.9972 - band * 0.012, s) * (0.35 + 0.5 * hash(g + 5.0));
	float w = smoothstep(0.50, 0.85, fbm(p * 1.7 + vec2(TIME * 0.02, TIME * 0.006) + 50.0)) * wolken;
	c = mix(c, vec3(0.045, 0.052, 0.080), w);
	COLOR = vec4(c, 1.0);
}
