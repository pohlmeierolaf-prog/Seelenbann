class_name CreatureArt
extends RefCounted
## Kreaturen per Code: dunkle Umrisse, Licht von oben links, Ruhe-Animationen.
## Koordinaten etwa -15..15, Boden bei y≈10. Blickrichtung: rechts.

const OUT := Color("0a0608")


## Füllt ein Vieleck; ist es (durch Animation) kurz ungültig, wird die konvexe Hülle gezeichnet.
static func _fill(ci: CanvasItem, poly: PackedVector2Array, col: Color) -> void:
	if Geometry2D.triangulate_polygon(poly).is_empty():
		poly = Geometry2D.convex_hull(poly)
	ci.draw_colored_polygon(poly, col)


static func _c(ci: CanvasItem, p: Vector2, r: float, col: Color, outline := true) -> void:
	if outline:
		ci.draw_circle(p, r + 0.75, OUT)
	ci.draw_circle(p, r, col)


static func _shade_c(ci: CanvasItem, p: Vector2, r: float, col: Color) -> void:
	## Kugel mit Umriss, Schatten unten rechts, Glanz oben links
	_c(ci, p, r, col)
	ci.draw_circle(p + Vector2(r * 0.25, r * 0.3), r * 0.7, col.darkened(0.25))
	ci.draw_circle(p + Vector2(-r * 0.1, -r * 0.1), r * 0.62, col)
	ci.draw_circle(p + Vector2(-r * 0.35, -r * 0.38), r * 0.28, col.lightened(0.25))


static func _p(ci: CanvasItem, pts: Array, col: Color, outline := true) -> void:
	var poly := PackedVector2Array(pts)
	_fill(ci, poly, col)
	if outline:
		poly.append(poly[0])
		ci.draw_polyline(poly, OUT, 0.8)


static func _line(ci: CanvasItem, pts: Array, col: Color, w: float) -> void:
	var l := PackedVector2Array(pts)
	ci.draw_polyline(l, OUT, w + 1.4)
	ci.draw_polyline(l, col, w)


static func _glow_eye(ci: CanvasItem, p: Vector2, col: Color, r := 0.9) -> void:
	ci.draw_circle(p, r + 1.4, Color(col, 0.18))
	ci.draw_circle(p, r, col)
	ci.draw_circle(p + Vector2(-r * 0.3, -r * 0.3), r * 0.35, Color(1, 1, 1, 0.8))


static func draw(ci: CanvasItem, species: String, t: float) -> void:
	var bob := sin(t * 3.0) * 0.7
	match species:
		"grabmotte":
			ci.draw_set_transform(Vector2(0, bob - 2))
			_moth(ci, t, false)
		"totenfalter":
			ci.draw_set_transform(Vector2(0, bob - 5), 0, Vector2(1.3, 1.3))
			_moth(ci, t, true)
		"knochenwelpe":
			ci.draw_set_transform(Vector2.ZERO)
			_hound(ci, t, false)
		"gruftwolf":
			ci.draw_set_transform(Vector2(0, -3), 0, Vector2(1.3, 1.3))
			_hound(ci, t, true)
		"irrlicht":
			ci.draw_set_transform(Vector2(0, bob))
			_flame(ci, t, false)
		"seelenflamme":
			ci.draw_set_transform(Vector2(0, bob - 3), 0, Vector2(1.3, 1.3))
			_flame(ci, t, true)
		"blutegel":
			ci.draw_set_transform(Vector2.ZERO)
			_leech(ci, t)
		"kraehenbalg":
			ci.draw_set_transform(Vector2(0, bob))
			_crow(ci, t)
		_:
			ci.draw_circle(Vector2.ZERO, 8, Color.MAGENTA)
	ci.draw_set_transform(Vector2.ZERO)


# --- Grabmotte / Totenfalter -------------------------------------------------

static func _moth(ci: CanvasItem, t: float, big: bool) -> void:
	var f := sin(t * 9.0) * 0.22
	var wing := Color("2e2238") if big else Color("4a3a5e")
	var wing_lo := Color("5a1a2a") if big else Color("6a5684")
	var vein := wing.darkened(0.35)
	var spot := Color("d0a0a8") if big else Color("c8b8e0")
	for sx: float in [-1.0, 1.0]:
		var lift := 1.0 - f
		# Hinterflügel
		_p(ci, [Vector2(-1.5 * sx, 0), Vector2(-10 * sx, 2), Vector2(-11.5 * sx, 6.5), Vector2(-7 * sx, 9), Vector2(-2.5 * sx, 4)], wing_lo)
		ci.draw_line(Vector2(-2 * sx, 1), Vector2(-9 * sx, 6), wing_lo.darkened(0.3), 0.5)
		# Vorderflügel (mit Flattern)
		var tip := Vector2(-13.5 * sx, -12.5 * lift)
		var edge: Array
		if big:
			edge = [Vector2(-15.5 * sx, -7 * lift), Vector2(-13.8 * sx, -5.6 * lift), Vector2(-14.6 * sx, -4.2 * lift), Vector2(-12.6 * sx, -3), Vector2(-13 * sx, -1.4)]
		else:
			edge = [Vector2(-15.2 * sx, -7 * lift), Vector2(-12.5 * sx, -2)]
		var pts: Array = [Vector2(-1.5 * sx, -3), Vector2(-6 * sx, -11 * lift), tip]
		pts.append_array(edge)
		pts.append(Vector2(-5 * sx, 0))
		_p(ci, pts, wing)
		_fill(ci, PackedVector2Array([Vector2(-2 * sx, -3), Vector2(-6 * sx, -10.5 * lift), Vector2(-9 * sx, -9 * lift), Vector2(-4 * sx, -2.5)]), wing.lightened(0.12))
		for v in [Vector2(-12 * sx, -11 * lift), Vector2(-14 * sx, -6 * lift), Vector2(-11 * sx, -2.5)]:
			ci.draw_line(Vector2(-2 * sx, -2.5), v, vein, 0.5)
		# Schädel-Augenfleck
		var e := Vector2(-9.2 * sx, -6.8 * lift)
		_c(ci, e, 2.3, spot, false)
		ci.draw_rect(Rect2(e + Vector2(-1.2, 1.4), Vector2(2.4, 1.2)), spot)
		ci.draw_circle(e + Vector2(-0.8, -0.1), 0.6, OUT)
		ci.draw_circle(e + Vector2(0.8, -0.1), 0.6, OUT)
		ci.draw_line(e + Vector2(-0.6, 2.2), e + Vector2(0.6, 2.2), OUT, 0.4)
	# Hinterleib mit Ringen
	for i in 5:
		var y := 0.5 + i * 1.8
		var r := 2.6 - i * 0.3
		_c(ci, Vector2(0, y), r, Color("2a2034"))
	for i in 4:
		var y := 1.4 + i * 1.8
		ci.draw_arc(Vector2(0, y), 2.4 - i * 0.3, PI * 0.15, PI * 0.85, 8, Color("4a3a58"), 0.6)
	# Pelziger Brustteil
	_shade_c(ci, Vector2(0, -3), 3.1, Color("3a2e46"))
	for i in 10:
		var a := TAU * i / 10.0
		ci.draw_line(Vector2(0, -3) + Vector2(cos(a), sin(a)) * 2.8, Vector2(0, -3) + Vector2(cos(a), sin(a)) * 3.8, Color("4e3e5c"), 0.6)
	if big:
		_c(ci, Vector2(0, -2.8), 1.5, Color("d8cfb0"), false)
		ci.draw_circle(Vector2(-0.6, -3), 0.35, OUT)
		ci.draw_circle(Vector2(0.6, -3), 0.35, OUT)
	# Kopf, Fühler, Augen
	_shade_c(ci, Vector2(0, -7), 2.3, Color("2a2034"))
	for sx: float in [-1.0, 1.0]:
		var a := Vector2(0.8 * sx, -8.6)
		var b := Vector2(4.2 * sx, -14.5 + sin(t * 2.0) * 0.4)
		ci.draw_line(a, b, OUT, 0.9)
		for k in 4:
			var q := a.lerp(b, 0.35 + k * 0.17)
			ci.draw_line(q, q + Vector2(1.3 * sx, 0.4), Color("4a3a58"), 0.4)
			ci.draw_line(q, q + Vector2(-0.6 * sx, -1.0), Color("4a3a58"), 0.4)
		_glow_eye(ci, Vector2(1.2 * sx, -7.4), Color("e8c860"), 0.75)


# --- Knochenwelpe / Gruftwolf ----------------------------------------------

static func _hound(ci: CanvasItem, t: float, big: bool) -> void:
	var bone := Color("ddd4ba")
	var bone_dk := Color("a89e84")
	var breathe := sin(t * 2.5) * 0.3
	if big:
		# zotteliger Fellrest
		var fur: Array = [Vector2(-12, 1)]
		for i in 9:
			fur.append(Vector2(-11 + i * 2.2, -4.2 - (i % 2) * 1.8 - breathe))
		fur.append_array([Vector2(7, -1), Vector2(4, 1.5), Vector2(-6, 2)])
		_p(ci, fur, Color("2c2430"))
	# hintere Beine (dunkler)
	for x: float in [-7.0, 4.0]:
		_line(ci, [Vector2(x, 1), Vector2(x - 1.5, 5), Vector2(x - 0.5, 9.6)], bone_dk, 1.2)
	# Schwanz
	var w := sin(t * 7.0) * 1.8
	var tail := [Vector2(-10, 0), Vector2(-12.5, -2.5 + w * 0.4), Vector2(-14, -5.5 + w), Vector2(-14.5, -8 + w * 1.2)]
	_line(ci, tail, bone, 1.0)
	for p in tail:
		ci.draw_circle(p, 0.8, bone)
	# Brustkorb mit Seelenflamme
	var soul := Color("ff4a3a") if big else Color("6af0d8")
	var flick := 0.85 + 0.15 * sin(t * 11.0) * sin(t * 5.3)
	ci.draw_circle(Vector2(-2, 3), 4.6 * flick, Color(soul, 0.18))
	ci.draw_circle(Vector2(-2, 3), 2.4 * flick, Color(soul, 0.55))
	ci.draw_circle(Vector2(-2, 3.4), 1.1, Color(1, 1, 1, 0.8))
	for i in 5:
		var x := -7.0 + i * 2.4
		ci.draw_arc(Vector2(x, 1.2), 3.2 + breathe * 0.3, PI * 0.12, PI * 0.88, 8, OUT, 2.2)
		ci.draw_arc(Vector2(x, 1.2), 3.2 + breathe * 0.3, PI * 0.12, PI * 0.88, 8, bone, 1.0)
	# Becken + Wirbelsäule
	_p(ci, [Vector2(-11, -0.5), Vector2(-8, -1.8), Vector2(-7.5, 1.5), Vector2(-10, 2)], bone)
	var spine: Array = []
	for i in 9:
		spine.append(Vector2(-10 + i * 2.0, -0.8 - sin(i / 8.0 * PI) * 1.2 - breathe))
	_line(ci, spine, bone, 1.1)
	for p in spine:
		_c(ci, p + Vector2(0, -0.6), 0.65, bone_dk.lightened(0.2), false)
	# vordere Beine
	for x: float in [-5.0, 6.0]:
		_line(ci, [Vector2(x, 1), Vector2(x - 1.5, 5), Vector2(x - 0.3, 9.6)], bone, 1.3)
		_c(ci, Vector2(x + 0.3, 9.8), 0.9, bone)
	if big:
		# Kette um den Hals
		for i in 6:
			var p := Vector2(5 + sin(i * 0.9) * 1.5, -1 + i * 1.6)
			ci.draw_arc(p, 0.8, 0, TAU, 8, Color("6a6472"), 0.5)
	# Schädel
	var h := Vector2(8.5, -4.5 - breathe)
	var jaw := 0.6 + 0.6 * maxf(0.0, sin(t * 1.3))
	_p(ci, [h + Vector2(1, 3), h + Vector2(6.5, 3.2 + jaw), h + Vector2(6, 4.4 + jaw), h + Vector2(1.5, 4.5)], bone_dk)
	for i in 4:
		_fill(ci, PackedVector2Array([h + Vector2(2.5 + i * 1.1, 3.2 + jaw * 0.8), h + Vector2(3.0 + i * 1.1, 2.3 + jaw * 0.5), h + Vector2(3.5 + i * 1.1, 3.2 + jaw * 0.8)]), Color("f0ead8"))
	_p(ci, [h + Vector2(1, -2.5), h + Vector2(6.8, -1.2), h + Vector2(7.2, 2.6), h + Vector2(1.2, 3)], bone)
	for i in 4:
		_fill(ci, PackedVector2Array([h + Vector2(2.5 + i * 1.1, 2.6), h + Vector2(3.0 + i * 1.1, 3.6), h + Vector2(3.5 + i * 1.1, 2.6)]), Color("f0ead8"))
	_shade_c(ci, h, 4.0, bone)
	_p(ci, [h + Vector2(-3.2, -2.2), h + Vector2(-2.2, -8.5), h + Vector2(0.2, -3.2)], bone)
	ci.draw_line(h + Vector2(-2.4, -3), h + Vector2(-2.1, -6.5), bone_dk, 0.5)
	ci.draw_circle(h + Vector2(1.0, -0.6), 1.7, OUT)
	_glow_eye(ci, h + Vector2(1.2, -0.5), Color("ff3a3a") if not big else Color("ff7a2a"), 0.7)
	_fill(ci, PackedVector2Array([h + Vector2(6.2, -0.6), h + Vector2(5.4, 0.8), h + Vector2(7.0, 0.8)]), OUT)
	ci.draw_line(h + Vector2(-1.5, 2.5), h + Vector2(-2.5, 0.5), bone_dk, 0.5)


# --- Irrlicht / Seelenflamme -----------------------------------------------

static func _flame_poly(r: float, h: float, t: float, phase: float, oy: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		var x := sin(a) * r
		var y := cos(a) * r
		if y < 0:
			var k := -y / r
			y *= h + 0.25 * sin(t * 9.0 + phase)
			x *= 1.0 - k * 0.35
			x += sin(t * 7.0 + phase + k * 4.0) * k * r * 0.25
		pts.append(Vector2(x, y + oy))
	return pts


static func _flame(ci: CanvasItem, t: float, big: bool) -> void:
	var cols: Array = [Color("4a2a98"), Color("7a4ad8"), Color("b8a0ff"), Color("f0e8ff")] if big \
		else [Color("a8361a"), Color("e8682e"), Color("f8c858"), Color("fff2c8")]
	ci.draw_circle(Vector2(0, -2), 15, Color(cols[1], 0.07))
	ci.draw_circle(Vector2(0, -1), 10, Color(cols[1], 0.1))
	var outer := _flame_poly(8.0, 2.0, t, 0.0, 2.0)
	_fill(ci, outer, cols[0])
	var ol := outer.duplicate()
	ol.append(outer[0])
	ci.draw_polyline(ol, Color(OUT, 0.6), 0.7)
	_fill(ci, _flame_poly(6.6, 1.8, t, 1.3, 2.4), cols[1])
	_fill(ci, _flame_poly(4.6, 1.5, t, 2.6, 3.0), cols[2])
	_fill(ci, _flame_poly(2.6, 1.3, t, 3.9, 3.6), cols[3])
	# Funken
	for i in 6:
		var life := fposmod(t * 0.9 + i * 0.37, 1.0)
		var p := Vector2(sin(i * 2.3 + t) * (3 + i % 3 * 2), -6 - life * 14)
		ci.draw_circle(p, 0.9 * (1.0 - life) + 0.2, Color(cols[2], 1.0 - life))
	# Gesicht in der Glut
	if big:
		_c(ci, Vector2(0, 0.5), 3.4, Color("e8e0f0"), false)
		ci.draw_rect(Rect2(-1.8, 3, 3.6, 1.6), Color("e8e0f0"))
		ci.draw_circle(Vector2(-1.3, 0.3), 1.0, Color("2a1050"))
		ci.draw_circle(Vector2(1.3, 0.3), 1.0, Color("2a1050"))
		ci.draw_line(Vector2(-1, 4), Vector2(1, 4), Color("2a1050"), 0.4)
	else:
		_fill(ci, PackedVector2Array([Vector2(-3.4, -0.8), Vector2(-1.0, 0.2), Vector2(-3.0, 1.0)]), Color("3a0a08"))
		_fill(ci, PackedVector2Array([Vector2(3.4, -0.8), Vector2(1.0, 0.2), Vector2(3.0, 1.0)]), Color("3a0a08"))
		var m := 0.4 * sin(t * 4.0)
		_fill(ci, PackedVector2Array([Vector2(-2.2, 2.6), Vector2(-1.1, 3.0), Vector2(0, 2.6), Vector2(1.1, 3.0), Vector2(2.2, 2.6), Vector2(0, 4.6 + m)]), Color("3a0a08"))


# --- Blutegel --------------------------------------------------------------

static func _leech(ci: CanvasItem, t: float) -> void:
	var base := Color("7a1a24")
	var alt := Color("8e2430")
	# Tropfen
	for i in 3:
		var life := fposmod(t * 0.7 + i * 0.33, 1.0)
		var p := Vector2(-8 + i * 6, 7 + life * 4)
		ci.draw_circle(p, 0.7 * (1.0 - life * 0.5), Color(0.6, 0.08, 0.12, 1.0 - life))
	var segs: Array = []
	for i in 6:
		var x := -12.0 + i * 3.8
		var y := 5.0 + sin(t * 4.0 + i * 0.9) * 1.4
		segs.append(Vector2(x, y))
	for i in 6:
		var p: Vector2 = segs[i]
		var r := 3.0 + i * 0.35
		_shade_c(ci, p, r, alt if i % 2 else base)
		ci.draw_arc(p, r * 0.8, PI * 1.15, PI * 1.85, 8, Color("c04858"), 0.5)
		ci.draw_circle(p + Vector2(-r * 0.4, -r * 0.5), r * 0.18, Color(1, 1, 1, 0.55))
	# Kopf mit Rundmaul
	var h: Vector2 = segs[5] + Vector2(4.6, -1.2)
	_shade_c(ci, h, 4.9, Color("9a2a36"))
	var mouth := h + Vector2(2.4, 0.6)
	var open := 2.3 + 0.4 * sin(t * 3.0)
	ci.draw_circle(mouth, open + 0.7, Color("5a0e16"))
	ci.draw_circle(mouth, open, Color("1a0508"))
	for i in 9:
		var a := TAU * i / 9.0 + t * 0.4
		var d := Vector2(cos(a), sin(a))
		_fill(ci, PackedVector2Array([mouth + d * open, mouth + d * (open - 1.2) + d.orthogonal() * 0.4, mouth + d * open + d.orthogonal() * 0.9]), Color("ece0cc"))
	ci.draw_circle(h + Vector2(-2.6, 2.2), 0.7, Color(1, 1, 1, 0.4))
	_glow_eye(ci, h + Vector2(-1.2, -3.4), Color("f0e0a0"), 0.55)
	_glow_eye(ci, h + Vector2(0.8, -3.8), Color("f0e0a0"), 0.55)


# --- Krähenbalg ------------------------------------------------------------

static func _crow(ci: CanvasItem, t: float) -> void:
	var body := Color("1c1824")
	var feather := Color("2a2434")
	var ghost := Color("6af0e0")
	# geisterhafte Nebelspur
	for i in 6:
		var life := fposmod(t * 0.5 + i / 6.0, 1.0)
		ci.draw_circle(Vector2(-6 - life * 12, 4 + sin(t * 2 + i) * 2), 2.5 + life * 3, Color(ghost, 0.12 * (1.0 - life)))
	ci.draw_circle(Vector2(0, -1), 14, Color(ghost, 0.05))
	var f := sin(t * 6.0) * 2.5
	# hinterer Flügel
	_p(ci, [Vector2(0, -2), Vector2(-5, -11 + f * 0.6), Vector2(-9, -12 + f * 0.6), Vector2(-7, -6), Vector2(-3, 0)], Color("120e18"))
	# Schwanzfedern
	for i in 3:
		var a := 0.25 + i * 0.22
		var d := Vector2(-cos(a), sin(a))
		_p(ci, [Vector2(-4, 3), Vector2(-4, 3) + d * 10 + d.orthogonal() * 1.5, Vector2(-4, 3) + d * 11, Vector2(-4, 3) + d * 10 - d.orthogonal() * 1.5], feather)
	# Körper
	_shade_c(ci, Vector2(0, 1.5), 6.2, body)
	ci.draw_arc(Vector2(1, 3), 3.5, 0.2, 2.2, 8, feather.lightened(0.15), 0.6)
	# Beine mit Krallen
	for x: float in [-1.0, 2.0]:
		_line(ci, [Vector2(x, 7), Vector2(x + 0.5, 10)], Color("c8b070"), 0.6)
		ci.draw_line(Vector2(x + 0.5, 10), Vector2(x + 2, 10.6), Color("c8b070"), 0.5)
		ci.draw_line(Vector2(x + 0.5, 10), Vector2(x - 1, 10.6), Color("c8b070"), 0.5)
	# vorderer Flügel mit zerfranster Kante
	var wing: Array = [Vector2(1, -1), Vector2(-6, -8 + f), Vector2(-14, -8.5 + f), Vector2(-12, -6 + f * 0.6),
		Vector2(-15, -4.5 + f * 0.5), Vector2(-12, -3 + f * 0.3), Vector2(-14, -1), Vector2(-10, 0), Vector2(-11, 2.5), Vector2(-6, 2), Vector2(-1, 3)]
	_p(ci, wing, feather)
	for i in 4:
		ci.draw_line(Vector2(-1 - i, 0), Vector2(-9 - i * 1.4, -6 + f * 0.8 + i * 1.8), body, 0.5)
	# Kopf
	var h := Vector2(5.5, -5)
	_shade_c(ci, h, 3.9, body)
	for i in 3:
		_fill(ci, PackedVector2Array([h + Vector2(-2 + i * 1.4, -3), h + Vector2(-2.6 + i * 1.6, -6 - i % 2), h + Vector2(-0.6 + i * 1.4, -3.2)]), body)
	_p(ci, [h + Vector2(2.8, -1.4), h + Vector2(9, 0.2), h + Vector2(2.8, 0.6)], Color("c8b070"))
	_p(ci, [h + Vector2(2.8, 0.6), h + Vector2(7.5, 0.6), h + Vector2(2.8, 1.8)], Color("9a8450"))
	_glow_eye(ci, h + Vector2(1.4, -1.4), ghost, 1.0)
