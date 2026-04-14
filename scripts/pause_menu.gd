class_name PauseMenu
extends CanvasLayer

@onready var resume_button: Button = $Center/VBox/ResumeButton
@onready var main_menu_button: Button = $Center/VBox/MainMenuButton
@onready var quit_button: Button = $Center/VBox/QuitButton

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	resume_button.pressed.connect(close)
	main_menu_button.pressed.connect(_on_main_menu)
	quit_button.pressed.connect(_on_quit)

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()

func open() -> void:
	visible = true
	get_tree().paused = true
	resume_button.grab_focus()

func close() -> void:
	visible = false
	get_tree().paused = false

func _on_main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_quit() -> void:
	get_tree().quit()
