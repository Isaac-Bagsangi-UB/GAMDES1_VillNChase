@tool
extends Node2D
## A flat filled circle with no outline. Used for the immunity shield.
## Show/hide and blink it like any other node (visible / modulate).

@export var radius := 40.0:
	set(value):
		radius = value
		queue_redraw()

@export var color := Color(0.2, 0.5, 1.0, 0.4):
	set(value):
		color = value
		queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color, true, -1.0, true)
