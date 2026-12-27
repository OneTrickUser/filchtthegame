shader_type spatial;
// Lebende Porträts: Figur (Atlas mit Alpha) vor gemaltem Grund. Jedes Bild würfelt aus seiner Position an der Wand,
// wer darin wohnt, welcher Grund, wie herum – und wann gelehnt, geblinzelt, spaziert oder Besuch empfangen wird.
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D figuren : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D grund : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D leinwand : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 augen[16];          // linkes Auge xy, rechtes Auge zw (Bildanteil)
uniform sampler2D szenen : source_color, filter_linear_mipmap, repeat_disable;   // gemalte Landschaften, 4×4
uniform float schlaf = 0.0;      // 1 = schläft fest (Schulleiter)
varying flat vec4 w;             // Zufallswerte dieses Bildes
varying flat vec2 w2;
varying vec2 st;
varying flat vec2 art;            // x: 1 = Landschaft/Szene statt Porträt, y: 1 = Querformat (Rahmen um 90° gedreht)

float h1(float n) { return fract(sin(n * 91.3458) * 47453.5453); }

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	float s = floor(o.x * 9.0 + 0.5) * 1.37 + floor(o.y * 9.0 + 0.5) * 3.11 + floor(o.z * 9.0 + 0.5) * 7.77;
	w = vec4(h1(s), h1(s + 1.7), h1(s + 5.1), h1(s + 9.3));
	w2 = vec2(h1(s + 13.9), h1(s + 21.2));
	st = vec2(VERTEX.x / 0.8 + 0.5, 0.5 - VERTEX.y / 1.1);
	art.y = abs(MODEL_MATRIX[0].y) > 0.5 * length(MODEL_MATRIX[0].xyz) ? 1.0 : 0.0;
	if (art.y > 0.5) st = vec2(0.5 - VERTEX.y / 1.1, 0.5 - VERTEX.x / 0.8);
	art.x = schlaf < 0.5 && (art.y > 0.5 || h1(s + 33.3) < 0.42) ? 1.0 : 0.0;
}

vec2 zelle(vec2 p, float nr, vec2 n) {
	p = clamp(p, vec2(0.006), vec2(0.994));
	return (p + vec2(mod(nr, n.x), floor(nr / n.x))) / n;
}

vec4 figur(vec2 p, float nr, float zu) {
	if (p.x < 0.0 || p.x > 1.0 || p.y < 0.0) return vec4(0.0);
	vec4 a = augen[int(nr)];
	// Lider: Augenpartie aus der Wange darunter malen, dazu ein dunkler Wimpernstrich
	float lid = 0.0;
	vec2 q = p;
	for (int i = 0; i < 2; i++) {
		vec2 m = i == 0 ? a.xy : a.zw;
		vec2 d = (p - m) / vec2(0.042, 0.021);
		float f = 1.0 - smoothstep(0.75, 1.15, length(d));
		if (f * zu > 0.5) {
			q.y = p.y + 0.036;
			lid = max(lid, 1.0 - smoothstep(0.004, 0.009, abs(p.y - m.y - 0.007 + 0.006 * d.x * d.x)));
		}
	}
	vec4 c = textureLod(figuren, zelle(q, nr, vec2(4.0)), 0.0);
	c.rgb *= 1.0 - 0.6 * lid;
	return c;
}

void fragment() {
	float t = TIME + w.x * 200.0;
	vec2 p = st;
	// Fern reichen weiche Mip-Stufen (gegen Flimmern), nah das volle Bild
	float lod = clamp(log2(length(fwidth(st)) * 420.0), 0.0, 4.0);
	bool spiegel = w.w > 0.5;
	vec2 pg = vec2(w2.x > 0.5 ? 1.0 - p.x : p.x, p.y);
	vec3 col = textureLod(grund, zelle(pg, floor(w.z * 7.999), vec2(4.0, 2.0)), lod).rgb;
	// Runde: alle 24–50 s geht jemand aus dem Bild, manchmal bleibt es leer, manchmal kommt ein anderer
	float per = mix(24.0, 50.0, w.y);
	float runde = floor(t / per);
	float u = fract(t / per) * per;
	bool sitzt = schlaf > 0.5 || w2.y < 0.45;            // knapp die Hälfte bleibt immer daheim
	float wer = floor(w.x * 15.999);
	float da = 1.0;
	if (!sitzt) {
		float gast = h1(runde + w.x * 77.0);
		if (gast > 0.45) wer = floor(h1(runde * 3.3 + w.y * 31.0) * 15.999);
		if (gast < 0.12) da = 0.0;
	}
	if (schlaf > 0.5) wer = floor(w.x * 7.999);
	float hin = sitzt ? 0.0 : (1.0 - smoothstep(0.0, 2.6, u)) - smoothstep(per - 2.6, per, u);   // herein von rechts, hinaus nach links
	vec2 f = p;
	if (spiegel) f.x = 1.0 - f.x;
	f.x += hin * 1.15;
	f.y += abs(sin(u * 5.0)) * 0.018 * step(0.01, abs(hin));                                      // Schritte
	// Atmen, Kopf neigen, sich umschauen
	f.y += 0.006 * sin(t * (schlaf > 0.5 ? 1.1 : 1.7)) * smoothstep(1.0, 0.3, p.y);
	float kopf = smoothstep(0.62, 0.30, f.y);
	float schau = sin(t * 0.31) * sin(t * 0.17 + 2.0);
	f.x += kopf * (0.05 * smoothstep(0.25, 0.7, abs(schau)) * sign(schau) + 0.010 * sin(t * 0.9));
	f.y -= kopf * (schlaf > 0.5 ? 0.030 + 0.012 * sin(t * 1.1) : 0.012 * smoothstep(0.86, 1.0, sin(t * 0.47)) * sin(t * 7.0));   // Nicken
	float b = fract(t / mix(2.8, 5.5, w.z));
	float zu = max(schlaf, step(0.965, b));
	if (da > 0.5) {
		vec4 c = lod > 1.0 ? textureLod(figuren, zelle(f, wer, vec2(4.0)), lod) * step(0.0, f.x) * step(f.x, 1.0) * step(0.0, f.y) : figur(f, wer, zu);
		col *= 1.0 - 0.35 * textureLod(figuren, zelle(f + vec2(0.03, -0.015), wer, vec2(4.0)), 3.0).a * step(0.0, f.x) * step(f.x, 1.0);   // Schlagschatten
		col = mix(col, c.rgb, c.a);
	}
	if (art.x > 0.5) {
		// Landschaft: hochkant nur der mittlere Ausschnitt; Wolken und Laub leben ein wenig
		vec2 q = art.y > 0.5 ? st : vec2(0.5 + (st.x - 0.5) * 0.53 + 0.16 * (w2.x - 0.5), st.y);
		float wind = smoothstep(0.55, 0.1, q.y);
		q.x += wind * 0.012 * sin(t * 0.21 + q.y * 5.0);
		q += 0.0016 * vec2(sin(t * 1.1 + q.y * 38.0), sin(t * 0.9 + q.x * 31.0)) * smoothstep(0.35, 0.8, q.y);
		if (w.w > 0.5) q.x = 1.0 - q.x;
		col = textureLod(szenen, zelle(q, floor(w.x * 15.999), vec2(4.0)), lod).rgb;
	}
	// Firnis: dunkler Rand, leicht andere Farbstimmung je Bild
	vec2 r = st - 0.5;
	col *= 1.0 - 0.6 * smoothstep(0.32, 0.72, length(r));
	col *= mix(vec3(0.92, 0.88, 0.80), vec3(1.08, 1.0, 0.94), w2.x);
	ALBEDO = col * 1.25;
	ROUGHNESS = 0.40;
	SPECULAR = 0.4;
	NORMAL_MAP = texture(leinwand, st * vec2(4.0, 5.5)).rgb;
	NORMAL_MAP_DEPTH = 0.25;
}
