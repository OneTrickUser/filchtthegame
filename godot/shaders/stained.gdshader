// Buntglas mit Bleiruten; leuchtet von außen (Mond-/Tageslicht) nach innen. UV in Metern aus dem Blender-Profil.
shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform bool rosette = false;
uniform float energy = 1.5;
uniform vec2 size = vec2(1.1, 2.75);
void fragment() {
	vec2 uv = vec2(UV.x / size.x + 0.5, 1.0 - UV.y / size.y);
	float lead = 0.0;
	if (rosette) {
		float a = atan(UV.x, UV.y); float r = length(UV);
		float k = abs(fract(a / 6.28318 * 12.0) - 0.5) * 2.0;
		uv = vec2(0.5 + (k - 0.5) * 0.5, 0.35 + r * 0.22);
	}
	vec3 c = texture(tex, uv).rgb;
	float lum = dot(c, vec3(0.3, 0.6, 0.1));
	ALBEDO = c * 0.35;
	EMISSION = c * smoothstep(0.004, 0.03, lum) * energy;
	ROUGHNESS = 0.18;
	SPECULAR = 0.6;
}
