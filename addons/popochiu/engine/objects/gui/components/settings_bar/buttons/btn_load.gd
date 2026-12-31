# @popochiu-docs-ignore-class
extends PopochiuSettingsBarButton


#region Godot ######################################################################################
func _ready() -> void:
	super()
	PopochiuSingletons.e.game_saved.connect(show)
	
	if PopochiuSingletons.e.has_save():
		show()
	else:
		hide()


#endregion
