extends Node
# Autoload this as "ScoreTracker"

# score = points per mob knocked down + hearts left + fraction of level time left
const MOB_POINTS := {"fast_boy": 20, "witch": 10, "buff_police": 40}
const MAX_HEART_POINTS := 1000
const MAX_TIME_POINTS := 1200

const SAVE_PATH := "user://best_scores.json"

var knocked_down := {}   # e.g. { "fast_boy": 2, "witch": 1 }
var best_scores := {}    # level scene path -> highest score


func _ready() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if data is Dictionary:
			best_scores = data


# call this from KnockOut():  ScoreTracker.register_knockout(self)
func register_knockout(mob: Node) -> void:
	var key = mob.scene_file_path.get_file().get_basename() # "fast_boy", "witch", "buff_police"
	knocked_down[key] = knocked_down.get(key, 0) + 1

# call at the start of a level / retry (e.g. in the player's _ready)
func reset() -> void:
	knocked_down.clear()


func get_player() -> Node:
	for p in get_tree().get_nodes_in_group("Player"):
		if p is CharacterBody2D: # skips the tutorial node
			return p
	return null

func get_hearts() -> int:
	var p = get_player()
	return max(p.health, 0) if p else 0

func get_time_left() -> float:
	var p = get_player()
	var t = p.find_child("Timer", true, false) if p else null
	if t == null:
		t = get_tree().current_scene.find_child("Timer", true, false)
	return t.time_left if t else 0.0


# ---------------------------------------------------------- score
func get_score() -> int:
	var time_ratio := clampf(get_time_left() / GameSettings.get_time_limit(), 0.0, 1.0)
	var heart_ratio := clampf(float(get_hearts()) / GameSettings.get_hearts(), 0.0, 1.0)
	var total := time_ratio * MAX_TIME_POINTS + heart_ratio * MAX_HEART_POINTS
	for mob in knocked_down:
		total += knocked_down[mob] * MOB_POINTS.get(mob, 0)
	return ceili(total)

# one record per level AND difficulty. The difficulty is read from GameSettings
# (hearts and time limit change with it), so each difficulty keeps its own best.
func _best_key(level: String) -> String:
	var difficulty := "%d_%d" % [GameSettings.get_hearts(), int(GameSettings.get_time_limit())]
	return ResourceUID.ensure_path(level) + "|" + difficulty

# saves the current score for the level being played, only if it beats the old one
func save_best() -> void:
	var key := _best_key(get_tree().current_scene.scene_file_path)
	var score := get_score()
	if score <= int(best_scores.get(key, 0)):
		return
	best_scores[key] = score
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(best_scores))

# accepts a scene path or a "uid://..." string (what the map cards use)
func get_best(level: String) -> int:
	return int(best_scores.get(_best_key(level), 0))
