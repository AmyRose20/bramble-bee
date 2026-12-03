extends Node2D

# How many lives the bee starts each level with
const STARTING_LIVES := 3
# The height of one screen, in pixels
const SCREEN_HEIGHT := 1280
# The font for small text (stats)
const SMALL_FONT := preload("res://fonts/Nunito-Bold.ttf")
# Stems: where the ground is, and what they look like
const GROUND_Y := 1052.0
const STEM_COLOUR := Color("4A7A33")
const STEM_WIDTH := 6.0
const STEM_WAVE := 14.0

# Scoring
const POINTS_PER_FLOWER := 100
const POINTS_PER_LIFE := 250
# "Par time": how long a level should take, per screen of height
const PAR_SECONDS_PER_SCREEN := 30.0
# Bonus points for every second faster than par
const POINTS_PER_SECOND_SAVED := 10

# ---------- Level settings (set these in the Inspector for each level) ----------

# Which level this is, shown at the top of the screen
@export var level_number := 1
# How tall this level is: 1280 = one screen, 2560 = two screens, 3840 = three...
@export var level_height := 1280
# How many stems to draw from the ground up to the lowest leaves (0 = none)
@export var stem_count := 1

# ---------- Game state ----------

# How many flowers the bee has collected so far
var collected_count := 0
# How many flowers are in this level (counted when the level starts)
var total_flowers := 0
# How many lives the bee has left
var lives := STARTING_LIVES
# The player's score so far
var score := 0
# Where the bee starts, so we can send it back there when it's hit
var bee_start_position := Vector2.ZERO
# How long the player has been playing this level (seconds)
var time_taken := 0.0
# True once all lives are lost, or once every flower is collected
var is_game_over := false
var is_level_complete := false

# Shortcuts to nodes in the level
@onready var bee: CharacterBody2D = $Bee
@onready var camera: Camera2D = $Bee/Camera2D
@onready var ceiling: CollisionShape2D = $Bounds/Ceiling
@onready var level_name_label: Label = $HUD/LevelName
@onready var flower_counter: Label = $HUD/FlowerBar/FlowerCounter
@onready var flower_progress: ProgressBar = $HUD/FlowerBar/FlowerProgress
@onready var lives_display: HBoxContainer = $HUD/Lives
@onready var pause_menu: Control = $HUD/PauseMenu
@onready var level_complete_menu: Control = $HUD/LevelCompleteMenu
@onready var stars_row: HBoxContainer = $HUD/LevelCompleteMenu/Panel/Items/Stars
@onready var stats_label: Label = $HUD/LevelCompleteMenu/Panel/Items/Stats
@onready var complete_level_label: Label = $HUD/LevelCompleteMenu/Panel/Items/LevelLabel
@onready var flowers_value: Label = $HUD/LevelCompleteMenu/Panel/Items/StatBoxes/FlowersBox/VBoxContainer/Value
@onready var time_value: Label = $HUD/LevelCompleteMenu/Panel/Items/StatBoxes/TimeBox/VBoxContainer/Value
@onready var lives_value: Label = $HUD/LevelCompleteMenu/Panel/Items/StatBoxes/LivesBox/VBoxContainer/Value
@onready var next_button: Button = $HUD/LevelCompleteMenu/Panel/Items/NextButton
@onready var game_over_menu: Control = $HUD/GameOverMenu
@onready var game_over_stats: Label = $HUD/GameOverMenu/Panel/Items/GameOverStats


func _ready() -> void:
	# Make sure GameData knows which level this is
	# (useful when testing a single level with F6)
	GameData.current_level = level_number

	# Set up this level using its settings
	setup_level()
	add_stems()

	# Find every flower in the level and listen for "collected"
	var flowers := get_tree().get_nodes_in_group("flowers")
	total_flowers = flowers.size()
	for flower in flowers:
		flower.collected.connect(_on_flower_collected)

	# Find every hazard (brambles, wasps) and listen for "bee_hit"
	for hazard in get_tree().get_nodes_in_group("hazards"):
		hazard.bee_hit.connect(_on_bee_hit)

	# Connect the pause button and the pause menu's buttons
	$HUD/PauseButton.pressed.connect(pause_game)
	$HUD/PauseMenu/Panel/Items/ResumeButton.pressed.connect(resume_game)
	$HUD/PauseMenu/Panel/Items/RestartButton.pressed.connect(restart_level)
	$HUD/PauseMenu/Panel/Items/MenuButton.pressed.connect(go_to_menu)

	# Connect the level complete screen's buttons
	next_button.pressed.connect(go_to_next_level)
	$HUD/LevelCompleteMenu/Panel/Items/SmallButtons/RetryButton.pressed.connect(restart_level)
	$HUD/LevelCompleteMenu/Panel/Items/SmallButtons/MenuButton.pressed.connect(go_to_menu)

	# Connect the game over screen's buttons
	$HUD/GameOverMenu/Panel/Items/TryAgainButton.pressed.connect(restart_level)
	$HUD/GameOverMenu/Panel/Items/MenuButton.pressed.connect(go_to_menu)

	# Remember where the bee starts
	bee_start_position = bee.position

	update_counter()
	update_lives()

	# Use the smaller, lighter font for the stats text
	stats_label.add_theme_font_override("font", SMALL_FONT)
	game_over_stats.add_theme_font_override("font", SMALL_FONT)


func setup_level() -> void:
	# Show the level number at the top
	level_name_label.text = "Level %d" % level_number

	# The ground is at the bottom of the first screen, so the top of
	# the level is (level_height) pixels above the bottom of that screen
	var level_top := SCREEN_HEIGHT - level_height

	# Move the ceiling to the top of the level
	ceiling.position.y = level_top

	# Stop the camera scrolling above the top of the level...
	# ...unless the screen is taller than the level (e.g. Level 1 on a tall phone).
	# Then show a bit of extra sky above, so the ground stays at the bottom.
	var visible_height := get_viewport().get_visible_rect().size.y
	camera.limit_top = min(level_top, int(SCREEN_HEIGHT - visible_height))

	# Mirror the backdrop on even-numbered levels (2, 4, 6...) for a bit of variety
	if level_number % 2 == 0:
		$Backdrop.scale.x = -1
		$Backdrop.position.x = 720


func add_stems() -> void:
	# Find all the leaves in the level
	var leaves := []
	for node in get_children():
		if node.name.begins_with("Leaf"):
			leaves.append(node)

	# Sort them so the lowest leaf (biggest y) comes first
	leaves.sort_custom(func(a, b): return a.position.y > b.position.y)

	# Draw a stem up to each of the lowest few leaves
	for i in min(stem_count, leaves.size()):
		var leaf: Node2D = leaves[i]
		var stem := Line2D.new()
		stem.width = STEM_WIDTH
		stem.default_color = STEM_COLOUR
		stem.joint_mode = Line2D.LINE_JOINT_ROUND
		stem.begin_cap_mode = Line2D.LINE_CAP_ROUND
		stem.end_cap_mode = Line2D.LINE_CAP_ROUND
		stem.antialiased = true

		# A gentle S-curve from the ground up to just under the leaf
		var bottom := Vector2(leaf.position.x - 20, GROUND_Y)
		var top := leaf.position + Vector2(0, 8)
		for step in range(11):
			var t := step / 10.0
			var y := lerpf(bottom.y, top.y, t)
			var x := lerpf(bottom.x, top.x, t) + sin(t * PI * 2.0) * STEM_WAVE
			stem.add_point(Vector2(x, y))

		add_child(stem)
		# Draw it behind the leaves: just after the backdrop and the ground
		move_child(stem, 2)


func _process(delta: float) -> void:
	# Count the time while the level is being played
	if not is_game_over and not is_level_complete:
		time_taken += delta


func _on_flower_collected() -> void:
	collected_count += 1
	score += POINTS_PER_FLOWER
	update_counter()
	Sound.play("collect")

	# All flowers collected? Level complete!
	if collected_count == total_flowers:
		level_complete()


func _on_bee_hit() -> void:
	# Ignore hits during the safe period, or once the game is over
	if bee.invincible or is_game_over:
		return

	lives -= 1
	update_lives()
	Sound.play("hit")

	if lives <= 0:
		game_over()
	else:
		respawn_bee()
		bee.start_invincibility()


func respawn_bee() -> void:
	# Put the bee back at the start, standing still
	bee.position = bee_start_position
	bee.velocity = Vector2.ZERO
	# Jump the camera straight back too, instead of gliding all the way down
	camera.reset_smoothing()


func level_complete() -> void:
	is_level_complete = true
	Sound.play("level_complete")
	get_tree().paused = true    # freeze the level behind the screen

	# Stars: one for each life left (3 lives = 3 stars)
	var stars_earned := lives
	var stars := stars_row.get_children()
	for i in stars.size():
		if i < stars_earned:
			stars[i].modulate = Color(1, 1, 1, 1)      # earned: full colour
		else:
			stars[i].modulate = Color(1, 1, 1, 0.25)   # not earned: faded

	# Bonus points for lives left and for finishing faster than par
	var life_bonus := lives * POINTS_PER_LIFE
	var par_time := (level_height / float(SCREEN_HEIGHT)) * PAR_SECONDS_PER_SCREEN
	var seconds_saved: int = max(0, int(par_time - time_taken))
	var speed_bonus: int = seconds_saved * POINTS_PER_SECOND_SAVED
	score += life_bonus + speed_bonus

	# Save the result and unlock the next level
	var is_new_best := GameData.record_result(level_number, stars_earned, time_taken, score)

	# Fill in the card
	var minutes := int(time_taken) / 60
	var seconds := int(time_taken) % 60
	complete_level_label.text = "Level %d" % level_number
	flowers_value.text = "%d / %d" % [collected_count, total_flowers]
	time_value.text = "%d:%02d" % [minutes, seconds]
	lives_value.text = "%d" % lives
	stats_label.text = "Score %s" % GameData.format_number(score)
	if is_new_best:
		stats_label.text += "\nNew best!"

	# Only let the player press Next if the next level exists
	next_button.disabled = not GameData.has_next_level()

	level_complete_menu.visible = true


func game_over() -> void:
	is_game_over = true
	Sound.play("game_over")
	get_tree().paused = true    # freeze the level behind the screen

	game_over_stats.text = "Flowers collected: %d / %d" % [collected_count, total_flowers]
	game_over_menu.visible = true


# ---------- Menu buttons ----------

func pause_game() -> void:
	get_tree().paused = true      # freeze the whole game
	pause_menu.visible = true


func resume_game() -> void:
	get_tree().paused = false
	pause_menu.visible = false


func restart_level() -> void:
	get_tree().paused = false     # always unpause before leaving, or the next screen starts frozen
	get_tree().reload_current_scene()


func go_to_next_level() -> void:
	get_tree().paused = false
	GameData.start_next_level()


func go_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/title.tscn")


# ---------- Display ----------

func update_counter() -> void:
	flower_counter.text = "%d / %d" % [collected_count, total_flowers]
	flower_progress.max_value = total_flowers
	flower_progress.value = collected_count


func update_lives() -> void:
	# Show one heart per life left: heart 0 shows if lives > 0, heart 1 if lives > 1, and so on
	var hearts := lives_display.get_children()
	for i in hearts.size():
		hearts[i].visible = i < lives
