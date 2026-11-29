extends Control

func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)
	_on_visibility_changed()

# the moment the card appears (level finished), save the score if it's a new best
func _on_visibility_changed() -> void:
	if is_visible_in_tree():
		ScoreTracker.save_best()

func _process(_delta: float) -> void:
	var k = ScoreTracker.knocked_down
	$FastBoyCount.text = str(k.get("fast_boy", 0))
	$WitchCount.text = str(k.get("witch", 0))
	$BuffPoliceCount.text = str(k.get("buff_police", 0))
	$TimeLeft.text = str(ceili(ScoreTracker.get_time_left()))
	$HeartsLeft.text = str(ScoreTracker.get_hearts())
	$totalpoints2.text = str(ScoreTracker.get_score())
