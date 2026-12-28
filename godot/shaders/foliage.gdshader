// Blattkarten: Wind, Licht scheint durch, Schnee auf den oberen Blättern. Vertexfarbe: R Wind, G Schatten innen, B Zufall
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_burley, specular_schlick_ggx;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D tex_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float bright = 1.0;
uniform float variation = 0.35;
uniform float cutoff = 0.42;
uniform float wind = 1.0;
uniform float snow = 0.0;
uniform float edge_fade = 0.3;
uniform float through = 0.35;
uniform float innen = 0.45;          // Helligkeit der Blätter im Inneren
varying vec3 wp;
varying vec3 col;
varying float up;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 base = MODEL_MATRIX[3].xyz;
	float t = TIME;
	float g = sin(t * 0.7 + base.x * 0.21 + base.z * 0.17) * 0.5 + 0.5;
	vec3 o = vec3(sin(t * 1.3 + wp.x * 0.35 + wp.z * 0.2), 0.0, cos(t * 1.1 + wp.z * 0.4)) * 0.09 * (0.35 + g);
	o += vec3(sin(t * 5.3 + COLOR.b * 40.0 + wp.y * 2.0), sin(t * 6.1 + COLOR.b * 60.0), cos(t * 4.7 + COLOR.b * 50.0)) * 0.016;
	VERTEX += (inverse(MODEL_MATRIX) * vec4(o * COLOR.r * wind, 0.0)).xyz;
	col = COLOR.rgb;
	up = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y;
}
void fragment() {
	vec4 c = texture(tex, UV);
	// Alpha in der Ferne nicht ausdünnen
	vec2 px = UV * vec2(textureSize(tex, 0));
	float lod = max(0.0, 0.5 * log2(max(dot(dFdx(px), dFdx(px)), dot(dFdy(px), dFdy(px)))));
	if (c.a * (1.0 + lod * 0.22) < cutoff) { discard; }
	// Karten, die man fast von der Kante sieht, weich ausblenden
	vec3 gn = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	float edge = abs(dot(gn, normalize(VERTEX)));
	float dith = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	if (edge < edge_fade * (0.4 + 0.6 * dith)) { discard; }
	vec3 a = c.rgb * tint * bright;
	a *= mix(1.0 - variation, 1.0 + variation, col.b);
	a = mix(a, a * vec3(1.12, 0.98, 0.75), col.b * variation);
	a *= mix(innen, 1.0, col.g);
	float s = 0.0;
	if (snow > 0.0) {
		s = snow * smoothstep(0.05, 0.6, up + (c.g - 0.25) * 0.8 + col.b * 0.3 - 0.1) * smoothstep(0.35, 0.8, col.g);
		a = mix(a, vec3(0.62, 0.66, 0.74), s);
	}
	ALBEDO = a;
	ROUGHNESS = mix(0.72, 0.85, s);
	SPECULAR = 0.25;
	AO = mix(clamp((innen - 0.45) * 2.0, 0.0, 1.0), 1.0, col.g);
	AO_LIGHT_AFFECT = 0.35;
	NORMAL_MAP = texture(tex_n, UV).xyz;
	NORMAL_MAP_DEPTH = 0.55;
	if (!FRONT_FACING) { NORMAL = -NORMAL; }     // Wölbung der Krone zählt, nicht die Kartenseite
	BACKLIGHT = a * through * (1.0 - s);
}
