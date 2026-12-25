class_name Player
extends RigidBody2D

@export var laser_obj:PackedScene
@onready var player_camera: Camera2D = $PlayerCamera
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var audio_destroy: AudioStreamPlayer2D = $AudioStreamPlayer2D2

signal laser_hit
signal mouse_shot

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
  
  if !player_input:
    if player_grapple:
      direction = 0
      linear_dir = 0
      if linear_velocity != Velocity:
        linear_velocity = Velocity
      
      var dist = hit_pos - position
      var norm_dist = dist.normalized()
      
      Velocity = norm_dist * player_grapple_speed
      
      if linear_velocity != Velocity:
        linear_velocity = Velocity
      
      var delete = false
      var stop = hit_pos
      for i in range(len(laser_arr)):
        var index = len(laser_arr) - 1 - i
        if delete:
          laser_arr[index].queue_free()
          laser_arr.remove_at(index)
          break
        
        var length = laser_arr[index].get_distance()
        var distance = sqrt(length.x * length.x + length.y * length.y)
        var new_length = norm_dist * distance
        var start = stop - new_length
        if index == 0:
          start = position
        
        laser_arr[index].adjust_start(start)
        laser_arr[index].adjust_stop(stop)
        stop = start
        
        var compare = start - position
        
        if is_positive(compare.x) != is_positive(norm_dist.x) or is_positive(compare.y) != is_positive(norm_dist.y):
          delete = true
        
      #laser_arr[0].adjust_start(position)
      #var length = laser_arr[0].get_distance()
      #var dist = hit_pos - position
      #var norm_dist = dist.normalized()
    
      #if is_positive(length.x) != is_positive(norm_dist.x) or is_positive(length.y) != is_positive(norm_dist.y):
        #laser_arr[0].hide()
        #laser_arr[0].queue_free()
        #laser_arr.remove_at(0)
    
    if block_grapple:
      direction = 0
      linear_dir = 0
      linear_velocity = Vector2.ZERO
      
      new_pos = block.position + hit_block_dist
      var dist = position - new_pos
      var norm_dist = dist.normalized()
      block_velocity = speed * norm_dist
      
      dist = new_pos - position
      norm_dist = dist.normalized()
      
      if block.linear_velocity != block_velocity:
        block.linear_velocity = block_velocity
      var start = position
      var delete = false
      var count = 0
      for laser in laser_arr:
        if delete:
          laser_arr[count].queue_free()
          laser_arr.remove_at(count)
          break
        var length = laser.get_distance()
        
        var distance = sqrt(length.x * length.x + length.y * length.y)
        var new_length = norm_dist * distance
        var stop = new_length + start
        if count == len(laser_arr) - 1:
          stop = new_pos
        laser.adjust_start(start)
        laser.adjust_stop(stop)
        start = stop
        
        var compare = new_pos - stop
        
        if is_positive(compare.x) != is_positive(norm_dist.x) or is_positive(compare.y) != is_positive(norm_dist.y):
          delete = true
        count += 1
        
      #var laser_pos = block.position + hit_block_dist
      #laser_arr[len(laser_arr) - 1].adjust_stop(laser_pos)
      
      #var length = laser_arr[len(laser_arr) - 1].get_distance()
      #var dist = hit_pos - position
      #var norm_dist = dist.normalized()
      
      #if is_positive(length.x) != is_positive(norm_dist.x) or is_positive(length.y) != is_positive(norm_dist.y):
        #laser_arr[0].hide()
        #if len(laser_arr) > 1:
          #laser_arr[len(laser_arr) - 1].queue_free()
          #laser_arr.remove_at(len(laser_arr) - 1)
  
  if direction == -1:
    player_anim = 'left'
  if direction == 1:
    player_anim = 'right'

  
  var vel = direction * speed
  
  var check = true
  if grapple_move and direction == 0:
    check = false
  
  if grapple_move and direction != 0:
    grapple_move = false
  
  if linear_velocity.x != vel and player_input and check:
    linear_dir = direction
    camera_look_direction.x = direction
    update_vel(vel, player_anim)
  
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

func ray_cast(pos:Vector2, ray:Vector2, ignore:Array):
  var space_state = get_world_2d().direct_space_state
  
  var ray_pos = pos + ray
  
  var query = PhysicsRayQueryParameters2D.create(position, ray_pos)
  query.set_collide_with_areas(true)
  query.exclude = ignore
  var result = space_state.intersect_ray(query)
  
  return result

func laser_create(start:Vector2, stop:Vector2, laser_col:Color):
  var laser = laser_obj.instantiate()
  laser.laser_created.connect(_on_laser_created)
  laser.create_laser(start, stop, laser_col)
  
  add_child(laser)
  laser_arr.append(laser)
  print(laser_arr)

func _on_mouse_shot() -> void:
  mouse_shot.emit()
  
  var cast_ray = true
  
  var mouse_pos = get_global_mouse_position()
  var distance = mouse_pos - position
  #var ray = distance.normalized()*screen_size
  var ray = distance.normalized()*laser_scale
  
  var result = ray_cast(position, ray, [])

  if result:
    audio.play()
    var hit_obj = result.collider
    var hit_layer = hit_obj.collision_layer
    hit_pos = result.position
    print("Hit : " + str(hit_obj) + " at " + str(hit_pos) + 
      " on layer" + str(hit_layer))
  
    laser_create(position, hit_pos, Color.WHITE)
  
    if result.collider.collision_layer == 1 or result.collider.collision_layer == 5:
      cast_ray = false
      hit_col = 0
  
    var ignore = []
    var loop_count = 0
    while cast_ray:
      ignore.append(result.collider)
      print(result.collider.collision_layer)
      if result.collider.collision_layer == 32:
        col = Color.CYAN
        hit_col = 1
      if result.collider.collision_layer == 64:
        col = Color.MAGENTA
        hit_col = 2
      if result.collider.collision_layer == 128:
        col = Color.YELLOW
        hit_col = 3
    
      var start_new = hit_pos
      result = ray_cast(hit_pos, ray, ignore)
      
      if result:
        hit_pos = result.position
        laser_create(start_new, hit_pos, col)
        
        if result.collider.collision_layer == 1 or result.collider.collision_layer == 5: 
          cast_ray = false
        
      else:
        laser_create(start_new, start_new + ray, col)
        cast_ray = false
        hit_col = 0
    
      loop_count += 1
      if loop_count > 10:
        print('break')
        cast_ray = false
        hit_col = 0
    if result:
      block = result.collider

  else:
    print("no hits")
    col = Color.WHITE
    hit_pos =  position + ray
    laser_create(position, hit_pos, col)
    hit_col = 0
  
  laser_hit.emit()

func _on_laser_created() -> void:
  $LaserTimer.start()


func _on_laser_timer_timeout() -> void:
  get_tree().call_group("Lasers", "queue_free")
  laser_arr = []


func _on_laser_hit() -> void:
  print(hit_col)
  print(hit_pos)
  if hit_col == 1:
    var dist = hit_pos - position
    var norm_dist = dist.normalized()
    norm_dist = -1 * norm_dist
    teleport = hit_pos
    if abs(norm_dist.x) > abs(norm_dist.y):
      var mult = 18 / abs(norm_dist.x)
      teleport += mult * norm_dist
    else:
      var mult = 18 / abs(norm_dist.y)
      teleport += mult * norm_dist
    
    linear_velocity = Vector2.ZERO
    linear_dir += 1
    move = true
  
  elif hit_col == 2:
    if block.collision_layer == 5:
      audio_destroy.play()
      block.queue_free()
      await get_tree().process_frame
  
  elif hit_col == 3:
    if block.collision_layer == 1:
      $LaserTimer.stop()
      $Mouse.stop_anim()
      player_grapple = true
      pause = true
      start_grapple()
    if block.collision_layer == 5:
      $LaserTimer.stop()
      $Mouse.stop_anim()
      pause = true
      block_grapple = true
      start_block_grapple()

func start_grapple() -> void:
  var dist = hit_pos - position
  var norm_dist = dist.normalized()
  gravity_scale = 0.0
  linear_velocity = Vector2.ZERO
  player_input = false
  Velocity = speed * norm_dist
  #teleport = position
  #move = true


func stop_grapple() -> void:
  get_tree().call_group("Lasers", "queue_free")
  laser_arr = []
  player_grapple = false
  gravity_scale = 1.0
  player_input = true
  var horizontal = linear_velocity.x
  linear_velocity.y += 1
  if linear_velocity.y < 0:
    linear_velocity.y *= 0.7
  linear_velocity.x = horizontal+1
  grapple_move = true
  teleport = position
  move = true

func start_block_grapple() -> void:
  var dist = position - hit_pos
  var norm_dist = dist.normalized()
  gravity_scale = 0.0
  linear_velocity = Vector2.ZERO
  player_input = false
  block_velocity = speed * norm_dist
  hit_block_dist = hit_pos - block.position

func stop_block_grapple() -> void:
  get_tree().call_group("Lasers", "queue_free")
  laser_arr = []
  block_grapple = false
  gravity_scale = 1.0
  player_input = true
  block.linear_velocity.y += 1
  #block.freeze = true


func _unhandled_input(event: InputEvent) -> void:
  if pause:
    pause = false
  else:
    if event.is_action_released("left_click") and player_grapple:
      $Mouse.start_anim()
      stop_grapple()
    if event.is_action_released("left_click") and block_grapple:
      $Mouse.start_anim()
      stop_block_grapple()

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
  if move:
    state.transform.origin = teleport
# Call reset_physics_interpolation() at the end of the frame once the physics engine has been updated
    reset_physics_interpolation.call_deferred()
    move = false
    collision_pause = true
  if collision_pause:
    collision_pause = false



func _on_body_entered(body: Node) -> void:
  if player_grapple and !collision_pause:
    pass
    #$Mouse.start_anim()
    #stop_grapple()
  if block_grapple:
    $Mouse.start_anim()
    stop_block_grapple()
  if linear_dir == 0:
    linear_velocity = Vector2.ZERO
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
