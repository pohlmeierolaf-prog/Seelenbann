class_name WorldFx
extends Node2D
## Animierte Effekte über der Karte: flackernde Laternen und Bodennebel.

var world: WorldMap
var _t := 0.0


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	for i in world.lights.size():
		var g: Vector2 = world.lights[i]
		var fl := 0.88 + 0.08 * sin(_t * 9.0 + i * 2.1) + 0.05 * sin(_t * 23.0 + i)
		draw_circle(g, 28 * fl, Color(1.0, 0.65, 0.25, 0.05))
		draw_circle(g, 17 * fl, Color(1.0, 0.7, 0.3, 0.07))
		draw_circle(g, 8 * fl, Color(1.0, 0.75, 0.35, 0.11))
	if world.data.get("fog", false):
		var w := world.width * WorldMap.TILE
		var h := world.height * WorldMap.TILE
		for i in 22:
			var x := fposmod(i * 61.0 + _t * (4.0 + (i % 5)), w + 160.0) - 80.0
			var y := fposmod(i * 37.0, h)
			draw_set_transform(Vector2(x, y), 0, Vector2(1, 0.3))
			draw_circle(Vector2.ZERO, 46 + (i % 4) * 8, Color(0.65, 0.6, 0.75, 0.045))
		draw_set_transform(Vector2.ZERO)
