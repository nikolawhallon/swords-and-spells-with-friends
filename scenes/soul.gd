extends Area2D

# TODO: add multiplayer spawn and sync

var transients = {}

const SOUL_APPEARING_TIME = 1.0
const SOUL_MOANING_TIME = 2.0
const SOUL_DISSAPPEARING_TIME = 1.0
const SOUL_HIDING_TIME = 1.0

var angle_degrees = null
var distance = null

func start_transient(transient_name, seconds):
	#if not multiplayer.is_server():
	#	return
	transients[transient_name] = seconds

func _on_transient_ended(transient_name):
	if not multiplayer.is_server():
		return

	if transient_name == "SOUL_APPEARING":
		start_transient("SOUL_MOANING", SOUL_MOANING_TIME)
	elif transient_name == "SOUL_MOANING":
		start_transient("SOUL_DISSAPPEARING", SOUL_DISSAPPEARING_TIME)
	elif transient_name == "SOUL_DISSAPPEARING":
		start_transient("SOUL_HIDING", SOUL_HIDING_TIME + randf_range(0.0, 2.0))

func _ready():
	if not multiplayer.is_server():
		return

	scale = Vector2.ZERO

func _physics_process(delta):
	if transients.has("SOUL_MOANING"):
		$AnimatedSprite2D.play(str(angle_degrees) + "-moaning")
	if transients.has("SOUL_APPEARING"):
		$AnimatedSprite2D.play(str(angle_degrees) + "-scaling")
	if transients.has("SOUL_DISSAPPEARING"):
		$AnimatedSprite2D.play(str(angle_degrees) + "-scaling")

	if not multiplayer.is_server():
		return

	for transient_name in transients.keys():
		transients[transient_name] -= delta
		if not transients[transient_name] > 0.0:
			transients.erase(transient_name)
			_on_transient_ended(transient_name)

	if angle_degrees != null and distance != null:
		var direction = Vector2.RIGHT.rotated(deg_to_rad(angle_degrees))
		if transients.has("SOUL_MOANING"):
			position = direction * distance
			scale = Vector2.ONE
		if transients.has("SOUL_APPEARING"):
			position = direction * distance * (SOUL_APPEARING_TIME - transients["SOUL_APPEARING"]) / SOUL_APPEARING_TIME
			scale = Vector2.ONE * (SOUL_APPEARING_TIME - transients["SOUL_APPEARING"]) / SOUL_APPEARING_TIME
		if transients.has("SOUL_DISSAPPEARING"):
			position = direction * distance * transients["SOUL_DISSAPPEARING"] / SOUL_DISSAPPEARING_TIME
			scale = Vector2.ONE * transients["SOUL_DISSAPPEARING"] / SOUL_DISSAPPEARING_TIME
