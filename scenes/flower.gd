extends Area2D

# A message this flower sends out when it's collected
signal collected

# How far a floating flower bobs up and down, and how long each bob takes
const BOB_DISTANCE := 6.0
const BOB_TIME := 1.1
# A flower counts as "on a leaf" if a leaf's centre is this close below it
const LEAF_HALF_WIDTH := 110.0
const LEAF_MAX_GAP := 70.0
# Floating flowers get pink petals
const PINK_TEXTURE := preload("res://art/flower_pink.svg")


func _ready() -> void:
	# Put every flower in a "flowers" group so the level can find and count them
	add_to_group("flowers")
	# When something enters this flower's area, run _on_body_entered
	body_entered.connect(_on_body_entered)

	# Floating flowers bob gently; flowers on leaves stay still
	if not is_on_a_leaf():
		start_bobbing()
		$Sprite2D.texture = PINK_TEXTURE


func is_on_a_leaf() -> bool:
	# Look through the other things in the level for a leaf just below this flower
	for node in get_parent().get_children():
		if node.name.begins_with("Leaf"):
			var close_sideways: bool = abs(node.position.x - position.x) < LEAF_HALF_WIDTH
			var gap_below: float = node.position.y - position.y   # positive = leaf is below
			if close_sideways and gap_below > 0 and gap_below < LEAF_MAX_GAP:
				return true
	return false


func start_bobbing() -> void:
	var start_y := position.y
	var tween := create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# Start each flower at a random point, so they don't all bob in sync
	tween.tween_interval(randf() * BOB_TIME)
	tween.tween_property(self, "position:y", start_y - BOB_DISTANCE, BOB_TIME)
	tween.tween_property(self, "position:y", start_y + BOB_DISTANCE, BOB_TIME)


func _on_body_entered(body: Node2D) -> void:
	# Only the bee can collect flowers
	if body.is_in_group("bee"):
		collected.emit()   # tell the level
		queue_free()       # remove this flower from the game
