class_name Lever
extends Area2D

var is_on := false
var player_in_range := false

func _ready() -> void:
	add_to_group("interactable") # lets the player show the "F - Interact" prompt
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		print("pull me")
		player_in_range = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		player_in_range = false

func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and event.is_action_pressed("interact"):
		is_on = not is_on
		$UnlockDoor.play()
		if is_on == true:
			print("lever is activated")
			$Sprite2D.texture = load("res://Assets/images/LeverOn.png")
		if is_on == false:
			print("lever is disabled")
			$Sprite2D.texture = load("res://Assets/images/LeverOff.png")
