class_name SpeedPotion
extends PickableItem

const BLINK_TIME := 5.0 # seconds left when the Speed sprite starts blinking
const SPEED_MULTIPLIER := 1.25

var _blink: Tween = null # the blinking tween, kept so cancel_effect() can stop it

func _init() -> void:
	item_id = "speed"

func use() -> void:
	var player := held_by
	player.clear_slot()
	var old = player.active_potions.get(item_id)
	if is_instance_valid(old) and old != self:
		old.cancel_effect() # same kind already active: its timer is replaced by this fresh one
	player.active_potions[item_id] = self
	player.speed_mult = SPEED_MULTIPLIER
	var effect_sprite: CanvasItem = player.get_node("Speed")
	effect_sprite.modulate.a = 1.0
	effect_sprite.visible = true
	hide()
	set_process(false)
	$DrinkPotion.play()
	print("fast")

	# Split the effect into a normal phase and a blinking phase
	var total: float = $Effect.wait_time
	var blink_time: float = min(BLINK_TIME, total)
	var normal_time: float = total - blink_time
	$Effect.one_shot = true
	if normal_time > 0.0:
		$Effect.start(normal_time)
		await $Effect.timeout

	#blink effect
	if is_instance_valid(effect_sprite):
		_blink = effect_sprite.create_tween().set_loops()
		_blink.tween_property(effect_sprite, "modulate:a", 0.2, 0.15)
		_blink.tween_property(effect_sprite, "modulate:a", 1.0, 0.15)

	$Effect.start(blink_time)
	await $Effect.timeout

	if _blink:
		_blink.kill()
	if is_instance_valid(player) and player.active_potions.get(item_id) == self:
		player.active_potions.erase(item_id)
	if is_instance_valid(player):
		effect_sprite.modulate.a = 1.0
		effect_sprite.visible = false
		player.speed_mult = 1.0
	print("slow")
	queue_free()

# A newer potion of the same kind took over: stop this one's timer and blink without
# touching the player's buff, then remove it. The new potion restarts the full duration.
func cancel_effect() -> void:
	if _blink:
		_blink.kill()
	$Effect.stop()
	queue_free()
