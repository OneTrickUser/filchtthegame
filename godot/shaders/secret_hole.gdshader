// Geheimgang: die Fläche ist ein Fenster in einen echten (gerechneten) Gang mit gemauerten Wänden –
// Blickstrahl im Raum der Öffnung mit dem Gang geschnitten, dadurch richtige Tiefe aus jedem Winkel.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform float open_k : hint_range(0.0, 1.0) = 0.0;
uniform vec2 size = vec2(1.0, 2.0);      // Öffnung in Metern
uniform float bogen = 1.0;               // 1 = oben rund
uniform float zacken = 0.05;             // ausgebrochener Rand
uniform float tiefe = 5.0;
uniform float leiter = 0.0;              // 1 = Schacht im Boden: an der hinteren Wand lehnt eine Holzleiter
uniform sampler2D stein : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 raum : source_color = vec3(1.0);   // Licht, das aus dem Raum in den Gang fällt
uniform vec3 fackel : source_color = vec3(1.0, 0.55, 0.22);

varying vec3 ort;
varying vec3 auge;

float h1(float n) { return fract(sin(n * 91.7) * 43758.5); }
float n1(float x) { float i = floor(x); float f = fract(x); return mix(h1(i), h1(i + 1.0), f * f * (3.0 - 2.0 * f)); }

void vertex() {
	ort = VERTEX;
	auge = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

float form(vec2 p) {                     // < 0 innerhalb der Öffnung; p in Metern, Mitte unten = (0,0)
	float r = size.x * 0.5;
	float gerade = size.y - r * bogen;
	float d = abs(p.x) - r;
	if (p.y > gerade) d = max(d, bogen > 0.5 ? length(vec2(p.x, p.y - gerade)) - r : p.y - size.y);
	return d;
}

// Leiter in der Ebene (x quer, z in die Tiefe): 0 = daneben, 1 = Sprosse, 2 = Holm
float leiterform(vec2 k) {
	if (abs(abs(k.x) - 0.19) < 0.026) return 2.0;
	if (abs(k.x) < 0.19 && abs(fract(k.y / 0.27 + 0.62) - 0.5) < 0.062) return 1.0;
	return 0.0;
}

void fragment() {
	vec2 p = vec2(ort.x, ort.y + size.y * 0.5);
	float w = atan(p.y - size.y * 0.5, p.x) * 6.0;
	float rand = form(p) + (n1(w) * 0.7 + n1(w * 3.1) * 0.3) * zacken * smoothstep(0.02, 0.15, p.y);
	if (rand > 0.0 || open_k < 0.01) discard;
	vec3 rd = normalize(ort - auge);
	float s = -sign(auge.z);             // in den Gang hinein
	vec3 ro = vec3(p.x, p.y, 0.0);
	vec3 d = vec3(rd.x, rd.y, rd.z * s);
	d.z = max(d.z, 0.001);
	float hx = size.x * 0.5 + 0.12;
	float tx = ((d.x > 0.0 ? hx : -hx) - ro.x) / (abs(d.x) < 1e-4 ? 1e-4 : d.x);
	float ty = ((d.y > 0.0 ? size.y + 0.08 : -0.02) - ro.y) / (abs(d.y) < 1e-4 ? 1e-4 : d.y);
	float tz = tiefe / d.z;
	float t = min(min(tx, ty), tz);
	vec3 q = ro + d * t;
	vec2 uv;
	float hell;
	if (t == tx) { uv = q.zy; hell = 0.8; }
	else if (t == ty) { uv = q.xz; hell = d.y > 0.0 ? 0.45 : 1.0; }
	else { uv = q.xy; hell = 0.25; }
	vec3 c = textureGrad(stein, uv * 0.55, dFdx(uv) * 0.55, dFdy(uv) * 0.55).rgb;
	if (leiter > 0.5) {
		if (t == tx) hell = 0.62;
		if (t == ty && d.y > 0.0) {
			hell = 0.85;
			if (leiterform(vec2(q.x + 0.045, q.z - 0.05)) > 0.5) hell *= 0.45;      // Schatten auf der Mauer
		}
		// drei Ebenen hintereinander geben Holmen und Sprossen Dicke
		for (int i = 0; i < 3; i++) {
			float yl = size.y - 0.10 + 0.02 * float(i);
			float tl = (yl - ro.y) / (abs(d.y) < 1e-4 ? 1e-4 : d.y);
			if (tl > 0.0 && tl < t) {
				vec3 ql = ro + d * tl;
				float lf = leiterform(ql.xz);
				if (lf > 0.5) {
					float mas = 0.8 + 0.2 * n1((lf > 1.5 ? ql.x * 160.0 : ql.z * 160.0) + ql.z * 3.0);
					c = vec3(0.30, 0.19, 0.10) * mas * (i == 0 ? 1.0 : 0.55) * 1.5;
					q = ql; t = tl; hell = 1.35;
					break;
				}
			}
		}
	}
	// nach hinten dunkel, weit hinten ein Rest Fackelschein von einer Wand
	float licht = exp(-q.z * 0.95) * 0.26;
	float glut = exp(-pow(q.z - 3.6, 2.0) * 1.3) * (0.07 + 0.015 * sin(TIME * 9.0) + 0.02 * sin(TIME * 14.3)) * smoothstep(-0.2, 0.9, q.x + hx);
	float kante = smoothstep(0.0, 0.09, -rand);      // Mauerdicke am Rand
	ALBEDO = c * hell * (licht * raum * mix(1.35, 1.0, kante) + glut * fackel * 1.8) * open_k;
}
