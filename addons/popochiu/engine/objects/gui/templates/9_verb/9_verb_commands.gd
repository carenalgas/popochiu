# @popochiu-docs-category game-user-interface
class_name NineVerbCommands
extends PopochiuCommands
## Defines the commands and fallback methods for the 9 Verbs GUI.
##
## In this GUI, players can use one of ten commands to interact with objects: Walk to, Open, Pick up,
## Push, Close, Look at, Pull, Give, Talk to, and Use. This behavior is based on games like
## The Secret of Monkey Island, Day of the Tentacle, and Thimbleweed Park.

enum Commands { ## Defines the commands of the GUI.
	WALK_TO, ## Used when players want to make the PC to walk.
	OPEN, ## Used when players want to make the PC to open an object.
	PICK_UP, ## Used when players want to make the PC to pick up an object.
	PUSH, ## Used when players want to make the PC to push an object.
	CLOSE, ## Used when players want to make the PC to close an object.
	LOOK_AT, ## Used when players want to make the PC to look an object.
	PULL, ## Used when players want to make the PC to pull an object.
	GIVE, ## Used when players want to make the PC to give an object.
	TALK_TO, ## Used when players want to make the PC to talk to an object.
	USE ## Used when players want to make the PC to use an object.
}


#region Godot ######################################################################################
func _init() -> void:
	super()
	
	PopochiuEngineServices.e.register_command(Commands.WALK_TO, "Walk to", walk_to)
	PopochiuEngineServices.e.register_command(Commands.OPEN, "Open", open)
	PopochiuEngineServices.e.register_command(Commands.PICK_UP, "Pick up", pick_up)
	PopochiuEngineServices.e.register_command(Commands.PUSH, "Push", push)
	PopochiuEngineServices.e.register_command(Commands.CLOSE, "Close", close)
	PopochiuEngineServices.e.register_command(Commands.LOOK_AT, "Look at", look_at)
	PopochiuEngineServices.e.register_command(Commands.PULL, "Pull", pull)
	PopochiuEngineServices.e.register_command(Commands.GIVE, "Give", give)
	PopochiuEngineServices.e.register_command(Commands.TALK_TO, "Talk to", talk_to)
	PopochiuEngineServices.e.register_command(Commands.USE, "Use", use)


#endregion

#region Public #####################################################################################
## Returns the identifier for this GUI command set.
static func get_script_name() -> String:
	return "NineVerbCommands"


## Called by [Popochiu] when a command doesn't have an associated [Callable]. By default this calls
## [method walk_to].
func fallback() -> void:
	walk_to()


## Called when [code]E.current_command == Commands.WALK_TO[/code] and
## [code]E.command_fallback()[/code] is triggered.
##
## Makes the character walk to the clicked [PopochiuClickable].
func walk_to() -> void:
	if PopochiuEngineServices.i.active:
		PopochiuEngineServices.i.active = null
		return
	
	PopochiuEngineServices.c.player.walk_to_clicked()
	
	await PopochiuEngineServices.c.player.movement_ended
	
	if (
		PopochiuEngineServices.e.clicked and PopochiuEngineServices.e.clicked.get("suggested_command")
		and PopochiuEngineServices.e.clicked.last_click_button == MOUSE_BUTTON_RIGHT
	):
		PopochiuEngineServices.e.current_command = PopochiuEngineServices.e.clicked.suggested_command
		PopochiuEngineServices.e.clicked.handle_command(MOUSE_BUTTON_LEFT)


## Called when [code]E.current_command == Commands.OPEN[/code] and [code]E.command_fallback()[/code]
## is triggered.
func open() -> void:
	await PopochiuEngineServices.c.player.say("Can't open that")


## Called when [code]E.current_command == Commands.PICK_UP[/code] and
## [code]E.command_fallback()[/code] is triggered.
func pick_up() -> void:
	await PopochiuEngineServices.c.player.say("Not picking that up")


## Called when [code]E.current_command == Commands.PUSH[/code] and [code]E.command_fallback()[/code]
## is triggered.
func push() -> void:
	await PopochiuEngineServices.c.player.say("I don't want to push that")


## Called when [code]E.current_command == Commands.CLOSE[/code] and
## [code]E.command_fallback()[/code] is triggered.
func close() -> void:
	await PopochiuEngineServices.c.player.say("Can't close that")


## Called when [code]E.current_command == Commands.LOOK_AT[/code] and
## [code]E.command_fallback()[/code] is triggered.
func look_at() -> void:
	if PopochiuEngineServices.e.clicked:
		await PopochiuEngineServices.c.player.face_clicked()
	
	await PopochiuEngineServices.c.player.say("I have nothing to say about that")


## Called when [code]E.current_command == Commands.PULL[/code] and [code]E.command_fallback()[/code]
## is triggered.
func pull() -> void:
	await PopochiuEngineServices.c.player.say("I don't want to pull that")


## Called when [code]E.current_command == Commands.GIVE[/code] and [code]E.command_fallback()[/code]
## is triggered.
func give() -> void:
	await _give_or_use(give_item_to)


## Called when [code]E.current_command == Commands.USE[/code] and [code]E.command_fallback()[/code]
## is triggered.
func use() -> void:
	await _give_or_use(use_item_on)


# @popochiu-docs-ignore
#
## Called by either give() or use() to handle both commands with the same logic.
## The [param callback] is the function to call when the player has selected an item and a target.
## It can be either [member give_item_to] or [member use_item_on].
func _give_or_use(callback: Callable) -> void:
	if PopochiuEngineServices.i.active and PopochiuEngineServices.e.clicked:
		callback.call(PopochiuEngineServices.i.active, PopochiuEngineServices.e.clicked)
	elif (
		PopochiuEngineServices.i.active
		and PopochiuEngineServices.i.clicked
		and PopochiuEngineServices.i.active != PopochiuEngineServices.i.clicked
	):
		callback.call(PopochiuEngineServices.i.active, PopochiuEngineServices.i.clicked)
	elif PopochiuEngineServices.i.clicked:
		match PopochiuEngineServices.i.clicked.last_click_button:
			MOUSE_BUTTON_LEFT:
				PopochiuEngineServices.i.clicked.set_active(true)
			MOUSE_BUTTON_RIGHT:
				# TODO: I'm not sure this is the right way to do this. Maybe GUIs should capture
				# 		click inputs on clickables and inventory items. ----------------------------
				PopochiuEngineServices.e.current_command = (
					PopochiuEngineServices.i.clicked.suggested_command
					if PopochiuEngineServices.i.clicked.get("suggested_command")
					else Commands.LOOK_AT
				)
				
				PopochiuEngineServices.i.clicked.handle_command(MOUSE_BUTTON_LEFT)
				# ----------------------------------------------------------------------------------
	else:	
		await PopochiuEngineServices.c.player.say("What?")


## Called when [code]E.current_command == Commands.TALK_TO[/code] and
## [code]E.command_fallback()[/code] is triggered.
func talk_to() -> void:
	await PopochiuEngineServices.c.player.say("Emmmm...")


# @popochiu-docs-ignore
#
## Called by _give_or_use() when the player has selected an item and a target
## for the "use" command.
func use_item_on(_item: PopochiuInventoryItem, _target: Node) -> void:
	PopochiuEngineServices.i.active = null
	await PopochiuEngineServices.c.player.say("I don't want to do that")


# @popochiu-docs-ignore
#
## Called by _give_or_use() when the player has selected an item and a target
## for the "give" command.
func give_item_to(_item: PopochiuInventoryItem, _target: Node) -> void:
	PopochiuEngineServices.i.active = null
	await PopochiuEngineServices.c.player.say("I don't want to do that")

#endregion
