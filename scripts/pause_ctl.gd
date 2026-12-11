extends Node
## Always-processing helper: opens and closes the pause menu even while
## the rest of the tree is paused.

var main: Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("menu"):
		main.toggle_pause()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("log") and not main.paused and main.mode in ["play", "walk", "explore", "choice"]:
		main.toggle_pause("log")
		get_viewport().set_input_as_handled()
