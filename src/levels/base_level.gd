@abstract
class_name BaseLevel
extends Node2D

signal go_next_level(level_name)
signal reset_level
signal stop_player

@export var next_level: String

@onready var level_cam: Camera2D = $LevelCamera
@onready var player_spawn: PlayerSpawn = $PlayerSpawn
@onready var level_light: CanvasModulate = $LevelLighting

@abstract func use_level_camera() -> bool

func _ready() -> void:
	print("Loaded " + get_class())

func get_default_player_spawn() -> Vector2:
	var pos = player_spawn.global_position
	print("Setting default Spawn to " + str(pos))
	return pos

func use_player_camera() -> bool:
	return !use_level_camera()

func get_camera() -> Camera2D:
	if (use_level_camera()):
		return get_level_camera()
	push_error("Level should use Player camera, creating default camera")
	var newcam = Camera2D.new()
	return newcam

func get_level_camera() -> Camera2D:
	return level_cam

func _on_goal_reached() -> void:
	print("Level " + get_class() + " complete! Loading: " + next_level + "...")
	go_next_level.emit(next_level)

func _on_spike_hit() -> void:
	stop_player.emit()
	#start_temporary_timer(2.0, func(): print('finished'))
	var timer = Timer.new()
	add_child(timer)
	timer.wait_time = 1.0
	timer.one_shot = true
	timer.start()
	await timer.timeout
	
	reset_level.emit()

func start_temporary_timer(wait_time: float, callback: Callable) -> void:
	var timer := Timer.new()
	timer.wait_time = wait_time
	timer.one_shot = true
	add_child(timer)

	timer.timeout.connect(func():
		callback.call()
		timer.queue_free()
	)
	
	timer.start()
	await timer.timeout
