shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
varying float h;
void vertex() { h = clamp((VERTEX.y + 0.236) / 0.052, 0.0, 1.0); VERTEX.x += sin(TIME * 9.0 + h * 4.0) * 0.0016 * h * h; VERTEX.z += sin(TIME * 7.3 + h * 3.0) * 0.0013 * h * h; VERTEX.y += sin(TIME * 13.0) * 0.0018 * h; }
void fragment() { ALBEDO = mix(vec3(0.5, 0.6, 2.0), vec3(4.5, 2.6, 0.8), smoothstep(0.0, 0.22, h)) * mix(1.0, 0.75, h); }
