class_name BGM
extends AudioStreamPlayer

const CHAOS_MINI_JAM_FIRE_BACKING = preload("res://assets/audio/Chaos - Mini-Jam-Fire - backing.ogg")
const CHAOS_MINI_JAM_FIRE_BASS = preload("res://assets/audio/Chaos - Mini-Jam-Fire - bass.ogg")
const CHAOS_MINI_JAM_FIRE_MELODY = preload("res://assets/audio/Chaos - Mini-Jam-Fire - melody.ogg")
const CHAOS_MINI_JAM_FIRE = preload("res://assets/audio/Chaos - Mini-Jam-Fire.ogg")

var songs : Array[Resource] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
  songs = [CHAOS_MINI_JAM_FIRE,
	CHAOS_MINI_JAM_FIRE_BASS,
	CHAOS_MINI_JAM_FIRE_BACKING,
	CHAOS_MINI_JAM_FIRE_MELODY]

func _on_finished() -> void:
  var current_song = songs.pick_random()
  print("Now Playing: " + str(current_song))
  stream = current_song
  play()
