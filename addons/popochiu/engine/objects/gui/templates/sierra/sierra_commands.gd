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
	
	PopochiuSingletons.e.register_command(Commands.WALK, "Walk", walk)
	PopochiuSingletons.e.register_command(Commands.LOOK, "Look", look)
	PopochiuSingletons.e.register_command(Commands.INTERACT, "Interact", interact)
	PopochiuSingletons.e.register_command(Commands.TALK, "Talk", talk)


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
	if PopochiuSingletons.e.clicked:
		PopochiuSingletons.c.walk_to_clicked()


## Called when [code]E.current_command == Commands.LOOK[/code] and [code]E.command_fallback()[/code]
## is triggered.
func look() -> void:
	PopochiuSingletons.g.show_system_text(
		"%s has nothing to say about that object", [PopochiuSingletons.c.player.description]
	)


## Called when [code]E.current_command == Commands.INTERACT[/code] and
## [code]E.command_fallback()[/code] is triggered.
func interact() -> void:
	if (
		(PopochiuSingletons.i.active and PopochiuSingletons.i.clicked)
		and PopochiuSingletons.i.active != PopochiuSingletons.i.clicked
	):
		# Item used on another item
		PopochiuSingletons.g.show_system_text("%s can't use %s with %s", [
			PopochiuSingletons.c.player.description,
			PopochiuSingletons.i.active.description,
			PopochiuSingletons.i.clicked.description
		])
	elif PopochiuSingletons.i.active and PopochiuSingletons.e.clicked:
		# Item used on a PopochiuClickable
		PopochiuSingletons.g.show_system_text("%s can't use %s with %s", [
			PopochiuSingletons.c.player.description,
			PopochiuSingletons.i.active.description,
			PopochiuSingletons.e.clicked.description
		])
	elif PopochiuSingletons.i.clicked:
		# Item selected in inventory
		PopochiuSingletons.i.clicked.set_active()
	else:
		# PopochiuClickable clicked
		PopochiuSingletons.g.show_system_text(
			"%s doesn't want to do anything with that object", [PopochiuSingletons.c.player.description]
		)


## Called when [code]E.current_command == Commands.TALK[/code] and [code]E.command_fallback()[/code]
## is triggered.
func talk() -> void:
	PopochiuSingletons.g.show_system_text("%s can't talk with that", [PopochiuSingletons.c.player.description])


#endregion
