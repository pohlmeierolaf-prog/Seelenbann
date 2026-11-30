class_name BattleBg
extends RefCounted
## Kampfhintergründe je Ort, per Code gezeichnet und leicht animiert.

const SKY_TOP := Color("06040b")
const SKY_LOW := Color("2a2238")
const FAR := Color("1a1524")
const NEAR := Color("100c16")
const GROUND := Color("0a080d")


static func _grad(ci: CanvasItem, r: Rect2, top: Color, bottom: Color) -> void:
	ci.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
		PackedColorArray([top, top, bottom, bottom]))


static func _ellipse(ci: CanvasItem, c: Vector2, rx: float, ry: float, col: Color) -> void:
	ci.draw_set_transform(c, 0, Vector2(1, ry / rx))
	ci.draw_circle(Vector2.ZERO, rx, col)
	ci.draw_set_transform(Vector2.ZERO)


static func draw(ci: CanvasItem, s: Vector2, t: float, foe_pos: Vector2, mine_pos: Vector2) -> void:
	var horizon := s.y * 0.5
	_grad(ci, Rect2(0, 0, s.x, horizon), SKY_TOP, SKY_LOW)
	_grad(ci, Rect2(0, horizon, s.x, s.y - horizon), Color("15111c"), GROUND)
	# Sterne
	for i in 46:
		var p := Vector2(fposmod(i * 97.31, s.x), fposmod(i * 53.77, horizon * 0.8))
		var a := 0.25 + 0.25 * sin(t * 1.7 + i * 1.3)
		ci.draw_rect(Rect2(p, Vector2(1, 1)), Color(0.85, 0.82, 0.95, a))
	# Mond mit Lichthof
	var m := Vector2(s.x * 0.47, 24)
	ci.draw_circle(m, 26, Color(0.8, 0.75, 0.9, 0.03))
	ci.draw_circle(m, 17, Color(0.85, 0.8, 0.95, 0.05))
	ci.draw_circle(m, 8.5, Color("dcd4c4"))
	ci.draw_circle(m + Vector2(-2, 2), 2, Color("c4bcae"))
	ci.draw_circle(m + Vector2(2.5, -1), 1.3, Color("c4bcae"))
	ci.draw_circle(m + Vector2(3.5, -2.5), 7.5, SKY_TOP.lerp(SKY_LOW, 0.2))
	# Fledermaus (alle 9 s)
	var ph := fmod(t, 9.0) / 9.0
	if ph < 0.4:
		var bp := Vector2(lerpf(-10, s.x + 10, ph / 0.4), 46 + sin(ph * 40) * 5)
		var f := sin(t * 22) * 2.5
		ci.draw_polyline(PackedVector2Array([bp + Vector2(-5, -f), bp + Vector2(-2, 0), bp, bp + Vector2(2, 0), bp + Vector2(5, -f)]), Color("0a0810"), 1.4)
	# Ferne Ebene: Hügel mit Gruft, Kreuzen und Grabsteinen
	var far := PackedVector2Array([Vector2(0, s.y)])
	for i in 25:
		var x := s.x * i / 24.0
		far.append(Vector2(x, horizon - 4 - 5 * sin(x * 0.021 + 1.0) - 2 * sin(x * 0.07)))
	far.append(Vector2(s.x, s.y))
	ci.draw_colored_polygon(far, FAR)
	var cx := s.x * 0.86
	ci.draw_rect(Rect2(cx - 14, horizon - 24, 28, 22), FAR)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(cx - 17, horizon - 24), Vector2(cx, horizon - 34), Vector2(cx + 17, horizon - 24)]), FAR)
	ci.draw_rect(Rect2(cx - 1, horizon - 42, 2, 9), FAR)
	ci.draw_rect(Rect2(cx - 4, horizon - 39, 8, 2), FAR)
	ci.draw_rect(Rect2(cx - 5, horizon - 14, 10, 12), Color("0c0a10"))
	for x in [0.08, 0.2, 0.31, 0.57, 0.66, 0.75]:
		var gx: float = s.x * x
		var gy: float = horizon - 6 - 5 * sin(gx * 0.021 + 1.0)
		if int(x * 100) % 2 == 0:
			ci.draw_rect(Rect2(gx - 1, gy - 10, 2, 10), FAR)
			ci.draw_rect(Rect2(gx - 3.5, gy - 8, 7, 2), FAR)
		else:
			ci.draw_rect(Rect2(gx - 3, gy - 6, 6, 6), FAR)
			ci.draw_circle(Vector2(gx, gy - 6), 3, FAR)
	# Nahe Ebene mit toten Bäumen
	var near_y := s.y * 0.6
	var near := PackedVector2Array([Vector2(0, s.y)])
	for i in 25:
		var x := s.x * i / 24.0
		near.append(Vector2(x, near_y - 3 * sin(x * 0.03 + 2.0) - 4 * sin(x * 0.011)))
	near.append(Vector2(s.x, s.y))
	ci.draw_colored_polygon(near, NEAR)
	for tx in [s.x * 0.04, s.x * 0.44, s.x * 0.97]:
		_tree(ci, Vector2(tx, near_y + 2), 1.0 if tx < s.x * 0.5 else -1.0)
	# Bodennebel
	for i in 8:
		var fx := fposmod(i * 83.0 + t * (5.0 + i * 1.3), s.x + 160) - 80
		_ellipse(ci, Vector2(fx, horizon + 8 + i * 8), 75, 6, Color(0.6, 0.55, 0.7, 0.045))
	# Kerzen
	for cpos in [Vector2(s.x * 0.06, near_y + 14), Vector2(s.x * 0.52, near_y + 4), Vector2(s.x * 0.94, near_y + 16)]:
		var fl: float = 0.8 + 0.2 * sin(t * 13 + cpos.x) * sin(t * 7.3 + cpos.x)
		ci.draw_circle(cpos + Vector2(0, -5), 9 * fl, Color(1, 0.7, 0.3, 0.06))
		ci.draw_rect(Rect2(cpos + Vector2(-1.5, -3), Vector2(3, 5)), Color("b8aa94"))
		ci.draw_circle(cpos + Vector2(0, -4.5), 1.3 * fl, Color("ffd070"))
	# Platz der wilden Kreatur: moosiger Grabhügel
	var fp := foe_pos + Vector2(0, 27)
	_ellipse(ci, fp + Vector2(0, 2), 50, 11, Color(0, 0, 0, 0.35))
	_ellipse(ci, fp, 46, 9, Color("1e1712"))
	_ellipse(ci, fp + Vector2(0, -2), 40, 6, Color("223019"))
	for i in 9:
		var gx := fp.x - 34 + i * 8.5
		var gy := fp.y - 3 + absf(i - 4) * 0.6
		ci.draw_line(Vector2(gx, gy), Vector2(gx - 1, gy - 3 - i % 3), Color("34482a"), 1.0)
	ci.draw_rect(Rect2(fp + Vector2(30, -14), Vector2(7, 11)), Color("3a3842"))
	ci.draw_circle(fp + Vector2(33.5, -14), 3.5, Color("3a3842"))
	ci.draw_line(fp + Vector2(33.5, -15), fp + Vector2(33.5, -8), Color("1e1c24"), 0.8)
	# Platz der eigenen Kreatur: glühender Bannkreis
	var mp := mine_pos + Vector2(0, 32)
	var pulse := 0.5 + 0.5 * sin(t * 2.0)
	ci.draw_set_transform(mp, 0, Vector2(1, 0.27))
	ci.draw_circle(Vector2.ZERO, 60, Color(0.5, 0.1, 0.25, 0.08 + 0.04 * pulse))
	ci.draw_arc(Vector2.ZERO, 58, 0, TAU, 64, Color(0.75, 0.2, 0.35, 0.5 + 0.2 * pulse), 2.0)
	ci.draw_arc(Vector2.ZERO, 46, 0, TAU, 64, Color(0.75, 0.2, 0.35, 0.35 + 0.15 * pulse), 1.2)
	for i in 12:
		var a := TAU * i / 12.0 + t * 0.15
		var d := Vector2(cos(a), sin(a))
		var p := d * 52
		ci.draw_line(p - d.orthogonal() * 2.5 + d * 2, p + d.orthogonal() * 2.5 - d * 2, Color(0.9, 0.35, 0.45, 0.55 + 0.25 * pulse), 1.4)
		ci.draw_line(p - d * 3, p + d * 3, Color(0.9, 0.35, 0.45, 0.4), 1.0)
	ci.draw_set_transform(Vector2.ZERO)


static func _tree(ci: CanvasItem, base: Vector2, dir: float) -> void:
	var col := Color("0b080e")
	ci.draw_line(base, base + Vector2(2 * dir, -34), col, 4.0)
	ci.draw_line(base + Vector2(1 * dir, -16), base + Vector2(14 * dir, -28), col, 2.0)
	ci.draw_line(base + Vector2(14 * dir, -28), base + Vector2(19 * dir, -27), col, 1.0)
	ci.draw_line(base + Vector2(2 * dir, -24), base + Vector2(-9 * dir, -36), col, 2.0)
	ci.draw_line(base + Vector2(-9 * dir, -36), base + Vector2(-11 * dir, -42), col, 1.0)
	ci.draw_line(base + Vector2(2 * dir, -34), base + Vector2(6 * dir, -44), col, 1.5)
	ci.draw_line(base + Vector2(-5 * dir, -31), base + Vector2(-13 * dir, -30), col, 1.0)
