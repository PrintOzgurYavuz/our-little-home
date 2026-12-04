extends Node
## Draws the house's paintings and posters into res://assets/art/*.png.
## Everything is original and procedural (shapes, gradients, our own text),
## so there are no third-party image licences. Needs a rendering window:
##   Godot --path . --windowed --resolution 1280x720 --scene res://tools/generate_art.tscn
## Re-running overwrites the PNGs with identical images (fixed seeds).

const OUT_DIR: String = "res://assets/art/"
## name -> [width px, height px]
const ARTS: Dictionary = {
	"sunset_hills": [1280, 800], "boho_arches": [720, 960], "golden_abstract": [800, 1000],
	"night_sea": [1280, 800], "botanical_line": [600, 800], "home_quote": [700, 900],
	"city_skyline": [1248, 816], "geometric": [1152, 896], "mountains": [1200, 800],
	"flowers_vase": [700, 900], "good_vibes": [600, 800], "butterflies": [600, 800],
	"moon_phases": [1080, 600], "bloom": [500, 700], "space_explore": [700, 1000],
	"retro_game": [600, 800], "football": [600, 850], "adventure": [1024, 704],
}


class Painter extends Node2D:
	var art: String = ""
	var size: Vector2 = Vector2.ZERO
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	var sans: Font = ThemeDB.fallback_font
	var script_font: Font = load("res://assets/fonts/Caveat.ttf")

	func _draw() -> void:
		rng.seed = hash(art)
		call("_" + art)

	# --- helpers ---------------------------------------------------------
	func gradient(top: Color, bottom: Color, from_y: float = 0.0, to_y: float = -1.0) -> void:
		var end_y: float = size.y if to_y < 0.0 else to_y
		var steps: int = int((end_y - from_y) / 2.0)
		for i: int in range(steps):
			var t: float = float(i) / float(maxi(steps - 1, 1))
			draw_rect(Rect2(0, from_y + i * 2.0, size.x, 2.5), top.lerp(bottom, t))

	func ridge(base_y: float, amplitude: float, frequency: float, phase: float, colour: Color, jagged: bool = false) -> void:
		var points: PackedVector2Array = [Vector2(0, size.y)]
		var step: float = 8.0
		var x: float = 0.0
		while x <= size.x + step:
			var y: float = base_y + sin(x * frequency + phase) * amplitude + sin(x * frequency * 2.7 + phase * 1.9) * amplitude * 0.35
			if jagged:
				y = base_y - absf(sin(x * frequency + phase)) * amplitude - absf(sin(x * frequency * 3.1 + phase)) * amplitude * 0.3
			points.append(Vector2(x, y))
			x += step
		points.append(Vector2(size.x, size.y))
		draw_colored_polygon(points, colour)

	func text(value: String, center: Vector2, font_size: int, colour: Color, font: Font = null) -> void:
		var used: Font = sans if font == null else font
		var width: float = used.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		draw_string(used, Vector2(center.x - width / 2.0, center.y), value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, colour)

	func bold_text(value: String, center: Vector2, font_size: int, colour: Color) -> void:
		for offset: Vector2 in [Vector2(-1.5, 0), Vector2(1.5, 0), Vector2(0, -1.5), Vector2(0, 1.5), Vector2.ZERO]:
			text(value, center + offset, font_size, colour)

	func ellipse(center: Vector2, radii: Vector2, colour: Color, angle: float = 0.0) -> void:
		var points: PackedVector2Array = []
		for i: int in range(40):
			var a: float = TAU * float(i) / 40.0
			points.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y).rotated(angle))
		draw_colored_polygon(points, colour)

	func stars(count: int, max_y: float, colour: Color) -> void:
		for i: int in range(count):
			draw_circle(Vector2(rng.randf() * size.x, rng.randf() * max_y), rng.randf_range(0.8, 2.4), colour)

	func heart(center: Vector2, scale_factor: float, colour: Color) -> void:
		draw_circle(center + Vector2(-0.5, -0.3) * scale_factor, 0.55 * scale_factor, colour)
		draw_circle(center + Vector2(0.5, -0.3) * scale_factor, 0.55 * scale_factor, colour)
		draw_colored_polygon(PackedVector2Array([center + Vector2(-1.02, -0.15) * scale_factor, center + Vector2(1.02, -0.15) * scale_factor, center + Vector2(0, 1.1) * scale_factor]), colour)

	# --- living room ------------------------------------------------------
	func _sunset_hills() -> void:
		gradient(Color("f2a65a"), Color("f7d9b5"), 0, size.y * 0.62)
		draw_circle(Vector2(size.x * 0.68, size.y * 0.5), 90, Color("fbe3a8"))
		draw_circle(Vector2(size.x * 0.68, size.y * 0.5), 70, Color("fff1c9"))
		var colours: Array = [Color("c98b7b"), Color("a77467"), Color("7f8a6a"), Color("5f7458"), Color("44583f")]
		for i: int in range(colours.size()):
			ridge(size.y * (0.5 + i * 0.1), 30 - i * 3, 0.004 + i * 0.0015, i * 1.7, colours[i])
		for i: int in range(6):
			var p: Vector2 = Vector2(size.x * (0.2 + i * 0.05), size.y * (0.25 + (i % 3) * 0.04))
			draw_polyline(PackedVector2Array([p + Vector2(-12, -6), p, p + Vector2(12, -6)]), Color("6b4a3e"), 3.0, true)

	func _boho_arches() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("f3e9dc"))
		var arches: Array = [[Vector2(0.5, 0.72), 230.0, Color("c8714f")], [Vector2(0.5, 0.72), 170.0, Color("e7b79a")], [Vector2(0.5, 0.72), 110.0, Color("9aa88a")], [Vector2(0.5, 0.72), 55.0, Color("f3e9dc")]]
		for arch: Array in arches:
			var c: Vector2 = (arch[0] as Vector2) * size
			var r: float = arch[1]
			draw_circle(c, r, arch[2])
			draw_rect(Rect2(c.x - r, c.y, r * 2.0, size.y), arch[2])
		draw_circle(Vector2(size.x * 0.78, size.y * 0.2), 60, Color("e3a948"))
		for i: int in range(9):
			draw_circle(Vector2(size.x * 0.12 + (i % 3) * 22, size.y * 0.12 + (i / 3) * 22), 5, Color("c8714f"))
		draw_rect(Rect2(0, size.y * 0.94, size.x, size.y * 0.06), Color("9aa88a"))

	# --- master bedroom ---------------------------------------------------
	func _golden_abstract() -> void:
		gradient(Color("16343a"), Color("0d1f2b"))
		var gold: Color = Color("d8b36a")
		for i: int in range(5):
			var points: PackedVector2Array = []
			var start: Vector2 = Vector2(rng.randf_range(-50, size.x * 0.3), rng.randf_range(size.y * 0.15, size.y * 0.85))
			for k: int in range(30):
				var t: float = float(k) / 29.0
				points.append(start + Vector2(t * size.x * rng.randf_range(0.9, 1.1), sin(t * 3.0 + i) * 120.0 - t * 160.0))
			draw_polyline(points, gold.darkened(0.15 * (i % 3)), 4.0 + i * 3.0, true)
		ellipse(Vector2(size.x * 0.35, size.y * 0.35), Vector2(150, 110), Color(0.94, 0.92, 0.88, 0.85), 0.4)
		ellipse(Vector2(size.x * 0.66, size.y * 0.68), Vector2(110, 140), Color(0.85, 0.78, 0.65, 0.8), -0.3)
		draw_arc(Vector2(size.x * 0.5, size.y * 0.5), 260, 0.4, 2.6, 60, gold, 3.0, true)
		for i: int in range(80):
			draw_circle(Vector2(rng.randf() * size.x, rng.randf() * size.y), rng.randf_range(1, 3), Color(gold, 0.7))

	func _night_sea() -> void:
		gradient(Color("0b1a33"), Color("2a3f66"), 0, size.y * 0.6)
		stars(160, size.y * 0.55, Color(1, 1, 0.9, 0.8))
		var moon: Vector2 = Vector2(size.x * 0.62, size.y * 0.28)
		for r: int in [140, 110, 90]:
			draw_circle(moon, r, Color(1.0, 0.95, 0.8, 0.06))
		draw_circle(moon, 70, Color("f4ecd2"))
		gradient(Color("1c2c4c"), Color("070f1f"), size.y * 0.6, size.y)
		for i: int in range(28):
			var y: float = size.y * 0.62 + i * 11.0
			var w: float = 160.0 - i * 3.0 + rng.randf_range(-20, 20)
			draw_rect(Rect2(moon.x - w / 2.0 + rng.randf_range(-15, 15), y, w, 3), Color(0.95, 0.85, 0.55, 0.75 - i * 0.02))

	func _botanical_line() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("f4efe6"))
		draw_circle(Vector2(size.x * 0.55, size.y * 0.42), 170, Color("e7cf9e"))
		var ink: Color = Color("3e4a36")
		var stem: PackedVector2Array = []
		for k: int in range(40):
			var t: float = float(k) / 39.0
			stem.append(Vector2(size.x * 0.5 + sin(t * 3.2) * 40.0, size.y * 0.9 - t * size.y * 0.75))
		draw_polyline(stem, ink, 4.0, true)
		for k: int in range(4, 38, 4):
			var p: Vector2 = stem[k]
			var side: float = 1.0 if (k / 4) % 2 == 0 else -1.0
			var leaf: PackedVector2Array = []
			for j: int in range(20):
				var a: float = PI * float(j) / 19.0
				leaf.append(p + Vector2(side * (sin(a) * 70.0 + 10.0), -sin(a) * 18.0 - a * 14.0).rotated(-side * 0.3))
			leaf.append(p)
			draw_polyline(leaf, ink, 3.0, true)
		text("calm", Vector2(size.x * 0.5, size.y * 0.96), 38, ink, script_font)

	# --- halls -------------------------------------------------------------
	func _home_quote() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("f6eee2"))
		draw_rect(Rect2(30, 30, size.x - 60, size.y - 60), Color("c98b7b"), false, 3.0)
		var ink: Color = Color("5b3b33")
		text("Home is", Vector2(size.x / 2.0, size.y * 0.33), 96, ink, script_font)
		text("wherever", Vector2(size.x / 2.0, size.y * 0.47), 96, ink, script_font)
		text("I'm with you", Vector2(size.x / 2.0, size.y * 0.61), 96, ink, script_font)
		heart(Vector2(size.x / 2.0, size.y * 0.76), 32, Color("c96f6f"))
		text("16 . 12", Vector2(size.x / 2.0, size.y * 0.9), 44, Color("a0756a"), script_font)

	func _city_skyline() -> void:
		gradient(Color("3b2f5c"), Color("e89a6a"), 0, size.y * 0.75)
		draw_circle(Vector2(size.x * 0.2, size.y * 0.55), 60, Color("f7c77d"))
		var x: float = 0.0
		var lit: Color = Color("ffd27f")
		while x < size.x:
			var w: float = rng.randf_range(50, 120)
			var h: float = rng.randf_range(size.y * 0.2, size.y * 0.6)
			var top: float = size.y * 0.78 - h
			var shade: Color = Color("241d36").lerp(Color("3a2d4f"), rng.randf())
			draw_rect(Rect2(x, top, w - 4, h), shade)
			var wy: float = top + 12
			while wy < size.y * 0.76:
				var wx: float = x + 8
				while wx < x + w - 14:
					if rng.randf() < 0.35:
						draw_rect(Rect2(wx, wy, 7, 9), lit)
					wx += 14
				wy += 18
			x += w
		gradient(Color("2b2140"), Color("120e1e"), size.y * 0.78, size.y)
		for i: int in range(40):
			draw_rect(Rect2(rng.randf() * size.x, size.y * 0.8 + rng.randf() * size.y * 0.18, rng.randf_range(10, 40), 2), Color(lit, 0.4))

	func _geometric() -> void:
		var palette: Array = [Color("e9c46a"), Color("f4a261"), Color("e76f51"), Color("2a9d8f"), Color("264653"), Color("f1e3d3"), Color("a8c5b9")]
		var cell: float = 128.0
		for gy: int in range(int(size.y / cell) + 1):
			for gx: int in range(int(size.x / cell) + 1):
				var o: Vector2 = Vector2(gx * cell, gy * cell)
				var a: Color = palette[rng.randi_range(0, palette.size() - 1)]
				var b: Color = palette[rng.randi_range(0, palette.size() - 1)]
				if (gx + gy) % 2 == 0:
					draw_colored_polygon(PackedVector2Array([o, o + Vector2(cell, 0), o + Vector2(0, cell)]), a)
					draw_colored_polygon(PackedVector2Array([o + Vector2(cell, 0), o + Vector2(cell, cell), o + Vector2(0, cell)]), b)
				else:
					draw_colored_polygon(PackedVector2Array([o, o + Vector2(cell, 0), o + Vector2(cell, cell)]), a)
					draw_colored_polygon(PackedVector2Array([o, o + Vector2(cell, cell), o + Vector2(0, cell)]), b)
				if rng.randf() < 0.18:
					draw_circle(o + Vector2(cell, cell) / 2.0, cell * 0.3, palette[5])

	func _mountains() -> void:
		gradient(Color("9ec5de"), Color("f3dcc2"), 0, size.y * 0.7)
		draw_circle(Vector2(size.x * 0.75, size.y * 0.25), 55, Color("fff4d6"))
		ridge(size.y * 0.55, 220, 0.006, 0.5, Color("8ea3b8"), true)
		ridge(size.y * 0.62, 170, 0.008, 2.0, Color("6c8299"), true)
		# Snow caps: lighter copy of the far ridge clipped by drawing a band.
		ridge(size.y * 0.7, 120, 0.011, 4.0, Color("4e6a5c"), true)
		ridge(size.y * 0.85, 40, 0.01, 1.0, Color("34503f"))
		for i: int in range(26):
			var base: Vector2 = Vector2(rng.randf() * size.x, size.y * rng.randf_range(0.86, 1.0))
			var h: float = rng.randf_range(40, 90)
			draw_colored_polygon(PackedVector2Array([base + Vector2(-h * 0.25, 0), base + Vector2(h * 0.25, 0), base + Vector2(0, -h)]), Color("22372b"))

	func _flowers_vase() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("efe4d6"))
		draw_rect(Rect2(0, size.y * 0.78, size.x, size.y * 0.22), Color("cdb79e"))
		var vase: PackedVector2Array = []
		var cx: float = size.x / 2.0
		for i: int in range(21):
			var t: float = float(i) / 20.0
			vase.append(Vector2(cx + (70 + sin(t * PI) * 60) , size.y * 0.55 + t * size.y * 0.25))
		for i: int in range(20, -1, -1):
			var t: float = float(i) / 20.0
			vase.append(Vector2(cx - (70 + sin(t * PI) * 60), size.y * 0.55 + t * size.y * 0.25))
		for i: int in range(9):
			var tip: Vector2 = Vector2(cx + rng.randf_range(-190, 190), size.y * rng.randf_range(0.12, 0.42))
			draw_line(Vector2(cx, size.y * 0.58), tip, Color("5d7a4a"), 4.0, true)
			var petal: Color = [Color("e88a95"), Color("f2c14e"), Color("f7f0e8"), Color("c86b85")][i % 4]
			for p: int in range(6):
				draw_circle(tip + Vector2(22, 0).rotated(TAU * p / 6.0), 18, petal)
			draw_circle(tip, 12, Color("f0b44c"))
		draw_colored_polygon(vase, Color("5f8fa3"))
		draw_rect(Rect2(cx - 72, size.y * 0.55, 144, 12), Color("4b7486"))

	# --- girl's room -------------------------------------------------------
	func _good_vibes() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("f7c6d0"))
		for i: int in range(7):
			var points: PackedVector2Array = []
			for k: int in range(40):
				var x: float = size.x * float(k) / 39.0
				points.append(Vector2(x, 60 + i * 120 + sin(x * 0.03 + i) * 14))
			draw_polyline(points, Color(1, 1, 1, 0.45), 6.0, true)
		bold_text("GOOD", Vector2(size.x / 2, size.y * 0.38), 120, Color("d6457a"))
		bold_text("VIBES", Vector2(size.x / 2, size.y * 0.55), 120, Color("ffffff"))
		bold_text("ONLY", Vector2(size.x / 2, size.y * 0.72), 120, Color("d6457a"))
		heart(Vector2(size.x * 0.18, size.y * 0.88), 22, Color("ffffff"))
		heart(Vector2(size.x * 0.82, size.y * 0.12), 18, Color("d6457a"))

	func _butterflies() -> void:
		gradient(Color("e6dcf5"), Color("f9e3ec"))
		var colours: Array = [Color("b48ee0"), Color("f29bb8"), Color("8fc8e8"), Color("f6c56a"), Color("a6d9a8")]
		for i: int in range(7):
			var c: Vector2 = Vector2(rng.randf_range(90, size.x - 90), rng.randf_range(90, size.y * 0.72))
			var s: float = rng.randf_range(0.6, 1.2)
			var angle: float = rng.randf_range(-0.5, 0.5)
			var col: Color = colours[i % colours.size()]
			for side: float in [-1.0, 1.0]:
				ellipse(c + Vector2(side * 30, -18).rotated(angle) * s, Vector2(32, 26) * s, col, angle + side * 0.4)
				ellipse(c + Vector2(side * 24, 18).rotated(angle) * s, Vector2(22, 18) * s, col.darkened(0.15), angle - side * 0.4)
			ellipse(c, Vector2(6, 30) * s, Color("4b3b55"), angle)
		text("spread your wings", Vector2(size.x / 2, size.y * 0.9), 70, Color("6b4b8a"), script_font)

	func _moon_phases() -> void:
		gradient(Color("2e1f3e"), Color("4a2f55"))
		stars(120, size.y, Color(1, 0.95, 0.9, 0.7))
		var count: int = 7
		for i: int in range(count):
			var c: Vector2 = Vector2(size.x * (i + 0.5) / count, size.y * 0.46)
			var r: float = 52.0
			draw_circle(c, r, Color("f6e7c8"))
			var phase: float = float(i) / float(count - 1)
			var offset: float = (phase - 0.5) * 4.0 * r
			if i != count / 2:
				draw_circle(c + Vector2(offset, 0), r * 1.02, Color("3a284a"))
		text("dream big", Vector2(size.x / 2, size.y * 0.85), 64, Color("f6e7c8"), script_font)

	func _bloom() -> void:
		gradient(Color("fde2e4"), Color("fff1e6"))
		var c: Vector2 = Vector2(size.x / 2, size.y * 0.42)
		draw_line(c + Vector2(0, 60), Vector2(c.x - 20, size.y * 0.82), Color("6a994e"), 8.0, true)
		ellipse(Vector2(c.x - 50, size.y * 0.68), Vector2(45, 16), Color("6a994e"), -0.5)
		for i: int in range(14):
			var a: float = TAU * float(i) / 14.0
			ellipse(c + Vector2(cos(a), sin(a)) * 85.0, Vector2(70, 26), Color("ffffff"), a)
		draw_circle(c, 52, Color("f6bd60"))
		for i: int in range(18):
			draw_circle(c + Vector2(rng.randf_range(-30, 30), rng.randf_range(-30, 30)), 4, Color("e09f3e"))
		text("bloom where", Vector2(c.x, size.y * 0.89), 60, Color("b56576"), script_font)
		text("you are planted", Vector2(c.x, size.y * 0.96), 48, Color("b56576"), script_font)

	# --- boy's room --------------------------------------------------------
	func _space_explore() -> void:
		gradient(Color("070b1f"), Color("1d1640"))
		stars(260, size.y, Color(1, 1, 1, 0.85))
		var planet: Vector2 = Vector2(size.x * 0.62, size.y * 0.34)
		draw_circle(planet, 130, Color("d9875a"))
		draw_circle(planet + Vector2(-30, -30), 100, Color("e8a170"))
		ellipse(planet, Vector2(220, 40), Color(0.9, 0.8, 0.6, 0.75), -0.3)
		draw_circle(planet, 125, Color(0, 0, 0, 0))
		draw_circle(Vector2(size.x * 0.2, size.y * 0.18), 40, Color("6fb3d9"))
		draw_circle(Vector2(size.x * 0.85, size.y * 0.62), 24, Color("b9c7d6"))
		var r: Vector2 = Vector2(size.x * 0.3, size.y * 0.62)
		draw_colored_polygon(PackedVector2Array([r + Vector2(0, -90), r + Vector2(28, -30), r + Vector2(28, 50), r + Vector2(-28, 50), r + Vector2(-28, -30)]), Color("eeeeee"))
		draw_circle(r + Vector2(0, -20), 13, Color("4aa3df"))
		draw_colored_polygon(PackedVector2Array([r + Vector2(-28, 20), r + Vector2(-50, 60), r + Vector2(-28, 50)]), Color("e04f4f"))
		draw_colored_polygon(PackedVector2Array([r + Vector2(28, 20), r + Vector2(50, 60), r + Vector2(28, 50)]), Color("e04f4f"))
		draw_colored_polygon(PackedVector2Array([r + Vector2(-18, 52), r + Vector2(18, 52), r + Vector2(0, 110)]), Color("ffb347"))
		bold_text("EXPLORE", Vector2(size.x / 2, size.y * 0.86), 92, Color("ffffff"))
		text("THE UNIVERSE", Vector2(size.x / 2, size.y * 0.93), 40, Color("9fc6ff"))

	func _retro_game() -> void:
		gradient(Color("12062b"), Color("2d0b45"), 0, size.y * 0.55)
		draw_circle(Vector2(size.x / 2, size.y * 0.5), 140, Color("ff6ec7"))
		for i: int in range(6):
			draw_rect(Rect2(0, size.y * 0.42 + i * 16, size.x, 6), Color("2d0b45"))
		draw_rect(Rect2(0, size.y * 0.55, size.x, size.y * 0.45), Color("12062b"))
		var cyan: Color = Color("37f0ff")
		for i: int in range(12):
			var y: float = size.y * 0.55 + pow(float(i) / 11.0, 2.0) * size.y * 0.45
			draw_line(Vector2(0, y), Vector2(size.x, y), cyan, 2.0)
		for i: int in range(-8, 9):
			draw_line(Vector2(size.x / 2, size.y * 0.55), Vector2(size.x / 2 + i * 120, size.y), cyan, 2.0)
		# Pixel controller.
		var px: float = 14.0
		var o: Vector2 = Vector2(size.x / 2 - 7 * px, size.y * 0.2)
		var pad: Array = ["..XXXXXXXXXX..", ".XXXXXXXXXXXX.", "XX.XXXXXXXX.XX", "X...XXXXXX.X.X", "XX.XXXXXXXX.XX", "XXXXX....XXXXX", ".XXX......XXX."]
		for row: int in range(pad.size()):
			for col: int in range((pad[row] as String).length()):
				if (pad[row] as String)[col] == "X":
					draw_rect(Rect2(o + Vector2(col, row) * px, Vector2(px - 1, px - 1)), Color("f5f5f5"))
		bold_text("GAME ON", Vector2(size.x / 2, size.y * 0.15), 76, Color("ff6ec7"))

	func _football() -> void:
		for i: int in range(10):
			draw_rect(Rect2(0, i * size.y / 10.0, size.x, size.y / 10.0 + 1), Color("3f8f4a") if i % 2 == 0 else Color("4aa055"))
		draw_arc(Vector2(size.x / 2, size.y * 0.5), 150, 0, TAU, 64, Color(1, 1, 1, 0.6), 4.0)
		draw_line(Vector2(0, size.y * 0.5), Vector2(size.x, size.y * 0.5), Color(1, 1, 1, 0.6), 4.0)
		var c: Vector2 = Vector2(size.x / 2, size.y * 0.5)
		draw_circle(c, 110, Color("fafafa"))
		var pentagon: PackedVector2Array = []
		for i: int in range(5):
			pentagon.append(c + Vector2(0, -36).rotated(TAU * i / 5.0))
		draw_colored_polygon(pentagon, Color("222222"))
		for i: int in range(5):
			var d: Vector2 = Vector2(0, -88).rotated(TAU * i / 5.0 + PI / 5.0)
			var p: PackedVector2Array = []
			for k: int in range(5):
				p.append(c + d + Vector2(0, -20).rotated(TAU * k / 5.0 + PI / 5.0 * i))
			draw_colored_polygon(p, Color("222222"))
		bold_text("NEVER", Vector2(size.x / 2, size.y * 0.13), 84, Color("ffffff"))
		bold_text("GIVE UP", Vector2(size.x / 2, size.y * 0.92), 84, Color("ffe066"))

	func _adventure() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("f2e6cf"))
		var c: Vector2 = Vector2(size.x / 2, size.y * 0.45)
		draw_circle(c, 250, Color("2f4858"))
		draw_circle(c, 240, Color("f6b26b"))
		draw_circle(c + Vector2(80, -60), 50, Color("fde8b0"))
		var mountains: PackedVector2Array = [c + Vector2(-240, 90), c + Vector2(-120, -80), c + Vector2(-40, 20), c + Vector2(50, -120), c + Vector2(240, 90)]
		draw_colored_polygon(mountains, Color("2f4858"))
		draw_colored_polygon(PackedVector2Array([c + Vector2(50, -120), c + Vector2(80, -78), c + Vector2(20, -78)]), Color("ffffff"))
		draw_rect(Rect2(c.x - 240, c.y + 88, 480, 160), Color(0, 0, 0, 0))
		bold_text("ADVENTURE AWAITS", Vector2(size.x / 2, size.y * 0.93), 64, Color("2f4858"))


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	for art: String in ARTS:
		var dimensions: Array = ARTS[art]
		var viewport: SubViewport = SubViewport.new()
		viewport.size = Vector2i(int(dimensions[0]), int(dimensions[1]))
		viewport.transparent_bg = false
		viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
		var painter: Painter = Painter.new()
		painter.art = art
		painter.size = Vector2(viewport.size)
		viewport.add_child(painter)
		add_child(viewport)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var image: Image = viewport.get_texture().get_image()
		var error: Error = image.save_png(OUT_DIR + art + ".png")
		print("art ", art, " -> ", error)
		viewport.queue_free()
	get_tree().quit(0)
