class_name UiFrame
extends RefCounted
## Rahmen „Eisen & Dornen“ (Vorlage: docs/rahmen_vorschau.html, Stil A).

const IRON_HI := Color("6a6472")
const IRON := Color("3e3846")
const IRON_DK := Color("1a161e")
const THORN := Color("4a4452")
const RED := Color("8a1a25")
const GLOW := Color("e05050")
const BAND := Color("3a3242")

static var _curl: PackedVector2Array


static func _bez(a: Vector2, b: Vector2, c: Vector2, d: Vector2, n := 8) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n + 1:
		var u := i / float(n)
		pts.append(a.bezier_interpolate(b, c, d, u))
	return pts


static func _curl_points() -> PackedVector2Array:
	if _curl.is_empty():
		_curl.append_array(_bez(Vector2(0, 0), Vector2(30, -4), Vector2(52, 8), Vector2(50, 30)))
		_curl.append_array(_bez(Vector2(50, 30), Vector2(48, 46), Vector2(30, 48), Vector2(26, 36)))
		_curl.append_array(_bez(Vector2(26, 36), Vector2(22, 26), Vector2(34, 22), Vector2(38, 30)))
	return _curl


## Hintergrund als dunkler Verlauf
static func fill(ci: CanvasItem, r: Rect2, top := Color(0.1, 0.07, 0.125, 0.96), bottom := Color(0.045, 0.03, 0.06, 0.96)) -> void:
	ci.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
		PackedColorArray([top, top, bottom, bottom]))


## Großer Rahmen (ornate) oder kleine Variante für Infoboxen.
static func draw(ci: CanvasItem, r: Rect2, ornate := true, t := 0.0) -> void:
	fill(ci, r)
	var b := 3.0 if ornate else 2.0
	ci.draw_rect(r.grow(-b / 2.0), IRON_DK, false, b + 1.0)
	ci.draw_rect(r.grow(-b / 2.0), IRON, false, b - 0.6)
	ci.draw_line(r.position + Vector2(b, 0.6), Vector2(r.end.x - b, r.position.y + 0.6), IRON_HI, 0.8)
	if ornate:
		var band := r.grow(-b - 1.6)
		for side in [[band.position, Vector2(band.end.x, band.position.y)], [Vector2(band.position.x, band.end.y), band.end],
				[band.position, Vector2(band.position.x, band.end.y)], [Vector2(band.end.x, band.position.y), band.end]]:
			ci.draw_dashed_line(side[0], side[1], BAND, 0.8, 1.2)
	ci.draw_rect(r.grow(-(b + 3.2 if ornate else b + 1.4)), RED, false, 0.9 if ornate else 0.7)
	if ornate:
		var cx := r.get_center().x
		var x := r.position.x + 30.0
		while x < r.end.x - 26:
			if absf(x - cx) > 24:
				ci.draw_colored_polygon(PackedVector2Array([Vector2(x - 2.5, r.position.y), Vector2(x, r.position.y - 4.5), Vector2(x + 2.5, r.position.y)]), THORN)
				ci.draw_colored_polygon(PackedVector2Array([Vector2(x - 2.5, r.end.y), Vector2(x, r.end.y + 4.5), Vector2(x + 2.5, r.end.y)]), THORN)
			x += 34.0
	var inset := 1.5
	_corner(ci, r.position + Vector2(inset, inset), 1, 1, ornate)
	_corner(ci, Vector2(r.end.x - inset, r.position.y + inset), -1, 1, ornate)
	_corner(ci, Vector2(r.position.x + inset, r.end.y - inset), 1, -1, ornate)
	_corner(ci, r.end - Vector2(inset, inset), -1, -1, ornate)
	if ornate:
		_sigil(ci, Vector2(r.get_center().x, r.position.y + 1), t)


static func _corner(ci: CanvasItem, p: Vector2, sx: float, sy: float, ornate: bool) -> void:
	var s := Vector2(sx, sy)
	if ornate:
		var k := 0.3
		var a := PackedVector2Array()
		var c := PackedVector2Array()
		for q in _curl_points():
			a.append(p + Vector2(q.x, q.y) * k * s)
			c.append(p + Vector2(q.y, q.x) * k * s)
		for path in [a, c]:
			ci.draw_polyline(path, IRON_DK, 2.6)
			ci.draw_polyline(path, IRON, 1.6)
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(1.2, 1.2) * s, p + Vector2(-5, -5) * s, p + Vector2(0.6, -1.8) * s]), THORN)
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(15, 4.2) * s, p + Vector2(18.6, 1.2) * s, p + Vector2(16.8, 5.4) * s]), THORN)
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(4.2, 15) * s, p + Vector2(1.2, 18.6) * s, p + Vector2(5.4, 16.8) * s]), THORN)
		ci.draw_circle(p, 2.8, IRON_DK)
		ci.draw_arc(p, 2.4, 0, TAU, 16, IRON_HI, 0.7)
		ci.draw_circle(p, 1.1, Color("b02a35"))
	else:
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(1, 1) * s, p + Vector2(-3.5, -3.5) * s, p + Vector2(0.5, -1.2) * s]), THORN)
		ci.draw_circle(p, 1.8, IRON_DK)
		ci.draw_circle(p, 0.8, Color("b02a35"))


static func _sigil(ci: CanvasItem, c: Vector2, t: float) -> void:
	for side in [-1.0, 1.0]:
		var horn := _bez(Vector2(8.4, -2.1), Vector2(12.6, -6.3), Vector2(14, -10.5), Vector2(11.2, -11.9), 6)
		horn.append_array(_bez(Vector2(11.2, -11.9), Vector2(11.9, -8.4), Vector2(9.1, -5.6), Vector2(5.6, -4.9), 6))
		for i in horn.size():
			horn[i] = c + Vector2(horn[i].x * side, horn[i].y)
		ci.draw_colored_polygon(horn, IRON)
		horn.append(horn[0])
		ci.draw_polyline(horn, IRON_DK, 0.8)
	ci.draw_circle(c, 7.6, IRON_DK)
	ci.draw_circle(c, 6.8, IRON)
	ci.draw_circle(c, 5.2, Color("1a1220"))
	ci.draw_circle(c, 4.2, Color(0.75, 0.15, 0.2, 0.18 + 0.1 * sin(t * 3.0)))
	ci.draw_arc(c, 4.4, 0, TAU, 20, Color("b02a35"), 0.6)
	ci.draw_line(c + Vector2(0, -3.4), c + Vector2(0, 3.4), GLOW, 0.8)
	ci.draw_line(c + Vector2(-2.8, -1.4), c + Vector2(2.8, -1.4), GLOW, 0.8)
	ci.draw_polyline(PackedVector2Array([c + Vector2(-2.2, 2.2), c, c + Vector2(2.2, 2.2)]), GLOW, 0.8)


## Rahmen für Buttons (über den Button gezeichnet)
static func button(ci: CanvasItem, r: Rect2, active: bool) -> void:
	var col := Color("8a2a38") if active else IRON
	ci.draw_rect(r.grow(-1.0), IRON_DK, false, 2.0)
	ci.draw_rect(r.grow(-1.0), col, false, 1.0)
	ci.draw_line(r.position + Vector2(2, 1.5), Vector2(r.end.x - 2, r.position.y + 1.5), IRON_HI if not active else Color("c05060"), 0.6)
	for p in [r.position + Vector2(1.5, 1.5), Vector2(r.end.x - 1.5, r.position.y + 1.5), Vector2(r.position.x + 1.5, r.end.y - 1.5), r.end - Vector2(1.5, 1.5)]:
		ci.draw_circle(p, 1.3, IRON_DK)
		ci.draw_circle(p, 0.6, Color("e05050") if active else Color("8a1a25"))
	var my := r.get_center().y
	ci.draw_colored_polygon(PackedVector2Array([Vector2(r.position.x, my - 2), Vector2(r.position.x - 3, my), Vector2(r.position.x, my + 2)]), THORN)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(r.end.x, my - 2), Vector2(r.end.x + 3, my), Vector2(r.end.x, my + 2)]), THORN)
