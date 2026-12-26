// Schwebende Kerze: Wachs, oben von der eigenen Flamme durchleuchtet, wippt sacht
shader_type spatial;
uniform float bob = 0.05;
uniform float hoehe = 0.34;
varying float y;
void vertex() { y = VERTEX.y / hoehe; VERTEX.y += sin(TIME * 0.7 + INSTANCE_CUSTOM.x) * bob; }
void fragment() { ALBEDO = vec3(0.86, 0.79, 0.62); ROUGHNESS = 0.45; SPECULAR = 0.4; float g = smoothstep(0.35, 1.0, y); EMISSION = vec3(1.0, 0.55, 0.22) * (0.05 + 0.75 * g * g); }
