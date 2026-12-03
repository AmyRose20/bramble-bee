extends Control

# Which way the scenery scrolls:
#   -1 = scenery moves left, so the bee faces RIGHT and looks like it's flying right
#    1 = scenery moves right, so the bee faces LEFT and looks like it's flying left
const SCROLL_DIRECTION := 1

# How fast the clouds and hills drift (pixels per second).
# Far-away clouds move slower than the nearby hills, which gives a sense of depth.
const CLOUD_SPEED := 15.0
const HILLS_SPEED := 40.0
# Width of one copy of the cloud/hill pictures
const STRIP_WIDTH := 720.0
# Height of the hills picture
const HILLS_HEIGHT := 420.0
# How far the bee bobs up and down, and how long each bob takes
const BOB_DISTANCE := 12.0
const BOB_TIME := 0.9

@onready var clouds: Control = $Background/Clouds
@onready var hills: Control = $Background/Hills
@onready var bee_sprite: AnimatedSprite2D = $Layout/BeeSpace/BeeSprite
@onready var sound_button: Button = $SoundButton

const SOUND_ON_ICON := preload("res://art/sound_on.svg")
const SOUND_OFF_ICON := preload("res://art/sound_off.svg")


func _ready() -> void:
	$Layout/PlayButton.pressed.connect(_on_play_pressed)
	$Layout/LevelsButton.pressed.connect(_on_levels_pressed)
	sound_button.pressed.connect(_on_sound_pressed)
	update_sound_icon()

	# Face the way the scenery makes the bee look like it's flying
	# (the picture faces left, so flip it to face right)
	bee_sprite.flip_h = SCROLL_DIRECTION < 0
	bee_sprite.play("fly")
	start_bee_bobbing()

	# When scrolling right, start the strips one width to the left,
	# so there's always a copy ready to slide in from the left edge
	if SCROLL_DIRECTION > 0:
		clouds.position.x = -STRIP_WIDTH
		hills.position.x = -STRIP_WIDTH

	# Keep the hills at the bottom of the screen, whatever the phone's shape
	get_viewport().size_changed.connect(_pin_hills_to_bottom)
	_pin_hills_to_bottom()


func _process(delta: float) -> void:
	# Drift the scenery, forever
	scroll(clouds, CLOUD_SPEED * delta)
	scroll(hills, HILLS_SPEED * delta)


func scroll(strip: Control, amount: float) -> void:
	strip.position.x += amount * SCROLL_DIRECTION
	# When one copy has slid fully off the screen, jump back by one width.
	# The other copy is then exactly where the first started, so the jump is invisible.
	if strip.position.x <= -STRIP_WIDTH:
		strip.position.x += STRIP_WIDTH
	elif strip.position.x > 0:
		strip.position.x -= STRIP_WIDTH


func start_bee_bobbing() -> void:
	var start_y := bee_sprite.position.y
	# A tween that repeats forever, with smooth "ease in and out" movement
	var tween := create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(bee_sprite, "position:y", start_y - BOB_DISTANCE, BOB_TIME)
	tween.tween_property(bee_sprite, "position:y", start_y + BOB_DISTANCE, BOB_TIME)


func _pin_hills_to_bottom() -> void:
	hills.position.y = get_viewport_rect().size.y - HILLS_HEIGHT


func _on_play_pressed() -> void:
	# Carry on from the furthest level the player has unlocked
	GameData.start_level(GameData.latest_playable_level())


func _on_levels_pressed() -> void:
	# Open the level select screen
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")


func _on_sound_pressed() -> void:
	GameData.toggle_sound()
	update_sound_icon()
	# A little "bling" when sound comes back on, so you know it worked
	Sound.play("collect")


func update_sound_icon() -> void:
	sound_button.icon = SOUND_ON_ICON if GameData.sound_on else SOUND_OFF_ICON
