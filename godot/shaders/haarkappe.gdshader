// Dunkler Haaransatz unter den Haarkarten
shader_type spatial;
render_mode diffuse_burley;
uniform vec3 tint : source_color = vec3(0.2);
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() { float s = h2(floor(vec2(UV.x * 260.0, UV.y * 9.0))); ALBEDO = tint * (0.14 + 0.16 * s); ROUGHNESS = 0.85; SPECULAR = 0.15; }
