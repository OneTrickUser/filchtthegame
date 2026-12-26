// Auge: graue Iris; strain (0..1) = erschöpft/angeschlagen -> Iris glüht rot, Augenweiß rötet sich mit Äderchen
shader_type spatial;
uniform sampler2D t_eye : source_color, filter_linear_mipmap_anisotropic;
uniform float strain : hint_range(0.0, 1.0) = 0.0;
uniform float weiss = 0.0;               // junge, klare Augen
uniform vec3 iris_col : source_color = vec3(0.50, 0.58, 0.60);
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec4 t = texture(t_eye, UV); if (t.a < 0.5) discard;
	float mx = max(t.r, max(t.g, t.b)), mn = min(t.r, min(t.g, t.b));
	float iris = smoothstep(0.55, 0.8, (mx - mn) / max(mx, 0.004));     // nur die gesättigte Iris
	float pup = smoothstep(0.03, 0.004, mx);
	vec3 grey = iris_col * clamp(0.18 + mx * 5.0, 0.0, 1.0);
	vec3 red = vec3(0.75, 0.05, 0.02) * clamp(0.25 + mx * 5.0, 0.0, 1.2);
	float vein = smoothstep(0.10, 0.0, abs(vn(UV * vec2(38.0, 60.0)) - 0.5)) * smoothstep(0.35, 0.7, vn(UV * 14.0));
	vec3 white = t.rgb * mix(mix(vec3(0.86, 0.80, 0.72), vec3(0.95, 0.93, 0.90), weiss), vec3(0.95, 0.52, 0.46), strain * (0.45 + 0.55 * vn(UV * 20.0)));
	white = mix(white, vec3(0.45, 0.03, 0.02), vein * strain * 0.8);
	vec3 c = mix(white, mix(grey, red, strain), iris); c = mix(c, vec3(0.004), pup * (1.0 - 0.3 * strain));
	ALBEDO = c; ROUGHNESS = 0.12; SPECULAR = 0.55; CLEARCOAT = 1.0; CLEARCOAT_ROUGHNESS = 0.03;
	EMISSION = vec3(0.5, 0.02, 0.01) * iris * smoothstep(0.6, 1.0, strain) * 0.35;
}
