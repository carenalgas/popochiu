# @popochiu-docs-category game-objects
@icon("res://addons/popochiu/icons/inventory_item.svg")
class_name PopochiuInventoryItem
extends TextureRect
## Represents an item that can be collected, stored in the inventory, and used on objects.
##
## Inventory items can handle click interactions and be combined with other items or used on
## [PopochiuClickable] objects.

## Used to allow devs to define the cursor type for the clickable.
const CURSOR := preload("res://addons/popochiu/engine/cursor/cursor.gd")

## Emitted when the item is selected. 
signal selected(item)
## Emitted when the item is unselected (in most GUIs, this happens when right-clicking anywhere on
## the screen).
signal unselected

## The identifier of the item used in scripts.
@export var script_name := ""
## The text shown to players when the cursor hovers the item.
@export var description := "" : get = get_description
## The cursor to use when the mouse hovers the object.
@export var cursor: CURSOR.Type = CURSOR.Type.USE
## The maximum number of this item the player can own at one time.[br]
## Defaults to [code]1[/code], which preserves the legacy single-item behaviour.
## Cannot be set below [code]1[/code]: a value of zero or less would make the item permanently
## un-addable and break the first-add vs. stacking logic inside [method add].
@export var max_quantity := 1 : set = set_max_quantity


## @deprecated Available in 2.3 - Will be removed in 2.4. Use
## [method PopochiuCharacter.get_item_quantity] instead.
## The number of this item the player currently owns. Other characters store their own quantity in
## [member PopochiuCharacter.inventory].
var quantity_owned: int:
	get:
		var player := PopochiuEngineServices.c.player
		return player.get_item_quantity(script_name) if is_instance_valid(player) else 0
## @deprecated Available in 2.2 - Will be removed in 2.3. Use
## [method PopochiuCharacter.get_item_quantity] instead. Kept for backward compatibility.
## Reading returns [code]true[/code] if [member quantity_owned] is greater than [code]0[/code].[br]
## Setting [code]true[/code] adds one unit to the player's inventory and setting [code]false[/code]
## clears the player's stack.[br]
## [b]Warning:[/b] Unlike [method add] and [method remove], this setter does not emit inventory
## signals and does not update the inventory GUI. Use [method add] and [method remove] instead.
var in_inventory: bool :
	get: return quantity_owned > 0
	set(value): set_in_inventory(value)
## Whether this item has ever been in the inventory. Once true, it stays true.
var ever_collected := false : set = set_ever_collected
## Stores the last [enum MouseButton] pressed on this object.
var last_click_button := -1 # NOTE Don't know if this will make sense, or if it this object should
# emit a signal about the click (command execution)

# Dictionary storing command usage counts {command_id (Commands): count (int)}
var _command_usage_count := {}
# Avoids flooding the output when a project still uses the deprecated state property.
static var _state_alias_warned := false


#region Godot ######################################################################################
func _get(property: StringName) -> Variant:
	# Compatibility for projects that still access custom state through I.<Item>.state.<property>.
	if property == &"state":
		if not _state_alias_warned:
			_state_alias_warned = true
			PopochiuLogHelper.print_warning(
				"Inventory item state resources are deprecated. Custom state now lives on the "
				+ "item script; use <item>.<property> instead of <item>.state.<property>."
			)
		return self

	return null


func _ready():
	mouse_entered.connect(_toggle_description.bind(true))
	mouse_exited.connect(_toggle_description.bind(false))
	gui_input.connect(_on_gui_input)


#endregion

#region Virtual ####################################################################################
## Called when the item is clicked in the inventory GUI.[br]
## Override this to define what happens when the item is clicked.
func _on_click() -> void:
	pass


## Called when the item is right-clicked in the inventory GUI.[br]
## Override this to define what happens when the item is right-clicked.
func _on_right_click() -> void:
	pass


## Called when the item is middle-clicked in the inventory GUI.[br]
## Override this to define what happens when the item is middle-clicked.
func _on_middle_click() -> void:
	pass


## Called when this item is clicked while another [param item] is selected.[br]
## Override this to define what happens when this item is used on another item.
func _on_item_used(item: PopochiuInventoryItem) -> void:
	pass


## Called after the item is added to the inventory.[br]
## Override this to implement custom behavior (e.g. playing a sound).
func _on_added_to_inventory() -> void:
	pass


## Called when the item is discarded from the inventory.[br]
## Override this to implement custom behavior (e.g. playing a sound).
func _on_discard() -> void:
	pass


## Called when this item's quantity changes in an inventory due to stacking or partial removal —
## i.e., when the item slot stays in the inventory but the count changes.[br]
## Override this to react to quantity changes (e.g. play a different sound for 1 vs. many coins).
func _on_quantity_changed(_old_qty: int, _new_qty: int) -> void:
	pass


#endregion

#region Public #####################################################################################
## Adds [param quantity] of this item to [param character]'s inventory (default: player character).
## [param quantity] defaults to [code]1[/code].
## On first add, the GUI shows an entrance animation; subsequent stack additions only emit
## [signal PopochiuIInventory.item_quantity_updated].
##
## [i]This method is intended to be used inside a [method Popochiu.queue] of instructions.[/i]
##
## Example:
## [codeblock]
## func on_click() -> void:
##     E.queue([
##         C.queue_walk_to_clicked(),
##         "Player: I'm gonna take this with me",
##         I.Key.queue_add()
##     ])
## [/codeblock]
func queue_add(quantity := 1, character: PopochiuCharacter = null) -> Callable:
	return func (): await add(quantity, character)


## Adds [param quantity] of this item to [param character]'s inventory (default: player character).
## [param quantity] defaults to [code]1[/code].
## On first add, the GUI shows an entrance animation; subsequent stack additions only emit
## [signal PopochiuIInventory.item_quantity_updated].
##
## Example:
## [codeblock]
## func on_click() -> void:
##     await C.walk_to_clicked()
##     await C.player.say("I'm gonna take this with me")
##     await I.Key.add()
##     # Add three coins at once:
##     await I.Coin.add(3)
##     # Add Key to Popsy's inventory:
##     await I.Key.add(1, C.Popsy)
## [/codeblock]
func add(quantity := 1, character: PopochiuCharacter = null) -> void:
	await PopochiuEngineServices.i.add_item(self, quantity, character)


## Adds [param quantity] of this item to [param character]'s inventory (default: player character)
## and makes it the active item (cursor shows the item's texture).
##
## [i]This method is intended to be used inside a [method Popochiu.queue] of instructions.[/i]
func queue_add_as_active(quantity := 1, character: PopochiuCharacter = null) -> Callable:
	return func (): await add_as_active(quantity, character)


## Adds [param quantity] of this item to [param character]'s inventory (default: player character)
## and makes it the active item (cursor shows the item's texture).
func add_as_active(quantity := 1, character: PopochiuCharacter = null) -> void:
	await add(quantity, character)
	
	PopochiuEngineServices.i.set_active_item(self)


## Removes [param quantity] of this item from [param character]'s inventory (default: player
## character). Instance is kept in memory.
## Call without params or pass [param quantity] as [code]0[/code] (the default) to remove the
## full stack.
##
## [i]This method is intended to be used inside a [method Popochiu.queue] of instructions.[/i]
##
## Example:
## [codeblock]
## func on_item_used(item: PopochiuInventoryItem) -> void:
##     if item == I.ToyCar:
##         E.queue([
##             "Player: Here is your toy car",
##             I.ToyCar.queue_remove()
##         ])
## [/codeblock]
func queue_remove(quantity: int = 0, character: PopochiuCharacter = null) -> Callable:
	return func (): await remove(quantity, character)


## Removes [param quantity] of this item from [param character]'s inventory (default: player
## character). Instance is kept in memory.
## Call without params or pass [param quantity] as [code]0[/code] (the default) to remove the
## full stack.
##
## Example:
## [codeblock]
## func on_item_used(item: PopochiuInventoryItem) -> void:
##     if item == I.ToyCar:
##         await C.player.say("Here is your toy car")
##         await I.ToyCar.remove()
## [/codeblock]
func remove(quantity: int = 0, character: PopochiuCharacter = null) -> void:
	await PopochiuEngineServices.i.remove_item(self, quantity, character)


## Replaces this inventory item with [param new_item] in [param character]'s inventory
## (default: player character). Useful when combining items. Replacing removes the whole collected
## quantity of this item and adds exactly one quantity of [param new_item].
##
## [i]This method is intended to be used inside a [method Popochiu.queue] of instructions.[/i]
##
## Example:
## [codeblock]
## # This is the script of the InventoryItemHook.gd (I.Hook)
## func on_item_used(item: PopochiuInventoryItem) -> void:
##     if item == I.Rope:
##         E.queue([
##             I.Rope.queue_remove(),
##             queue_replace(I.RopeWithHook)
##         ])
## [/codeblock]
func queue_replace(new_item: PopochiuInventoryItem, character: PopochiuCharacter = null) -> Callable:
	return func (): await replace(new_item, character)


## Replaces this inventory item with [param new_item] in [param character]'s inventory
## (default: player character). Useful when combining items. Replacing removes the whole collected
## quantity of this item and adds exactly one quantity of [param new_item].
##
## Example:
## [codeblock]
## # This is the script of the InventoryItemHook.gd (I.Hook)
## func on_item_used(item: PopochiuInventoryItem) -> void:
##     if item == I.Rope:
##         await I.Rope.remove()
##         await replace(I.RopeWithHook)
## [/codeblock]
func replace(new_item: PopochiuInventoryItem, character: PopochiuCharacter = null) -> void:
	await PopochiuEngineServices.i.replace_item(self, new_item, character)


## Makes this item the current active item (the cursor will look like the item's texture).
func set_active(_ignore_block := false) -> void:
	selected.emit(self)


## Called when the item is clicked in the inventory.
func on_click() -> void:
	await _on_click()


## Called when the item is right clicked in the inventory.
func on_right_click() -> void:
	await _on_right_click()


## Called when the item is middle clicked in the inventory.
func on_middle_click() -> void:
	await _on_middle_click()


## Called when the item is clicked and there is another [param item] currently selected.
func on_item_used(item: PopochiuInventoryItem) -> void:
	await _on_item_used(item)
	# after item has been used return to normal state
	PopochiuEngineServices.i.active = null


## Triggers the proper GUI command for the clicked mouse button identified with [param button_idx],
## which can be [enum MouseButton].MOUSE_BUTTON_LEFT, [enum MouseButton].MOUSE_BUTTON_RIGHT or
## [enum MouseButton].MOUSE_BUTTON_MIDDLE.
func handle_command(button_idx: int) -> void:
	var command: String = PopochiuEngineServices.e.get_current_command_name().to_snake_case()
	var suffix := "click"
	var prefix := "on_%s"
	
	match button_idx:
		MOUSE_BUTTON_RIGHT:
			suffix = "right_" + suffix
		MOUSE_BUTTON_MIDDLE:
			suffix = "middle_" + suffix
	
	if not command.is_empty():
		var command_method := suffix.replace("click", command)
		
		if has_method(prefix % command_method):
			suffix = command_method
	
	PopochiuEngineServices.e.add_history({
		action = suffix if command.is_empty() else command,
		target = description
	})
	
	await call(prefix % suffix)

	# Track command usage
	_increment_command_count(PopochiuEngineServices.e.current_command)


## Deselects this item if it is the current [member PopochiuIInventory.active] item.
func deselect() -> void:
	if PopochiuEngineServices.i.active and PopochiuEngineServices.i.active == self:
		PopochiuEngineServices.i.active = null


## Returns [code]true[/code] if the [param command] has ever been invoked on this object.
## This function is typically used in a command handler to provide different behaviors
## depending on whether the command has been used before or not.
func ever_invoked(command: int) -> bool:
	return _command_usage_count.has(command) and _command_usage_count[command] > 0


## Returns [code]true[/code] if this is the first time the [param command] is being invoked on this object.
## This function is typically used in a command handler to provide different behaviors
## depending on whether the command has been used before or not.
func first_invoked(command: int) -> bool:
	return not ever_invoked(command)


## Returns the number of times the [param command] has been invoked on this object.
func count_invoked(command: int) -> int:
	return _command_usage_count.get(command, 0)


#endregion

#region SetGet #####################################################################################
func set_max_quantity(value: int) -> void:
	# Clamp to a minimum of 1: a value below 1 would make the item permanently un-addable
	# and break the first-add vs. stacking logic inside add().
	max_quantity = max(1, value)


func set_ever_collected(value: bool) -> void:
	# Once true, ever_collected can never be false again
	if ever_collected:
		return
	
	ever_collected = value


func get_description() -> String:
	if Engine.is_editor_hint():
		if description.is_empty():
			description = name
		return description
	return tr(description)


#endregion

#region Private ####################################################################################
# Deprecated compatibility setter. This keeps the old silent state-toggling semantics, but new
# code should use add()/remove() for gameplay flows or PopochiuIInventory.register_existing_item()
# for GUI bootstrap registration.
func set_in_inventory(value: bool) -> void:
	PopochiuLogHelper.print_warning(
		"Direct assignment to in_inventory is deprecated and only performs a silent state"
		+ " change. Use add()/remove() for normal inventory flow."
	)
	PopochiuEngineServices.i.set_item_in_inventory_bg(self, value, PopochiuEngineServices.c.player)


# Increments the usage count for the specified command
func _increment_command_count(command_id: int) -> void:
	_command_usage_count.get_or_add(command_id, 0)
	_command_usage_count[command_id] += 1


func _toggle_description(is_hover: bool) -> void:
	if is_hover:
		PopochiuEngineServices.g.mouse_entered_inventory_item.emit(self)
	else:
		last_click_button = -1
		
		PopochiuEngineServices.g.mouse_exited_inventory_item.emit(self)


func _on_gui_input(event: InputEvent) -> void: 
	if not PopochiuInputHelper.is_click_pressed(event): return
	
	var event_index := PopochiuInputHelper.get_click_button_index(event)
	
	# Fix #224 Clean E.clicked when an inventory item is clicked to ensure that the event is not
	# mishandled by the GUI
	if PopochiuEngineServices.e.clicked:
		PopochiuEngineServices.e.clicked = null
	
	PopochiuEngineServices.i.clicked = self
	last_click_button = event_index
	
	match event_index:
		MOUSE_BUTTON_LEFT:
			if PopochiuEngineServices.i.active:
				await on_item_used(PopochiuEngineServices.i.active)
			else:
				if DisplayServer.is_touchscreen_available():
					PopochiuEngineServices.g.mouse_entered_inventory_item.emit(self)
				
				await handle_command(event_index)
		MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE:
			if not PopochiuEngineServices.i.active:
				await handle_command(event_index)
	
	PopochiuEngineServices.i.clicked = null


#endregion
