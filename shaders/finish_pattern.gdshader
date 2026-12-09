// Wall and floor finishes drawn in code (wallpapers, tiles, parquet, stone).
// World-space mapping: floors use x/z, walls use the wall's own plane, so a
// pattern runs on across separate wall panels without seams or stretching.
// Pattern ids are listed in scripts/house/finish_library.gd (PATTERNS).
shader_type spatial;
render_mode cull_back;

uniform int pattern = 1;
uniform vec3 color_a : source_color = vec3(0.9, 0.88, 0.84);
uniform vec3 color_b : source_color = vec3(0.6, 0.55, 0.5);
uniform vec3 color_c : source_color = vec3(0.3, 0.28, 0.26);
uniform float scale = 0.5;
uniform float rough = 0.8;
uniform float jitter = 0.08;
uniform sampler2D detail_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float detail_mix = 0.0;

varying vec3 wpos;
varying vec3 wnrm;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec2 hash22(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash12(i), hash12(i + vec2(1.0, 0.0)), u.x),
			mix(hash12(i + vec2(0.0, 1.0)), hash12(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 5; i++) {
		v += a * vnoise(p);
		p *= 2.03;
		a *= 0.5;
	}
	return v;
}

// 1 inside a line of half-width w around d == 0, softened by the pixel size.
float band(float d, float w) {
	float fw = max(fwidth(d), 1e-5);
	return 1.0 - smoothstep(w - fw, w + fw, abs(d));
}

// Distance to the nearest edge of a unit cell for local coordinates f in [0,1).
float edge_dist(vec2 f, vec2 size) {
	vec2 d = min(f, size - f);
	return min(d.x, d.y);
}

// Wood grain from the detail texture, centred on 1.0, for a plank-local position.
// Only its brightness is used, so the plank keeps the finish's own colour.
vec3 grain(vec2 along_across, float seed) {
	vec2 uv = vec2(along_across.x * 0.45 + seed * 7.13, along_across.y * 0.12 + seed * 3.71);
	float l = dot(texture(detail_tex, uv).rgb, vec3(0.299, 0.587, 0.114));
	return vec3(mix(1.0, l / 0.40, detail_mix));
}

vec3 tint(vec3 base, float h) {
	return base * (1.0 + (h - 0.5) * 2.0 * jitter);
}

vec4 hexagon(vec2 p) {
	vec2 q = vec2(p.x * 2.0 * 0.5773503, p.y + p.x * 0.5773503);
	vec2 pi = floor(q);
	vec2 pf = fract(q);
	float v = mod(pi.x + pi.y, 3.0);
	float ca = step(1.0, v);
	float cb = step(2.0, v);
	vec2 ma = step(pf.xy, pf.yx);
	float e = dot(ma, 1.0 - pf.yx + ca * (pf.x + pf.y - 1.0) + cb * (pf.yx - 2.0 * pf.xy));
	return vec4(pi + ca - cb * ma, e, 0.0);
}

void fragment() {
	vec2 uv;
	bool is_floor = abs(wnrm.y) > 0.5;
	if (is_floor) {
		uv = wpos.xz;
	} else if (abs(wnrm.x) > abs(wnrm.z)) {
		uv = vec2(wpos.z, wpos.y);
	} else {
		uv = vec2(wpos.x, wpos.y);
	}
	vec2 p = uv / scale;
	vec3 col = color_a;
	float r = rough;
	float h_local = mod(wpos.y + 0.001, 3.0);

	if (pattern == 1) { // stripes
		col = mix(color_a, color_b, step(0.5, fract(p.x)));
	} else if (pattern == 2) { // pinstripe
		col = mix(color_a, color_b, band(fract(p.x) - 0.5, 0.06));
	} else if (pattern == 3) { // gingham
		float hx = step(0.5, fract(p.x));
		float hy = step(0.5, fract(p.y));
		col = hx * hy > 0.5 ? color_c : (hx + hy > 0.5 ? color_b : color_a);
	} else if (pattern == 4) { // small floral
		vec2 q = p;
		q.x += step(1.0, mod(floor(q.y), 2.0)) * 0.5;
		vec2 c = fract(q) - 0.5;
		float ang = atan(c.y, c.x);
		float rr = length(c);
		float petal = 0.2 + 0.07 * cos(5.0 * ang);
		col = rr < petal ? color_b : color_a;
		col = rr < 0.07 ? color_c : col;
		vec2 leaf = c - vec2(0.27, -0.22);
		col = length(leaf * vec2(1.0, 2.2)) < 0.08 ? mix(color_c, vec3(0.35, 0.5, 0.3), 0.7) : col;
	} else if (pattern == 5) { // botanical leaves
		vec2 cell = floor(p);
		vec2 c = fract(p) - 0.5;
		float a = (hash12(cell) - 0.5) * 2.2;
		mat2 rot = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
		vec2 lc = rot * c;
		float leaf = length(lc * vec2(2.6, 1.0)) - 0.36;
		col = leaf < 0.0 ? mix(color_b, color_c, step(0.0, lc.x) * 0.35) : color_a;
		col = (leaf < 0.0 && abs(lc.x) < 0.012) ? color_c : col;
	} else if (pattern == 6) { // geometric triangles
		vec2 f = fract(p);
		float tri = step(f.x, f.y);
		float alt = mod(floor(p.x) + floor(p.y), 2.0);
		col = tri > 0.5 ? (alt > 0.5 ? color_b : color_a) : (alt > 0.5 ? color_a : color_c);
	} else if (pattern == 7) { // damask lattice
		vec2 f = fract(p) - 0.5;
		float d = abs(f.x) + abs(f.y);
		float motif = length(f * vec2(1.6, 1.0));
		col = color_a;
		col = mix(col, color_b, band(d - 0.48, 0.025));
		col = motif < 0.18 ? color_b : col;
		col = (motif < 0.3 && motif > 0.26) ? color_b : col;
		col = mix(col, color_b, band(f.x, 0.01) * step(motif, 0.3));
	} else if (pattern == 8) { // art deco fans
		vec2 q = p;
		q.x += step(1.0, mod(floor(q.y * 2.0), 2.0)) * 0.5;
		vec2 c = vec2(fract(q.x) - 0.5, fract(q.y * 2.0) * 0.5);
		float rr = length(c);
		float rings = band(fract(rr * 6.0) - 0.5, 0.08);
		col = rr < 0.5 ? mix(color_a, color_b, rings) : color_a;
		col = mix(col, color_c, band(rr - 0.5, 0.02));
	} else if (pattern == 9) { // 70s circles
		vec2 c = fract(p) - 0.5;
		float rr = length(c);
		float k = floor(rr * 8.0);
		col = rr < 0.5 ? (mod(k, 3.0) < 1.0 ? color_a : (mod(k, 3.0) < 2.0 ? color_b : color_c)) : color_b;
	} else if (pattern == 10) { // memphis
		vec2 cell = floor(p);
		vec2 c = fract(p);
		float h = hash12(cell);
		col = color_a;
		float squig = c.y - 0.5 - 0.08 * sin(c.x * 18.85);
		if (h < 0.33) {
			col = mix(col, color_b, band(squig, 0.03));
		} else if (h < 0.66) {
			col = length(c - 0.5) < 0.16 ? color_c : col;
		} else {
			vec2 t = c - vec2(0.5, 0.3);
			col = (t.y > 0.0 && abs(t.x) < 0.25 - t.y * 0.6) ? vec3(0.96, 0.8, 0.2) : col;
		}
		vec2 dots = fract(p * 6.0) - 0.5;
		col = length(dots) < 0.06 ? vec3(0.12) : col;
	} else if (pattern == 11) { // checker
		col = mod(floor(p.x) + floor(p.y), 2.0) > 0.5 ? color_b : color_a;
		vec2 f = fract(p);
		col = mix(col, color_c, 1.0 - smoothstep(0.0, 0.012, edge_dist(f, vec2(1.0))));
	} else if (pattern == 12) { // herringbone, planks 1 x 4 in width units
		float n = 4.0;
		vec2 g = floor(p);
		float d = g.x - g.y;
		float m = floor((d + n) / (2.0 * n));
		float xp = g.x - m * n;
		float yp = g.y + m * n;
		float dp = xp - yp;
		vec2 la;
		vec2 id;
		if (dp >= 0.0) {
			la = vec2(dp + fract(p.x), fract(p.y));
			id = vec2(m * 3.1 + yp, 0.0);
		} else {
			la = vec2(-1.0 - dp + fract(p.y), fract(p.x));
			id = vec2(m * 3.1 + xp, 1.0);
		}
		float h = hash12(id + 0.5);
		col = tint(mix(color_a, color_b, step(0.5, h) * 0.5), hash12(id * 1.7)) * grain(la, h);
		float e = min(min(la.y, 1.0 - la.y), min(la.x, n - la.x));
		col = mix(col, color_c, 1.0 - smoothstep(0.0, 0.03, e));
	} else if (pattern == 13) { // chevron
		float w = 1.0;
		float colm = floor(p.x / w);
		float lx = fract(p.x / w);
		float side = mod(colm, 2.0);
		float v = p.y + (side < 0.5 ? lx : 1.0 - lx) * w;
		float idx = floor(v / 0.25);
		float h = hash12(vec2(colm, idx));
		col = tint(mix(color_a, color_b, step(0.6, h) * 0.5), h) * grain(vec2(lx * 1.4, fract(v / 0.25)), h);
		float e = min(min(lx, 1.0 - lx) * 4.0, min(fract(v / 0.25), 1.0 - fract(v / 0.25)));
		col = mix(col, color_c, 1.0 - smoothstep(0.0, 0.06, e));
	} else if (pattern == 14) { // parquet squares
		vec2 g = floor(p);
		vec2 f = fract(p);
		bool flip = mod(g.x + g.y, 2.0) > 0.5;
		vec2 lf = flip ? f.yx : f;
		float idx = floor(lf.y * 4.0);
		float h = hash12(g * 4.0 + idx);
		col = tint(mix(color_a, color_b, step(0.5, hash12(g)) * 0.4), h) * grain(vec2(lf.x, fract(lf.y * 4.0)), h);
		float e = min(edge_dist(f, vec2(1.0)), min(fract(lf.y * 4.0), 1.0 - fract(lf.y * 4.0)) * 0.25);
		col = mix(col, color_c, 1.0 - smoothstep(0.0, 0.01, e));
	} else if (pattern == 15) { // hexagon tile
		vec4 hx = hexagon(p * 2.0);
		col = tint(color_a, hash12(hx.xy));
		col = mix(col, color_b, 1.0 - smoothstep(0.03, 0.07, hx.z));
	} else if (pattern == 16) { // terrazzo
		col = mix(color_a, color_a * 0.96, fbm(p * 3.0));
		for (int layer = 0; layer < 2; layer++) {
			float s = layer == 0 ? 6.0 : 14.0;
			vec2 q = p * s;
			vec2 g = floor(q);
			for (int j = -1; j <= 1; j++) {
				for (int i = -1; i <= 1; i++) {
					vec2 cell = g + vec2(float(i), float(j));
					vec2 o = hash22(cell + float(layer) * 17.0);
					vec2 dd = q - cell - o;
					float hh = hash12(cell * 1.3 + float(layer));
					float rad = layer == 0 ? 0.22 : 0.18;
					if (hh < 0.55 && length(dd * vec2(1.0, 1.0 + hh)) < rad) {
						col = hh < 0.25 ? color_b : color_c;
					}
				}
			}
		}
		r = rough;
	} else if (pattern == 17) { // marble
		float n = fbm(p * 1.3);
		float v = abs(sin((p.x * 0.9 + p.y * 0.5 + n * 3.4) * 3.14159));
		float vein = pow(1.0 - v, 22.0);
		float vein2 = pow(1.0 - abs(sin((p.x * 2.1 - p.y * 1.1 + n * 5.0) * 3.14159)), 40.0);
		col = mix(color_a, color_a * 0.94, fbm(p * 4.0));
		col = mix(col, color_b, clamp(vein * 0.9 + vein2 * 0.5, 0.0, 1.0));
	} else if (pattern == 18 || pattern == 19) { // brick / subway tile, running bond
		vec2 sz = pattern == 18 ? vec2(0.215, 0.075) : vec2(0.15, 0.075);
		vec2 q = uv / sz * (0.5 / scale);
		float row = floor(q.y);
		q.x += mod(row, 2.0) * 0.5;
		vec2 g = floor(q);
		vec2 f = fract(q);
		float h = hash12(g);
		col = pattern == 18 ? mix(color_a, color_c, h * 0.6) * (0.9 + 0.2 * vnoise(q * 9.0)) : tint(color_a, h);
		float e = min(f.x * sz.x, min((1.0 - f.x) * sz.x, min(f.y * sz.y, (1.0 - f.y) * sz.y)));
		col = mix(col, color_b, 1.0 - smoothstep(0.004, 0.008, e));
	} else if (pattern == 20) { // wainscoting: panels below a rail, paint above
		float rail = 0.95;
		if (h_local < rail) {
			col = color_b;
			float px = fract(p.x);
			float py = h_local;
			float frame = min(min(px, 1.0 - px) * scale, min(py - 0.14, rail - 0.1 - py));
			col = mix(col, color_b * 0.82, band(frame - 0.06, 0.006));
			col = h_local < 0.12 ? color_b * 0.9 : col;
		}
		col = mix(col, color_c, step(rail - 0.04, h_local) * step(h_local, rail + 0.02));
	} else if (pattern == 21) { // beadboard
		float f = fract(p.x);
		col = color_a * (1.0 - 0.18 * band(f, 0.04)) * (1.0 + 0.05 * band(f - 0.5, 0.25));
	} else if (pattern == 22) { // wood panelling, vertical boards
		float b = floor(p.x);
		float f = fract(p.x);
		float h = hash12(vec2(b, 3.0));
		col = tint(mix(color_a, color_b, h * 0.5), h) * grain(vec2(uv.y / 1.2, f), h);
		col = mix(col, color_c, band(f, 0.02));
	} else if (pattern == 23) { // encaustic tile
		vec2 g = floor(p);
		vec2 c = fract(p) - 0.5;
		float ang = atan(c.y, c.x);
		float rr = length(c);
		col = color_a;
		col = rr < 0.3 + 0.08 * cos(4.0 * ang) ? color_b : col;
		col = rr < 0.08 ? color_c : col;
		vec2 corner = 0.5 - abs(c);
		col = length(corner) < 0.16 ? color_c : col;
		col = mix(col, color_c, band(max(abs(c.x), abs(c.y)) - 0.44, 0.012));
		col = mix(col, color_a * 0.8, 1.0 - smoothstep(0.0, 0.012, edge_dist(c + 0.5, vec2(1.0))));
	} else if (pattern == 24) { // zellige, hand-made glazed squares
		vec2 g = floor(p);
		vec2 f = fract(p);
		float h = hash12(g);
		col = mix(color_a, color_b, h) * (0.92 + 0.12 * vnoise(p * 7.0 + h * 10.0));
		col = mix(col, color_c, 1.0 - smoothstep(0.0, 0.04, edge_dist(f, vec2(1.0))));
		r = 0.22;
	} else if (pattern == 25) { // floor boards, staggered planks along x
		float row = floor(p.y);
		float off = hash12(vec2(row, 1.0)) * 6.0;
		float len = 6.0;
		float along = (p.x + off) / len;
		float idx = floor(along);
		float h = hash12(vec2(row, idx));
		vec2 la = vec2(fract(along) * len, fract(p.y));
		col = tint(mix(color_a, color_b, step(0.55, h) * 0.6), hash12(vec2(idx, row) * 1.9)) * grain(la, h);
		float e = min(min(la.y, 1.0 - la.y), min(la.x, len - la.x) * 0.5);
		col = mix(col, color_c, 1.0 - smoothstep(0.0, 0.035, e));
	} else if (pattern == 26) { // concrete
		float n = fbm(p * 2.0);
		col = mix(color_a, color_b, smoothstep(0.3, 0.75, n));
		col *= 1.0 - 0.18 * step(0.996, hash12(floor(p * 140.0)));
	} else if (pattern == 27) { // limewash
		float n = fbm(p * 0.8 + fbm(p * 1.7) * 0.8);
		col = mix(color_a, color_b, smoothstep(0.25, 0.8, n));
	} else if (pattern == 28) { // sisal weave
		vec2 q = p * 30.0;
		vec2 g = floor(q);
		vec2 f = fract(q);
		bool horiz = mod(g.x + g.y, 2.0) > 0.5;
		float stripe = horiz ? f.y : f.x;
		col = mix(color_a, color_b, 0.5 + 0.5 * sin(stripe * 6.2831 * 2.0)) * (0.9 + 0.2 * hash12(g));
	} else if (pattern == 29) { // cork
		float n = fbm(p * 18.0);
		col = mix(color_a, color_b, smoothstep(0.35, 0.7, n));
		col *= 1.0 - 0.3 * step(0.93, hash12(floor(p * 90.0)));
	} else if (pattern == 30) { // square tiles with grout
		vec2 g = floor(p);
		vec2 f = fract(p);
		col = tint(mix(color_a, color_c, hash12(g * 2.3) * 0.25), hash12(g)) * (0.95 + 0.1 * vnoise(p * 5.0));
		col = mix(col, color_b, 1.0 - smoothstep(0.0, 0.02, edge_dist(f, vec2(1.0))));
	} else if (pattern == 31) { // stars on a night sky (kids)
		vec2 q = p;
		q.x += step(1.0, mod(floor(q.y), 2.0)) * 0.5;
		vec2 g = floor(q);
		vec2 c = fract(q) - 0.5 + (hash22(g) - 0.5) * 0.3;
		float ang = atan(c.y, c.x);
		float star = 0.055 + 0.13 * pow(0.5 + 0.5 * cos(5.0 * (ang - 1.5708)), 4.0);
		col = (length(c) < star && hash12(g + 3.1) > 0.35) ? color_b : color_a;
		vec2 dot_p = fract(q * 3.0 + 0.37) - 0.5;
		col = (length(dot_p) < 0.06 && hash12(floor(q * 3.0)) > 0.6) ? color_c : col;
	} else if (pattern == 32) { // soft clouds (kids)
		vec2 q = p;
		q.x += step(1.0, mod(floor(q.y), 2.0)) * 0.5;
		vec2 c = fract(q) - vec2(0.5, 0.45);
		float d = min(min(length(c - vec2(-0.13, 0.0)) - 0.12, length(c - vec2(0.0, 0.06)) - 0.16), length(c - vec2(0.14, 0.0)) - 0.12);
		d = min(d, max(abs(c.x) - 0.24, abs(c.y + 0.04) - 0.07));
		col = d < 0.0 ? color_b : color_a;
		col = (d > 0.0 && d < 0.02 && c.y < -0.06) ? mix(color_a, color_c, 0.35) : col;
	} else if (pattern == 33) { // polka dots in two colours (kids)
		vec2 q = p;
		q.x += step(1.0, mod(floor(q.y), 2.0)) * 0.5;
		vec2 g = floor(q);
		float big = length(fract(q) - 0.5);
		col = big < 0.18 ? (hash12(g) > 0.5 ? color_b : color_c) : color_a;
	} else if (pattern == 34) { // rainbow arches (kids)
		vec2 q = p;
		q.x += step(1.0, mod(floor(q.y), 2.0)) * 0.5;
		vec2 c = fract(q) - vec2(0.5, 0.3);
		float rr = length(c);
		col = color_a;
		if (c.y > 0.0) {
			col = rr < 0.33 && rr > 0.27 ? color_b : col;
			col = rr < 0.27 && rr > 0.21 ? color_c : col;
			col = rr < 0.21 && rr > 0.15 ? mix(color_b, color_c, 0.5) : col;
		}
	} else if (pattern == 35) { // foam puzzle mat (kids floors)
		vec2 g = floor(p);
		vec2 f = fract(p);
		float pick = mod(g.x + g.y * 2.0, 3.0);
		col = pick < 0.5 ? color_a : (pick < 1.5 ? color_b : color_c);
		float edge = edge_dist(f, vec2(1.0));
		vec2 tab = vec2(abs(f.x - 0.5), min(f.y, 1.0 - f.y));
		float teeth = step(length(vec2(abs(f.x - 0.5), f.y)) , 0.09) + step(length(vec2(f.x, abs(f.y - 0.5))), 0.09);
		col = mix(col, col * 0.85, 1.0 - smoothstep(0.0, 0.012, edge));
		col = teeth > 0.0 ? col * 0.92 : col;
		col *= 0.97 + 0.06 * vnoise(p * 40.0);
		r = 0.9;
	}

	ALBEDO = col;
	ROUGHNESS = r;
	SPECULAR = 0.35;
}
