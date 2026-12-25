class_name FadeControl
extends CanvasLayer

signal finished

@onready var fade: ColorRect = $FadeColor

func _ready() -> void:
  # Keep running even if the game is paused
  process_mode = Node.PROCESS_MODE_ALWAYS
  # Start fully transparent and let clicks pass through
  fade.modulate.a = 0
  fade.mouse_filter = Control.MOUSE_FILTER_IGNORE

func fade_to_black(duration: float = 2) -> void:
    # Fade to black
    if(fade.modulate.a == 0):
      print("Fading out...")
      fade.mouse_filter = Control.MOUSE_FILTER_STOP
      var tween = create_tween()
      tween.tween_property(fade, "modulate:a", 255, duration)
      await tween.finished
    finished.emit()
    
func fade_in(duration: float = 0.3) -> void:
    # Fade back in
    if(fade.modulate.a != 0):
      print("Fading in...")
      var tween = create_tween()
      tween.tween_property(fade, "modulate:a", 0, duration)
      await tween.finished
      fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    finished.emit()
