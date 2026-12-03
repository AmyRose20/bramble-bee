extends Node

# All the game's sound effects, by name
const SOUNDS := {
	"collect": preload("res://sounds/collect.wav"),
	"hit": preload("res://sounds/hit.wav"),
	"level_complete": preload("res://sounds/level_complete.wav"),
	"game_over": preload("res://sounds/game_over.wav"),
	"click": preload("res://sounds/click.wav"),
}

# A few players, so sounds can overlap (e.g. two flowers quickly)
const PLAYER_COUNT := 4

var players: Array[AudioStreamPlayer] = []
var next_player := 0


func _ready() -> void:
	# Keep working while the game is paused, so menu clicks still make a sound
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in PLAYER_COUNT:
		var player := AudioStreamPlayer.new()
		add_child(player)
		players.append(player)



func play(sound_name: String) -> void:
	if not GameData.sound_on:
		return
	var player := players[next_player]
	player.stream = SOUNDS[sound_name]
	player.play()
	next_player = (next_player + 1) % PLAYER_COUNT
