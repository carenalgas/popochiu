# @popochiu-docs-category game-user-interface
class_name SierraCommands
extends PopochiuCommands
## Defines the commands and fallback methods for the Sierra GUI.
##
## In this GUI, players can use one of four commands to interact with objects: Walk, Look, Interact
## and Talk. This behavior is based on the one used in King's Quest VI and Conquests of the Longbow.

enum Commands { ## Defines the commands of the GUI.
	WALK, ## Used when players want to make the PC to walk.
	LOOK, ## Used when players want to make the PC to look an object.
	INTERACT, ## Used when players want to make the PC to interact with an object.
	TALK ## Used when players want to make the PC to talk with an object.
}


#region Godot ######################################################################################
func _init() -> void:
	super()
	
	PopochiuEngineServices.e.register_command(Commands.WALK, "Walk", walk)
	PopochiuEngineServices.e.register_command(Commands.LOOK, "Look", look)
	PopochiuEngineServices.e.register_command(Commands.INTERACT, "Interact", interact)
	PopochiuEngineServices.e.register_command(Commands.TALK, "Talk", talk)


#endregion

#region Public #####################################################################################
## Returns the identifier for this GUI command set.
static func get_script_name() -> String:
	return "SierraCommands"


## Called by [Popochiu] when a command doesn't have an associated [Callable]. By default this calls
## [method walk].
func fallback() -> void:
	walk()


## Called when [code]E.current_command == Commands.WALK[/code] and [code]E.command_fallback()[/code]
## is triggered.[br]
## Makes the character walk to the clicked [PopochiuClickable].
func walk() -> void:
	if PopochiuEngineServices.e.clicked:
		PopochiuEngineServices.c.walk_to_clicked()


## Called when [code]E.current_command == Commands.LOOK[/code] and [code]E.command_fallback()[/code]
## is triggered.
func look() -> void:
	PopochiuEngineServices.g.show_system_text(
		"%s has nothing to say about that object", [PopochiuEngineServices.c.player.description]
	)


## Called when [code]E.current_command == Commands.INTERACT[/code] and
## [code]E.command_fallback()[/code] is triggered.
func interact() -> void:
	if (
		(PopochiuEngineServices.i.active and PopochiuEngineServices.i.clicked)
		and PopochiuEngineServices.i.active != PopochiuEngineServices.i.clicked
	):
		# Item used on another item
		PopochiuEngineServices.g.show_system_text("%s can't use %s with %s", [
			PopochiuEngineServices.c.player.description,
			PopochiuEngineServices.i.active.description,
			PopochiuEngineServices.i.clicked.description
		])
	elif PopochiuEngineServices.i.active and PopochiuEngineServices.e.clicked:
		# Item used on a PopochiuClickable
		PopochiuEngineServices.g.show_system_text("%s can't use %s with %s", [
			PopochiuEngineServices.c.player.description,
			PopochiuEngineServices.i.active.description,
			PopochiuEngineServices.e.clicked.description
		])
	elif PopochiuEngineServices.i.clicked:
		# Item selected in inventory
		PopochiuEngineServices.i.clicked.set_active()
	else:
		# PopochiuClickable clicked
		PopochiuEngineServices.g.show_system_text(
			"%s doesn't want to do anything with that object", [PopochiuEngineServices.c.player.description]
		)


## Called when [code]E.current_command == Commands.TALK[/code] and [code]E.command_fallback()[/code]
## is triggered.
func talk() -> void:
	PopochiuEngineServices.g.show_system_text("%s can't talk with that", [PopochiuEngineServices.c.player.description])


#endregion
