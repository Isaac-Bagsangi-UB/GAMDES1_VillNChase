extends Control

@onready var progress: ProgressBar = $Progress
@onready var cards: Node = $HBox/Cards
@onready var best_value: Label = $BestCard/BestValue

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _ready() -> void:
	MenuMusic.play_menu_music()
	progress.max_value = cards.get_child_count()
	for card in cards.get_children():
		card.visibility_changed.connect(update_progress, CONNECT_DEFERRED)
	update_progress()

func update_progress() -> void:
	var children := cards.get_children()
	for i in children.size():
		if children[i].visible:
			progress.value = i + 1
			return

# keeps the best score card up to date, so it changes as soon as the map
# or the difficulty changes
func _process(_delta: float) -> void:
	for card in cards.get_children():
		if card.visible:
			best_value.text = str(ScoreTracker.get_best(card.level))
			return
