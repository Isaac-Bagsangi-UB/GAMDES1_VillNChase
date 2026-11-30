class_name HealthPotion
extends PickableItem


func _init() -> void:
	item_id = "health"


func use() -> void:
	if held_by.health > 0 and held_by.health < held_by.max_hearts:
		held_by.health = min(held_by.health + 2, held_by.max_hearts)
		held_by.update_hearts()
		held_by.clear_slot()
		hide()
		set_process(false)
		$DrinkPotion.play()
		print(held_by.health)
		await $DrinkPotion.finished
		queue_free()
