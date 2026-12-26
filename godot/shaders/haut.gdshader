// Haut für alle Leute: gemeinsame Foto-Struktur, Ton/Lippen/Sommersprossen/Stoppeln/Röte/Schatten/Narben je Person
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D t_farbe : filter_linear_mipmap_anisotropic;
uniform sampler2D t_jung : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D t_alt : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D t_m1 : filter_linear_mipmap_anisotropic; // Lippe, Sommersprossen, Stoppeln
uniform sampler2D t_m2 : filter_linear_mipmap_anisotropic; // Röte, Schatten, Blitznarbe
uniform sampler2D t_m3 : filter_linear_mipmap_anisotropic; // Schnittnarben, Grundröte, Kopf
uniform vec3 ton : source_color = vec3(0.85, 0.65, 0.54);
uniform vec3 stoppel_farbe : source_color = vec3(0.2, 0.16, 0.13);
uniform float alt = 0.0; uniform float lippe = 0.0; uniform float sommer = 0.0; uniform float stoppel = 0.0; uniform float rot = 0.0; uniform float schatten = 0.0; uniform float blitz = 0.0; uniform float schnitt = 0.0;
void fragment() {
	vec3 a = texture(t_m1, UV).rgb, b = texture(t_m2, UV).rgb, c3 = texture(t_m3, UV).rgb;
	vec3 c = ton * texture(t_farbe, UV).rgb * 2.0; float hell = clamp(dot(ton, vec3(0.3, 0.6, 0.1)) * 2.2, 0.0, 1.0);
	c = mix(c, c * vec3(1.05, 0.62, 0.60), rot * b.r * 0.8);
	vec3 lp = mix(c * vec3(0.95, 0.68, 0.68), vec3(0.42, 0.06, 0.07), lippe * 0.8); c = mix(c, lp, a.r * 0.85);
	c = mix(c, c * vec3(0.72, 0.50, 0.36), a.g * sommer * 0.85);
	c = mix(c, stoppel_farbe * (0.6 + 0.4 * hell), a.b * stoppel * 0.5);
	c = mix(c, c * vec3(0.60, 0.48, 0.56), b.g * schatten * 0.75);
	c = mix(c, c * vec3(1.0, 0.45, 0.42), b.b * blitz * 0.9); c = mix(c, mix(c, vec3(0.8, 0.55, 0.5), 0.5) * vec3(1.05, 0.85, 0.82), c3.r * schnitt * 0.8);
	ALBEDO = c * mix(vec3(0.55, 0.42, 0.40), vec3(1.0), COLOR.r);
	NORMAL_MAP = mix(texture(t_jung, UV).rgb, texture(t_alt, UV).rgb, alt); NORMAL_MAP_DEPTH = mix(0.55, 1.0, alt);
	ROUGHNESS = 0.56 - 0.10 * c3.g - 0.12 * a.r + 0.05 * alt; SPECULAR = 0.42;
	AO = COLOR.r; AO_LIGHT_AFFECT = 0.25; SSS_STRENGTH = 0.38; SSS_TRANSMITTANCE_COLOR = vec4(0.8, 0.2, 0.12, 1.0); SSS_TRANSMITTANCE_DEPTH = 0.05; SSS_TRANSMITTANCE_BOOST = 0.05;
}
