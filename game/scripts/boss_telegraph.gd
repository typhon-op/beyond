extends Node2D
## Ground warning for a boss wind-up. The shape shows exactly where the hit
## lands; the bright fill reaches the edge at the moment it strikes.

var kind := ""
var radius := 0.0
var lane := Rect2()
var from_left := true
var progress := 0.0


func _draw() -> void:
	var edge := Color(1.0, 0.82, 0.35, 0.95)
	var base := Color(0.90, 0.16, 0.12, 0.22)
	var fill := Color(1.0, 0.35, 0.12, 0.42)
	if kind == "circle":
		draw_circle(Vector2.ZERO, radius, base)
		draw_circle(Vector2.ZERO, radius * progress, fill)
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, edge, 3.0, true)
	elif kind == "lane":
		draw_rect(lane, base)
		var w := lane.size.x * progress
		var x := lane.position.x if from_left else lane.end.x - w
		draw_rect(Rect2(x, lane.position.y, w, lane.size.y), fill)
		draw_rect(lane, edge, false, 3.0)
