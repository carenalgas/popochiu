# @popochiu-docs-ignore-class
extends PopochiuSettingsBarButton


#region Godot ######################################################################################
func _ready() -> void:
	super()
	PopochiuEngineServices.e.game_saved.connect(show)
	
	if PopochiuEngineServices.e.has_save():
		show()
	else:
		hide()


#endregion
