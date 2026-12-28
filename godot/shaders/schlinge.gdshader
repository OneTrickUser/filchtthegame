// Ranke der Teufelsschlinge: ein gerader Schlauch (x, y = Querschnitt, UV.y = Lauf) wird entlang einer Bézierkurve gebogen.
shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform vec3 a = vec3(0.0);
uniform vec3 b = vec3(0.0, 1.0, 0.0);
uniform vec3 c = vec3(1.0, 1.0, 0.0);
uniform vec3 d = vec3(1.0, 0.0, 0.0);
uniform float lang : hint_range(0.0, 1.0) = 1.0;
uniform float dicke = 0.055;
uniform float versatz = 0.0;
uniform float hell = 0.0;                 // im Laternenlicht: wird fahl und raucht
uniform sampler2D rinde_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
varying float lauf;
varying float blatt;

vec3 kurve(float t) {
	float u = 1.0 - t;
	vec3 p = a * u * u * u + b * 3.0 * u * u * t + c * 3.0 * u * t * t + d * t * t * t;
	float w = t * (1.0 - t * 0.4);
	return p + vec3(sin(t * 9.0 - TIME * 1.7 + versatz), 0.35 * sin(t * 13.0 - TIME * 2.1 + versatz * 2.0) + 0.35, cos(t * 8.0 - TIME * 1.4 + versatz * 1.7)) * 0.075 * w;
}

void vertex() {
	float t = UV.y * lang;
	vec3 p = kurve(t);
	vec3 tan_ = normalize(kurve(min(t + 0.01, 1.0)) - kurve(max(t - 0.01, 0.0)) + vec3(0.00001));
	vec3 sd = normalize(cross(tan_, normalize(vec3(0.13, 0.21, 0.96))));
	vec3 up = cross(sd, tan_);
	blatt = COLOR.r;
	float r = dicke * (pow(1.0 - UV.y, 0.65) * 0.92 + 0.08) * (1.0 + 0.22 * pow(abs(sin(UV.y * 70.0)), 10.0));
	float k = mix(r, smoothstep(0.02, 0.12, UV.y) * smoothstep(0.0, 0.25, lang), blatt);
	VERTEX = p + sd * VERTEX.x * k + up * VERTEX.y * k + tan_ * VERTEX.z * k;
	NORMAL = normalize(sd * NORMAL.x + up * NORMAL.y + tan_ * NORMAL.z);
	TANGENT = tan_;
	BINORMAL = normalize(cross(NORMAL, TANGENT));
	lauf = UV.y;
}

void fragment() {
	vec3 f = mix(vec3(0.022, 0.040, 0.020), vec3(0.060, 0.115, 0.035), smoothstep(0.35, 1.0, lauf) * 0.8 + 0.2 * sin(UV.x * 25.0) * 0.5);
	f = mix(f, vec3(0.05, 0.12, 0.03) * (0.7 + 0.6 * UV.x), blatt);
	f = mix(f, vec3(0.30, 0.27, 0.16), hell * 0.7);
	ALBEDO = f;
	ROUGHNESS = mix(0.42, 0.6, blatt);
	SPECULAR = 0.5;
	NORMAL_MAP = mix(texture(rinde_n, vec2(UV.x * 2.0, UV.y * 18.0)).rgb, vec3(0.5, 0.5, 1.0), blatt);
	NORMAL_MAP_DEPTH = 0.9;
	RIM = 0.35;
	RIM_TINT = 0.6;
}
