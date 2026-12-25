class_name Player
extends RigidBody2D

@export var laser_obj:PackedScene
@onready var player_camera: Camera2D = $PlayerCamera
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var audio_destroy: AudioStreamPlayer2D = $AudioStreamPlayer2D2

var teleport = Vector2.ZERO
var move = false
var grapple_move = false
var all_stop = false

var linear_dir = 0
var Velocity = Vector2.ZERO
var block_velocity = Vector2.ZERO
var speed = 300
var player_grapple_speed = 450
var player_anim = 'right'

var camera_look_direction : Vector2 = Vector2.ZERO

var screen_size
var laser_scale : int = 999999

var col = Color(0, 0, 0, 1)
var hit_pos = Vector2.ZERO

var hit_col = 0

var block : Node
var hit_block_dist = 0.0

var laser_arr = []

var player_grapple = false
var block_grapple = false
var pause = false
var collision_pause = false
var player_input = true

var new_pos = Vector2.ZERO

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
  $AnimatedSprite2D.animation = player_anim
  $AnimatedSprite2D.play()
  screen_size = get_viewport().get_visible_rect().size.length()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
  if all_stop:
	return
  var direction = 0
  camera_look_direction = Vector2.ZERO
  if Input.is_action_pressed("right"):
	direction += 1
  if Input.is_action_pressed("left"):
	direction -= 1
  if direction == -1:
	player_anim = 'left'
  if direction == 1:
	player_anim = 'right'

  var vel = direction * speed
  
func is_positive(num: float):
  if num >= 0:
	return true
  else:
	return false
  

func update_vel(vel:int, anim:String):
  linear_velocity.x = vel
  $AnimatedSprite2D.animation = anim
  $AnimatedSprite2D.play()
  
func get_player_camera() -> Camera2D:
  return player_camera



func _unhandled_input(event: InputEvent) -> void:
  if pause:
	pause = false

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
  if move:
	state.transform.origin = teleport
# Call reset_physics_interpolation() at the end of the frame once the physics engine has been updated
	reset_physics_interpolation.call_deferred()
	move = false
	collision_pause = true
  if collision_pause:
	collision_pause = false

func stop_player() -> void:
  #freeze = true
  linear_velocity = Vector2.ZERO
  gravity_scale = 0.0
  all_stop = true
  $Mouse.pause_mouse()

func start_player() -> void:
  freeze = false
  all_stop = false
  $Mouse.play_mouse()
