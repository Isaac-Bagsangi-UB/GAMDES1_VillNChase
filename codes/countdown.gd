extends Label

func _process(_delta):
	text = str(ceili($Timer.time_left))
