// Fotoscan-Material (Poly Haven, CC0) mit Welt-Triplanar-Projektion – braucht keine UVs.
// Schnee legt sich auf nach oben zeigende Flächen (snow) und – beim Boden – nach Vertex-Farbe R (vcol_snow),
// zuerst in die Fugen (über die AO-Karte).
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D tex_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_arm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float scale = 0.4;
uniform vec3 tint : source_color = vec3(1.0);
uniform float tint_mix = 0.0;
uniform float bright = 1.0;
uniform float rough_mul = 1.0;
uniform float rough_add = 0.0;
uniform float metal = 0.0;
uniform float normal_strength = 1.0;
uniform float blend_sharp = 6.0;
uniform float snow = 0.0;
uniform float vcol_snow = 0.0;
uniform float wet = 0.0;
uniform float grime = 0.25;        // dunklere, feuchte Zone unten an Wänden
uniform float ao_strength = 1.0;
uniform float sparkle = 1.0;
uniform float base_y = 0.0;         // Bodenhöhe des Raums (für die Schmutzzone)
uniform bool local_space = false;   // für bewegte Dinge: Muster klebt am Objekt statt an der Welt


// Regenwetter: 0 trocken … 1 klatschnass. Nur draußen (Hof und Ländereien), siehe scripts/wetter.gd
global uniform float nass;
float draussen(vec3 p) { return p.y < -250.0 ? 1.0 : (p.y > -3.0 && p.y < 90.0 && p.z > -20.6 ? 1.0 : 0.0); }
float ringe(vec2 p, float zeit) {            // Tropfenringe in Pfützen: Neigung der Wellen
	vec2 z = floor(p); vec2 f = fract(p) - 0.5;
	float h = fract(sin(dot(z, vec2(12.99, 78.23))) * 43758.5);
	float a = fract(zeit * 1.3 + h * 7.0);
	float d = length(f - (vec2(fract(h * 17.0), fract(h * 53.0)) - 0.5) * 0.4) - a * 0.42;
	return sin(d * 60.0) * exp(-d * d * 500.0) * (1.0 - a);
}

varying vec3 wpos;
varying vec3 echt;
varying vec3 wnrm;
varying float vsnow;
varying float vup;

float hash3(vec3 p) { p = fract(p * 0.3183099 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float vnoise(vec3 x) {
	vec3 i = floor(x); vec3 f = fract(x); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash3(i), hash3(i + vec3(1, 0, 0)), f.x), mix(hash3(i + vec3(0, 1, 0)), hash3(i + vec3(1, 1, 0)), f.x), f.y),
			   mix(mix(hash3(i + vec3(0, 0, 1)), hash3(i + vec3(1, 0, 1)), f.x), mix(hash3(i + vec3(0, 1, 1)), hash3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	echt = wpos;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vsnow = COLOR.r;
	vup = wnrm.y;
	if (local_space) {
		wpos = VERTEX;
		wnrm = NORMAL;
	}
	// Schnee auf dem Boden etwas anheben (Wehen)
	if (vcol_snow > 0.0) {
		float s = smoothstep(0.35, 1.0, COLOR.r) * vcol_snow;
		VERTEX.y += s * 0.07 * (0.7 + 0.6 * vnoise(wpos * 1.3));
	}
}

// Schneewehen: weiche Buckel plus vom Wind gezogene Rippen
float wehe(vec2 p) {
	vec2 r = vec2(p.x * 0.8 + p.y * 0.6, p.y * 0.8 - p.x * 0.6);
	float w = vnoise(vec3(p * 0.33, 1.7)) * 1.0 + vnoise(vec3(p * 0.95, 5.1)) * 0.34;
	return w + vnoise(vec3(r.x * 0.9, r.y * 4.2 + w * 3.0, 9.3)) * 0.1 + vnoise(vec3(p * 5.5, 2.2)) * 0.03;
}

vec3 tri_normal(sampler2D t, vec3 n, vec3 w, vec2 uvx, vec2 uvy, vec2 uvz, float strength) {
	vec3 tx = texture(t, uvx).xyz * 2.0 - 1.0;
	vec3 ty = texture(t, uvy).xyz * 2.0 - 1.0;
	vec3 tz = texture(t, uvz).xyz * 2.0 - 1.0;
	tx.xy *= strength; ty.xy *= strength; tz.xy *= strength;
	vec3 sg = sign(n);
	tx.x *= sg.x; ty.x *= sg.y; tz.x *= -sg.z;
	// Whiteout-Mischung
	tx = vec3(tx.xy + n.zy, abs(tx.z) * n.x);
	ty = vec3(ty.xy + n.xz, abs(ty.z) * n.y);
	tz = vec3(tz.xy + n.xy, abs(tz.z) * n.z);
	return normalize(tx.zyx * w.x + ty.xzy * w.y + tz.xyz * w.z);
}

void fragment() {
	vec3 n = normalize(wnrm);
	vec3 w = pow(abs(n), vec3(blend_sharp));
	w /= (w.x + w.y + w.z);
	vec3 p = wpos * scale;
	vec3 sg = sign(n);
	vec2 uvx = vec2(p.z * sg.x, p.y);
	vec2 uvy = vec2(p.x * sg.y, p.z);
	vec2 uvz = vec2(-p.x * sg.z, p.y);
	vec3 alb = texture(tex_albedo, uvx).rgb * w.x + texture(tex_albedo, uvy).rgb * w.y + texture(tex_albedo, uvz).rgb * w.z;
	vec3 arm = texture(tex_arm, uvx).rgb * w.x + texture(tex_arm, uvy).rgb * w.y + texture(tex_arm, uvz).rgb * w.z;
	vec3 nw = tri_normal(tex_normal, n, w, uvx, uvy, uvz, normal_strength);
	// großflächige Variation gegen Kachel-Wiederholung
	float big = vnoise(wpos * 0.23) * 0.6 + vnoise(wpos * 0.9) * 0.4;
	alb *= bright * (0.82 + 0.36 * big);
	alb = mix(alb, alb * tint, tint_mix);
	float rough = clamp(arm.g * rough_mul + rough_add, 0.04, 1.0);
	float ao = mix(1.0, arm.r, ao_strength);
	// Feuchte/Schmutz unten an Wänden
	float wall = 1.0 - abs(n.y);
	float low = (1.0 - smoothstep(0.0, 1.2 + big * 0.8, wpos.y - base_y)) * wall * grime;
	alb *= 1.0 - low * 0.45;
	rough = mix(rough, rough * 0.6, low);
	// Schnee
	float s = 0.0;
	if (snow > 0.0) {
		float up = smoothstep(0.55, 0.85, vup);
		s = up * snow * smoothstep(0.25, 0.6, vnoise(wpos * 2.1) * 0.6 + big * 0.6);
	}
	if (vcol_snow > 0.0) {
		float h = 1.0 - arm.r;                     // Fugen zuerst
		float v = vsnow * vcol_snow * (0.8 + 0.4 * vnoise(wpos * 3.0));
		s = max(s, smoothstep(h * 0.6, h * 0.6 + 0.25, v * 1.15));
	}
	if (s > 0.001) {
		vec2 su = wpos.xz * 0.55;
		vec3 sa = texture(snow_albedo, su).rgb * vec3(0.95, 0.97, 1.02);
		vec3 sn = texture(snow_normal, su).xyz * 2.0 - 1.0;
		vec3 snw = normalize(vec3(sn.x, 1.0, -sn.y) * vec3(0.6, 1.0, 0.6));
		if (vcol_snow > 0.0) {
			float nah = 1.0 - smoothstep(35.0, 90.0, length(VERTEX));
			float w0 = wehe(wpos.xz);
			vec2 gr = vec2(wehe(wpos.xz + vec2(0.12, 0.0)) - w0, wehe(wpos.xz + vec2(0.0, 0.12)) - w0) / 0.12;
			snw = normalize(snw + vec3(-gr.x, 0.0, -gr.y) * 0.62 * nah);
			sa *= mix(vec3(0.7, 0.79, 0.95), vec3(1.06, 1.05, 1.03), smoothstep(0.35, 1.0, w0));
		}
		alb = mix(alb, sa, s);
		nw = normalize(mix(nw, snw, s));
		float spk = step(0.985, hash3(floor(wpos * 140.0))) * sparkle;
		rough = mix(rough, mix(0.62, 0.12, spk), s);
		ao = mix(ao, 1.0, s * 0.7);
	}
	rough = mix(rough, 0.18, wet);
	if (nass > 0.001) {
		float na = nass * draussen(echt) * (1.0 - s);
		float oben = smoothstep(0.75, 0.97, vup);
		alb *= 1.0 - na * mix(0.22, 0.42, oben);
		rough = mix(rough, rough * 0.45, na * mix(0.5, 1.0, oben));
		// Pfützen: in Senken und Fugen, nur auf flachem Boden
		float senke = vnoise(vec3(echt.xz * 0.42, 3.3)) * 0.75 + vnoise(vec3(echt.xz * 1.7, 8.1)) * 0.25 + (1.0 - arm.r) * 0.12;
		float pf = smoothstep(0.60, 0.69, senke) * oben * na;
		if (pf > 0.001) {
			float nah = 1.0 - smoothstep(8.0, 26.0, length(VERTEX));
			vec2 q = echt.xz * 3.2;
			float w0 = ringe(q, TIME) + ringe(q * 1.31 + 4.7, TIME * 1.1);
			vec2 gr = (vec2(ringe(q + vec2(0.03, 0.0), TIME) + ringe((q + vec2(0.03, 0.0)) * 1.31 + 4.7, TIME * 1.1), ringe(q + vec2(0.0, 0.03), TIME) + ringe((q + vec2(0.0, 0.03)) * 1.31 + 4.7, TIME * 1.1)) - w0);
			nw = normalize(mix(nw, vec3(-gr.x * 0.5 * nah, 1.0, -gr.y * 0.5 * nah), pf));
			alb *= 1.0 - pf * 0.35;
			rough = mix(rough, 0.05, pf);
			ao = mix(ao, 1.0, pf);
		}
	}
	ALBEDO = alb;
	ROUGHNESS = rough;
	METALLIC = metal * arm.b + metal * 0.0;
	AO = ao;
	AO_LIGHT_AFFECT = 0.35;
	NORMAL = normalize(((local_space ? VIEW_MATRIX * MODEL_MATRIX : VIEW_MATRIX) * vec4(nw, 0.0)).xyz);
}
