# @popochiu-docs-ignore-class
extends Button

@export var command: NineVerbCommands.Commands = NineVerbCommands.Commands.WALK_TO


#region Godot ######################################################################################
func _ready() -> void:
	pressed.connect(_on_pressed)


#endregion

#region Private ####################################################################################
func _on_pressed() -> void:
	PopochiuSingletons.e.current_command = command
	PopochiuSingletons.g.show_hover_text()


#endregion
