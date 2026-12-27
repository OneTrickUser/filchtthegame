shader_type spatial;
// Wandbild unter Dreck („Frühjahrsputz“). maske (vier Felder untereinander): R Ruß und Staub, G Kruste, B Nässe, A Farbklecks (Schleim, Tinte, Kalk: farbe)
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D bild : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D maske : filter_linear, repeat_disable;
uniform sampler2D korn : filter_linear_mipmap, repeat_enable;     // Rauschen
uniform sampler2D putz_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 klecks : source_color = vec3(0.2, 0.5, 0.1);
uniform vec2 groesse = vec2(3.6, 2.4);
uniform float wach = 0.0;            // 0 … 1: das Bild lebt
uniform vec4 redner = vec4(0.0);     // xy Mitte, z Halbmesser, w Stärke
uniform float glanz = 0.0;           // Lichtstreif, wenn es fertig ist (0 … 1 läuft quer)

float feld(vec2 uv, float k) {
	float y = clamp(uv.y * 128.0, 0.5, 127.5) + 128.0 * k;
	return texture(maske, vec2(uv.x, y / 512.0)).r;
}

uniform float zeige = 0.0;           // letzte Reste leuchten sanft auf

void fragment() {
	vec2 uv = UV;
	float n1 = texture(korn, UV * vec2(1.5, 1.0)).r;
	float n2 = texture(korn, UV * vec2(6.0, 4.0) + 0.37).r;
	// lebendig: alles atmet ein wenig, wer spricht, wippt
	uv.x += wach * 0.0016 * sin(TIME * 0.9 + UV.y * 9.0) * UV.y;
	if (redner.w > 0.0) {
		vec2 d = (UV - redner.xy) * vec2(groesse.x / groesse.y, 1.0);
		float k = smoothstep(redner.z, redner.z * 0.25, length(d)) * redner.w;
		uv.y += k * 0.007 * abs(sin(TIME * 7.0));
		uv.x += k * 0.005 * sin(TIME * 3.7);
	}
	vec3 c = texture(bild, uv).rgb;
	vec4 m = vec4(feld(UV, 0.0), feld(UV, 1.0), feld(UV, 2.0), feld(UV, 3.0));
	float staub = smoothstep(0.02, 0.85, m.r + (n1 - 0.5) * 0.5 * step(0.01, m.r) + (n2 - 0.5) * 0.22 * step(0.01, m.r));
	float kruste = smoothstep(0.30, 0.52, m.g + (n2 - 0.5) * 0.30 * step(0.02, m.g));
	float fleck = smoothstep(0.28, 0.46, m.a + (n2 - 0.5) * 0.16 * step(0.02, m.a));
	vec3 russ = mix(vec3(0.050, 0.040, 0.030), vec3(0.135, 0.110, 0.080), n1);
	vec3 dreck = mix(vec3(0.060, 0.036, 0.020), vec3(0.165, 0.105, 0.058), n2);
	c = mix(c, c * 0.55 + russ * 0.4, min(1.0, staub * 1.3));
	c = mix(c, russ, staub * 0.93);
	c = mix(c, klecks * (0.62 + 0.6 * n2), fleck * 0.97);
	c = mix(c, dreck, kruste);
	c *= 1.0 - 0.34 * m.b;
	ALBEDO = c;
	ROUGHNESS = mix(mix(0.86, 0.96, staub), 0.16, clamp(m.b * 1.1, 0.0, 1.0));
	ROUGHNESS = mix(ROUGHNESS, 0.34, fleck * 0.7);
	SPECULAR = 0.4;
	float dicke = kruste * (0.5 + n2) + fleck * 0.6;
	vec3 nm = texture(putz_n, UV * vec2(3.0, 2.0)).rgb;
	nm.xy += vec2(dFdx(dicke), dFdy(dicke)) * -0.5;
	NORMAL_MAP = nm;
	NORMAL_MAP_DEPTH = 0.55 + dicke;
	float band = UV.x + UV.y * 0.35 - glanz * 1.7 + 0.2;
	EMISSION = c * (0.10 * wach) + vec3(1.0, 0.86, 0.52) * exp(-band * band * 90.0) * step(0.001, glanz) * step(glanz, 0.999) * 0.8;
	EMISSION += vec3(1.0, 0.62, 0.22) * zeige * (0.10 + 0.08 * sin(TIME * 5.0)) * max(smoothstep(0.12, 0.3, m.r), max(kruste, fleck));
}
