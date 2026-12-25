class_name HUD
extends CanvasLayer

@onready var time_score: Label = $Time
@onready var shots: Label = $Shots

const TIME_PERIOD : float = 5.0

var num_shots_fired : int = 0
var time_track : float = 0
var total_time : int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
  pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
  time_track += delta
  if time_track > TIME_PERIOD:
    total_time += 1
    time_track = 0
    time_score.set_text(str(total_time))

func update_shots() -> void:
  num_shots_fired += 1
  shots.set_text(str(num_shots_fired))
