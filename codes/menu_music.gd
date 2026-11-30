extends Node

var _menu_track: AudioStreamMP3 = preload("res://Assets/Final/MainMusic.mp3")

var _player: AudioStreamPlayer


func _ready() -> void:
	_menu_track.loop = true
	_player = AudioStreamPlayer.new()
	_player.stream = _menu_track
	add_child(_player)


func play_menu_music() -> void:
	if not _player.playing:
		_player.play()


func stop_menu_music() -> void:
	if _player.playing:
		_player.stop()
