class_name BGM
extends AudioStreamPlayer

#const AUDIO = preload("")

var songs : Array[Resource] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#songs = [AUDIO]
	return

func _on_finished() -> void:
	var current_song = songs.pick_random()
	print("Now Playing: " + str(current_song))
	stream = current_song
	play()
