# @popochiu-docs-ignore-class
class_name PopochiuGraphicInterface
extends Control
## Handles the in-game Graphic Interface.
##
## You can extend this class to create your own GUI, or use one of the built-in templates for:
## 2-click context-sensitive, 9 verbs and Sierra style.
## 
## Inventory lifecycle is handled by the components holding the items (e.g. SimpleClickBar,
## PopochiuInventoryGrid), which subscribe to PopochiuEngineServices.i signals directly.

## The alpha value ([code]modulate.a[/code]) to set to GUI components when they are not selected.
const UNSELECTED_ALPHA = 0.5
## The alpha value ([code]modulate.a[/code]) to set to GUI components when they are selected.
const SELECTED_ALPHA = 1.0

## Stack of opened popups.
var popups_stack := []
## Whether a dialog line is being displayed.
var is_showing_dialog_line := false

var _components_map := {}


#region Godot ######################################################################################
func _ready():
	for node: Control in (
		get_tree().get_nodes_in_group("popochiu_gui_component")
		+ get_tree().get_nodes_in_group("popochiu_gui_popup")
	):
		_components_map[node.name] = node
	
	# Connect to singleton signals
	PopochiuEngineServices.g.blocked.connect(_on_blocked)
	PopochiuEngineServices.g.unblocked.connect(_on_unblocked)
	PopochiuEngineServices.g.hidden.connect(on_hidden)
	PopochiuEngineServices.g.shown.connect(on_shown)
	PopochiuEngineServices.g.system_text_shown.connect(_on_system_text_shown)
	PopochiuEngineServices.g.system_text_hidden.connect(_on_system_text_hidden)
	PopochiuEngineServices.g.mouse_entered_clickable.connect(_on_mouse_entered_clickable)
	PopochiuEngineServices.g.mouse_exited_clickable.connect(_on_mouse_exited_clickable)
	PopochiuEngineServices.g.mouse_entered_inventory_item.connect(_on_mouse_entered_inventory_item)
	PopochiuEngineServices.g.mouse_exited_inventory_item.connect(_on_mouse_exited_inventory_item)
	PopochiuEngineServices.g.dialog_line_started.connect(_on_dialog_line_started)
	PopochiuEngineServices.g.dialog_line_finished.connect(_on_dialog_line_finished)
	PopochiuEngineServices.d.dialog_started.connect(_on_dialog_started)
	PopochiuEngineServices.g.dialog_options_shown.connect(_on_dialog_options_shown)
	PopochiuEngineServices.d.dialog_finished.connect(_on_dialog_finished)
	PopochiuEngineServices.i.item_selected.connect(_on_inventory_item_selected)
	PopochiuEngineServices.c.player_changed.connect(_on_player_changed)
	PopochiuEngineServices.e.game_saved.connect(_on_game_saved)
	PopochiuEngineServices.e.game_loaded.connect(_on_game_loaded)
	
	if PopochiuEngineServices.e.settings.is_pixel_art_game:
		# Apply this filter so the font doesn't blur
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	if PopochiuEngineServices.e.settings.scale_gui:
		size = get_viewport_rect().size / PopochiuEngineServices.e.scale
		scale = PopochiuEngineServices.e.scale
		
		# Adjust nodes with a "text" property that is a String in order to try to prevent glitches
		# when rendering its font
		_adjust_nodes_text(get_children())


#endregion

#region Virtual ####################################################################################
## Called when the GUI is blocked and not intended to handle input events.
func _on_blocked(props := { blocking = true }) -> void:
	pass


## Called when the GUI is unblocked and can handle input events again.
func _on_unblocked() -> void:
	pass


## Called when the GUI is hidden.
func _on_hidden() -> void:
	pass


## Called when the GUI is shown.
func _on_shown() -> void:
	pass


## Called when [method G.show_system_text] is executed. Shows [param msg] in the [SystemText]
## component.
func _on_system_text_shown(msg: String) -> void:
	pass


## Called once the player closes the [SystemText] component by default when clicking anywhere on the
## screen.
func _on_system_text_hidden() -> void:
	pass


## Called when the mouse enters (hovers) [param clickable].
func _on_mouse_entered_clickable(clickable: PopochiuClickable) -> void:
	pass


## Called when the mouse exits [param clickable].
func _on_mouse_exited_clickable(clickable: PopochiuClickable) -> void:
	pass


## Called when the mouse enters (hovers) [param inventory_item].
func _on_mouse_entered_inventory_item(inventory_item: PopochiuInventoryItem) -> void:
	pass


## Called when the mouse exits [param inventory_item].
func _on_mouse_exited_inventory_item(inventory_item: PopochiuInventoryItem) -> void:
	pass


## Called when a dialog line is said by a [PopochiuCharacter] (this is when
## [method PopochiuCharacter.say] is called.
func _on_dialog_line_started() -> void:
	pass


## Called when a dialog line said by a [PopochiuCharacter] finishes (this is after players click the
## screen anywhere to make the dialog line disappear).
func _on_dialog_line_finished() -> void:
	pass


## Called when [param dialog] starts (this is after calling [method PopochiuDialog.start]).
func _on_dialog_started(dialog: PopochiuDialog) -> void:
	pass


## Called when the running [PopochiuDialog] shows its options on screen.
func _on_dialog_options_shown() -> void:
	pass


## Called when [param dialog] finishes (this is afet calling [method PopochiuDialog.stop]).
func _on_dialog_finished(dialog: PopochiuDialog) -> void:
	pass


## Called when [param item] is selected in the inventory (i.e. by clicking it).
func _on_inventory_item_selected(item: PopochiuInventoryItem) -> void:
	pass


## Called when the player character changes from [param old_player] to [param new_player].[br]
## GUI templates should override this to swap the displayed inventory contents.
func _on_player_changed(_old_player: PopochiuCharacter, _new_player: PopochiuCharacter) -> void:
	pass


## Called when [param item] is added to [param character]'s inventory.[br]
## @deprecated Available in 2.2 - Will be removed in 2.3. Inventory holders (e.g. SimpleClickBar,
## PopochiuInventoryGrid) subscribe to
## [signal PopochiuIInventory.item_added] directly and complete the handshake themselves.
func _on_item_added(_item: PopochiuInventoryItem, _character: PopochiuCharacter) -> void:
	pass


## Called when [param item] is removed from [param character]'s inventory.[br]
## @deprecated Available in 2.2 - Will be removed in 2.3. Inventory holders (e.g. SimpleClickBar,
## PopochiuInventoryGrid) subscribe to
## [signal PopochiuIInventory.item_removed] directly and complete the handshake themselves.
func _on_item_removed(_item: PopochiuInventoryItem, _character: PopochiuCharacter) -> void:
	pass


## Called when [param item] is replaced in [param character]'s inventory by [param new_item].[br]
## @deprecated Available in 2.2 - Will be removed in 2.3. Inventory holders (e.g. SimpleClickBar,
## PopochiuInventoryGrid) subscribe to
## [signal PopochiuIInventory.item_replaced] directly and complete the handshake themselves.
func _on_item_replaced(_item: PopochiuInventoryItem, _new_item: PopochiuInventoryItem, _character: PopochiuCharacter) -> void:
	pass


## Called when the game is saved. By default, it shows [code]Game saved[/code] in the SystemText
## component.
func _on_game_saved() -> void:
	pass


## Called when a game is loaded. [param loaded_game] has the loaded data. By default, this emits
## the [signal G.load_feedback_finished] signal.
func _on_game_loaded(loaded_game: Dictionary) -> void:
	PopochiuEngineServices.g.load_feedback_finished.emit()


## Called by [b]cursor.gd[/b] to get the name of the cursor texture to show.
func _get_cursor_name() -> String:
	return ""


#endregion

#region Public #####################################################################################
## Returns the GUI component which [member Node.name] matches [param component_name].
## GUI components are those nodes that are in any of this groups:
## [code]popochiu_gui_component[/code] and [code]popochiu_gui_popup[/code].
func get_component(component_name: String) -> Control:
	if _components_map.has(component_name):
		return _components_map[component_name]
	else:
		PopochiuLogHelper.print_warning("No GUI component with name %s" % component_name)
	
	return null


## Returns the name of the cursor texture to show. [code]"normal"[/code] is returned by default.
func get_cursor_name() -> String:
	return "normal" if _get_cursor_name().is_empty() else _get_cursor_name()


func on_hidden() -> void:
	hide()
	_on_hidden()


func on_shown() -> void:
	show()
	_on_shown()


#endregion

#region Private ####################################################################################
func _adjust_nodes_text(nodes_array: Array) -> void:
	for node: Node in nodes_array:
		_adjust_nodes_text(node.get_children())
		if not node.get("text") or not typeof(node.get("text")) == TYPE_STRING: continue
		if node.text.length() % 2 != 0:
			node.text += " "


#endregion
