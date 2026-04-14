class_name RoundDialog
extends CanvasLayer

@onready var label: Label = $Center/Panel/Margin/VBox/ResultLabel
@onready var rematch_button: Button = $Center/Panel/Margin/VBox/RematchButton
@onready var main_menu_button: Button = $Center/Panel/Margin/VBox/MainMenuButton

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	rematch_button.pressed.connect(_on_rematch)
	main_menu_button.pressed.connect(_on_main_menu)

func show_result(text: String) -> void:
	label.text = text
	visible = true
	rematch_button.grab_focus()

func _on_rematch() -> void:
	get_tree().reload_current_scene()

func _on_main_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
