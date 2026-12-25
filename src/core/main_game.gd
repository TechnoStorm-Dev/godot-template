class_name MainGame

extends Node

const PLAYER_SCENE_UID  : String = "uid://c7hwlwm23ja87"
const START_LEVEL_UID : String = "uid://c0pb0x3f44gvh" # test
#const START_LEVEL_UID : String = "uid://ciqsraqcmaa37" # LEVEL_00
const CAMERA_UID : String = ""

var player : Player = null
var _current_level : BaseLevel = null

@onready var hud: HUD = $"HudLayer/🎛️HudRoot/Hud"
@onready var fade: FadeControl = $"HudLayer/🎛️HudRoot/Fade"
var fadeTime : float = 2.0

@onready var level_root: Node2D  = $"WorldLayer/🗺️World/🪜LevelRoot"
@onready var effect_root: Node2D = $"WorldLayer/🗺️World/🎆EffectRoot"
@onready var entity_root: Node2D = $"WorldLayer/🗺️World/😊EntityRoot"

@onready var hud_root: Control = $"HudLayer/🎛️HudRoot"
@onready var pause_root: Control = $"PauseLayer/🛑PauseRoot"
@onready var transition_root: Control = $"TransitionLayer/📺TransitionRoot"


func _ready() -> void:
  if(!fade.visible):
	fadeTime = 0
  await fade.fade_to_black(fadeTime)
  load_level(START_LEVEL_UID)
  
func _input(event: InputEvent) -> void:
  if not OS.is_debug_build():
	return

  if event.is_action_pressed(&"reset_level"):
	reset_level()
  
  if event.is_action_pressed(&"debug_quit"):
	quit_game()

func quit_game() -> void:
  get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
  get_tree().quit()
  
func reset_level() -> void:
  if player == null:
	push_error("Player is not initalized")
	return
  if _current_level == null:
	push_error("Level must be loaded before reset")
	return
  var current_path = _current_level.scene_file_path
  var level_uid = ResourceLoader.get_resource_uid(current_path)
  var uid_str = ResourceUID.id_to_text(level_uid)
  load_level(uid_str)


func load_level(level_scene : String) -> void:
  #await fade.fade_to_black(fadeTime)
  _deferred_load_level.call_deferred(level_scene)
  
func clear_level() -> void:
  if _current_level != null:
	_current_level.queue_free() 
	_current_level = null
	if player != null:
	  player.queue_free()
	await get_tree().process_frame
  
func _deferred_load_level(level_scene_uid : String) -> void:
  clear_level()
  
  _init_player()
  
  var new_level_packed : PackedScene =\
	ResourceLoader.load(level_scene_uid, "PackedScene") as PackedScene
  if new_level_packed == null:
	push_error("Could not load level as a packed scene: "+ level_scene_uid)
	return
  
  var new_level : Node = new_level_packed.instantiate()
  
  if not new_level:
	push_error("Could not instantialte new level: " + level_scene_uid)
	return
	
  if not new_level is BaseLevel:
	new_level.free()
	push_error("Loaded level is not of type BaseLevel")
	return
	
  _current_level = new_level as BaseLevel
	
  level_root.add_child(_current_level)
  _current_level.go_next_level.connect(_go_next_level)
  _current_level.reset_level.connect(_trigger_reset)
  _current_level.stop_player.connect(_on_stop_player)
  _place_player_at_level_spawn()
  _setup_camera()
  _finish_init()


func _init_player() -> void:
  var player_scene : PackedScene = ResourceLoader.load(PLAYER_SCENE_UID) as PackedScene
  if player_scene == null:
	push_error("Could not load player scene: " + PLAYER_SCENE_UID)
	return
  
  var player_instance : Node2D = player_scene.instantiate() as Player
  if not player_instance:
	push_error("Could not instantiate player " + PLAYER_SCENE_UID)
	return
	
  if player_instance is not Player:
	player_instance.free()
	push_error("Loaded player scene is not of type Player " + PLAYER_SCENE_UID)
	return
  
  player = player_instance as Player
  entity_root.add_child(player)
  player.mouse_shot.connect(_add_score)
  player.freeze = true

func _place_player_at_level_spawn() -> void:
  if player == null:
	push_error("Player is not initalized")
	return
  if _current_level == null:
	push_error("Level is not initalized")
	return
  player.global_position = _current_level.get_default_player_spawn()


func _setup_camera() -> void:
  # Not great but works for now
  if player == null or _current_level == null:
	return
  
  var camera : Camera2D
  if(_current_level.use_level_camera()):
	camera = _current_level.get_camera() as Camera2D
	player.player_camera.set_enabled(false)
  else:
   camera = player.get_player_camera()
  if camera == null:
	push_error("Could not create camera" + CAMERA_UID)
	return
  
  if(_current_level.use_player_camera()):
	camera.target = player
  camera.set_enabled(true)
  
func _finish_init() -> void:
  player.freeze = false
  fade.fade_in(fadeTime)

func _add_score() -> void:
  hud.update_shots()

func _go_next_level(next_level:String) -> void:
  player.freeze = true
  print('go next')
  load_level(next_level)

func _trigger_reset() -> void:
  reset_level()

func _on_stop_player() -> void:
  print('main stop')
  player.stop_player()
