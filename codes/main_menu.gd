extends CanvasLayer

@onready var buttons = [$start, $exit, $volume, $fullscreen_button]
@onready var main_title: TextureRect = $mainmenu_title
@onready var brand_logo: TextureRect = $TextureRect
@onready var splash_logo: TextureRect = $SplashLogo

const STAGE_INTERVAL := 1.5
const SPLASH_FADE_DURATION := 2
const FADE_DURATION := 0.7

var tween: Tween
var skipped := false

func _ready():
	MenuMusic.play_menu_music()
	for b in buttons:
		b.modulate.a = 0.0
		b.disabled = true

	main_title.visible = true
	main_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_title.modulate.a = 0.0
	brand_logo.visible = true
	brand_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brand_logo.modulate.a = 0.0
	splash_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	splash_logo.modulate.a = 0.0

	tween = create_tween()
	tween.tween_property(splash_logo, "modulate:a", 1.0, SPLASH_FADE_DURATION)
	tween.tween_interval(1)
	tween.tween_property(splash_logo, "modulate:a", 0.0, SPLASH_FADE_DURATION)
	tween.tween_callback(Callable(self, "_hide_splash_logo"))
	tween.tween_property(main_title, "modulate:a", 1.0, FADE_DURATION)
	tween.tween_interval(STAGE_INTERVAL - FADE_DURATION)
	tween.tween_property(buttons[0], "modulate:a", 1.0, FADE_DURATION)
	tween.tween_interval(STAGE_INTERVAL - FADE_DURATION)
	tween.tween_property(buttons[1], "modulate:a", 1.0, FADE_DURATION)
	tween.tween_interval(STAGE_INTERVAL - FADE_DURATION)
	tween.tween_property(buttons[2], "modulate:a", 1.0, FADE_DURATION)
	tween.parallel().tween_property(buttons[3], "modulate:a", 1.0, FADE_DURATION)
	tween.parallel().tween_property(brand_logo, "modulate:a", 1.0, FADE_DURATION)
	tween.finished.connect(_enable_buttons)

func _hide_splash_logo() -> void:
	splash_logo.visible = false

func _input(event):
	if skipped or not (tween and tween.is_running()):
		return
	var skip = (event is InputEventMouseButton and event.pressed) \
		or (event is InputEventKey and event.pressed and not event.echo) \
		or (event is InputEventJoypadButton and event.pressed)
	if skip:
		skipped = true
		tween.kill()
		splash_logo.visible = false
		main_title.visible = true
		main_title.modulate.a = 1.0
		brand_logo.visible = true
		brand_logo.modulate.a = 1.0
		for b in buttons:
			b.visible = true
			b.modulate.a = 1.0
		# small delay so the same click/key doesn't instantly press a button
		await get_tree().create_timer(0.2).timeout
		_enable_buttons()

func _enable_buttons():
	for b in buttons:
		b.disabled = false

func _on_start_pressed():
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")


func _on_exit_pressed() -> void:
	get_tree().quit()
