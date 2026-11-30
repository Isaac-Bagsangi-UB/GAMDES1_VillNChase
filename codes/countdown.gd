extends Label

func _process(_delta):
	text = str($Timer.time_left)
