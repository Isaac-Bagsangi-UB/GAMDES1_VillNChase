extends Area2D

# when false the witch is on cooldown; redraw so the red range appears/disappears
var can_P = true:
	set(value):
		can_P = value
		queue_redraw()
var player = null

# the witch's petrify range, drawn as a flat red shape with no outline
const RANGE_COLOR := Color(1.0, 0.1, 0.1, 0.28)
var show_range := true


func _ready() -> void:
	queue_redraw()


func hide_range() -> void: # called when the witch is knocked out
	show_range = false
	queue_redraw()


# Draws exactly the shape that petrifies (a sideways capsule), so what you see is what hits you
func _draw() -> void:
	if not show_range or not can_P: # no red area while on cooldown
		return
	var shape_node := $CollisionShape2D as CollisionShape2D
	var capsule := shape_node.shape as CapsuleShape2D
	if capsule == null:
		return
	var r := capsule.radius
	var half := maxf(capsule.height * 0.5 - r, 0.0)
	var points := PackedVector2Array()
	var steps := 24
	for i in steps + 1: # top cap
		var a := PI + PI * i / steps
		points.append(Vector2(cos(a) * r, sin(a) * r - half))
	for i in steps + 1: # bottom cap
		var a := PI * i / steps
		points.append(Vector2(cos(a) * r, sin(a) * r + half))
	draw_set_transform(shape_node.position, shape_node.rotation, shape_node.scale)
	draw_colored_polygon(points, RANGE_COLOR)


func _physics_process(delta):
	if not can_P or not monitoring:
		return
	for body in get_overlapping_bodies():
		if body.is_in_group("Player"):
			petrify(body)
			break


func petrify(body):
	if body.immune:
		return
	player = body
	if player.health > 10:
		pass
	else:
		$AnimatedSprite2D.play("polymorph_casted") 
		can_P = false
		player.can_move = false
		$Polymorphed.play() # SOUND: polymorph
		$P_time.start()
		$Cooldown.start()
		print("polymorphed")


func _on_p_time_timeout():
	$AnimatedSprite2D.play("default")
	if player:
		player.can_move = true
		player = null
	print("done with polymorph")


func _on_cooldown_timeout():
	can_P = true
