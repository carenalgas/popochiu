# @popochiu-docs-category game-user-interface
class_name SimpleClickGUI
extends PopochiuGraphicInterface
## Defines the behavior of the 2-click Context-sensitive GUI.
##
## In this GUI, players interact with objects in the game based on the clicked mouse button. The
## inventory bar is in the top left corner of the screen, and the settings bar is in the top right
## corner of the screen.

#region Godot ######################################################################################
func _ready() -> void:
	super()
	
	# Connect to Global classes signals
	PopochiuEngineServices.cursor.replace_frames($Cursor)
	PopochiuEngineServices.cursor.show_cursor()
	
	$Cursor.hide()


#endregion

#region Virtual ####################################################################################
## Called when the GUI is blocked and not intended to handle input events.
func _on_blocked(props := { blocking = true }) -> void:
	PopochiuEngineServices.cursor.show_cursor("wait")
	PopochiuEngineServices.cursor.is_blocked = true


## Called when the GUI is unblocked and can handle input events again.
func _on_unblocked() -> void:
	PopochiuEngineServices.cursor.is_blocked = false
	
	if PopochiuEngineServices.i.active:
		PopochiuEngineServices.cursor.hide_main_cursor()
		PopochiuEngineServices.cursor.show_secondary_cursor()
	elif PopochiuEngineServices.e.hovered:
		# Fixes #315 by showing the right cursor when it is over a PopochiuClickable after closing
		# the SystemText component
		PopochiuEngineServices.cursor.show_cursor(
			PopochiuEngineServices.cursor.get_type_name(PopochiuEngineServices.e.hovered.cursor)
		)
	else:
		PopochiuEngineServices.cursor.show_cursor(get_cursor_name())


## Called when text is shown in the [SystemText] component. Clears the [HoverText] and shows the
## [code]"wait"[/code] cursor.
func _on_system_text_shown(msg: String) -> void:
	PopochiuEngineServices.g.show_hover_text()
	PopochiuEngineServices.cursor.show_cursor("wait", true)


## Called when the [SystemText] component hides. If a [PopochiuInventoryItem] is active, the cursor
## takes its texture, otherwise the default cursor is restored.
func _on_system_text_hidden() -> void:
	if PopochiuEngineServices.i.active:
		PopochiuEngineServices.cursor.hide_main_cursor()
		PopochiuEngineServices.cursor.show_secondary_cursor()
	else:
		PopochiuEngineServices.cursor.show_cursor()


## Called when the mouse enters (hovers) [param clickable]. Changes the cursor texture and
## displays the [member PopochiuClickable.description] in the [HoverText] component.
func _on_mouse_entered_clickable(clickable: PopochiuClickable) -> void:
	if PopochiuEngineServices.g.is_blocked: return
	
	if not (PopochiuEngineServices.i.active or is_showing_dialog_line):
		PopochiuEngineServices.cursor.show_cursor(PopochiuEngineServices.cursor.get_type_name(clickable.cursor))
	if not PopochiuEngineServices.i.active:
		PopochiuEngineServices.g.show_hover_text(clickable.description)
	else:
		PopochiuEngineServices.g.show_hover_text(
			'Use %s with %s' % [PopochiuEngineServices.i.active.description, clickable.description]
		)


## Called when the mouse exits [param clickable]. Clears the [HoverText] and restores the default
## cursor if no [PopochiuInventoryItem] is active.
func _on_mouse_exited_clickable(clickable: PopochiuClickable) -> void:
	PopochiuEngineServices.g.show_hover_text()
	
	if PopochiuEngineServices.i.active or is_showing_dialog_line: return
	
	PopochiuEngineServices.cursor.show_cursor("gui" if PopochiuEngineServices.d.current_dialog else "normal")


## Called when the mouse enters (hovers) [param inventory_item]. Changes the cursor texture and
## displays the [member PopochiuInventoryItem.description] in the [HoverText] component.
func _on_mouse_entered_inventory_item(inventory_item: PopochiuInventoryItem) -> void:
	if PopochiuEngineServices.g.is_blocked: return
	
	if not PopochiuEngineServices.i.active:
		PopochiuEngineServices.cursor.show_cursor(PopochiuEngineServices.cursor.get_type_name(inventory_item.cursor))
		PopochiuEngineServices.g.show_hover_text(inventory_item.description)
	elif PopochiuEngineServices.i.active != inventory_item:
		PopochiuEngineServices.g.show_hover_text(
			'Use %s with %s' % [PopochiuEngineServices.i.active.description, inventory_item.description]
		)
	else:
		PopochiuEngineServices.g.show_hover_text(inventory_item.description)


## Called when the mouse exits [param inventory_item]. Clears the [HoverText] and restores the
## default cursor if no [PopochiuInventoryItem] is active.
func _on_mouse_exited_inventory_item(inventory_item: PopochiuInventoryItem) -> void:
	if PopochiuEngineServices.g.is_blocked: return
	
	PopochiuEngineServices.g.show_hover_text()
	
	if PopochiuEngineServices.i.active: return
	
	PopochiuEngineServices.cursor.show_cursor()


## Called when a dialog line starts. It shows the [code]"wait"[/code] cursor.
func _on_dialog_line_started() -> void:
	is_showing_dialog_line = true
	
	PopochiuEngineServices.cursor.show_cursor("wait")


## Called when a dialog line finishes. Shows the [code]"normal"[/code] cursor if there is no
## [PopochiuDialog] active, otherwise shows the [code]"gui"[/code] cursor.
func _on_dialog_line_finished() -> void:
	is_showing_dialog_line = false
	
	if PopochiuEngineServices.d.current_dialog:
		PopochiuEngineServices.cursor.show_cursor("gui")
	elif PopochiuEngineServices.e.hovered:
		PopochiuEngineServices.cursor.show_cursor(
			PopochiuEngineServices.cursor.get_type_name(PopochiuEngineServices.e.hovered.cursor)
		)
	else:
		PopochiuEngineServices.cursor.show_cursor("normal")


## Called when a [PopochiuDialog] starts. Shows the [code]"gui"[/code] cursor and clears the
## [HoverText] component.
func _on_dialog_started(dialog: PopochiuDialog) -> void:
	PopochiuEngineServices.cursor.show_cursor("gui")
	PopochiuEngineServices.g.show_hover_text()


## Called when the running [PopochiuDialog] shows its options on screen. It shows the
## [code]"gui"[/code] cursor.
func _on_dialog_options_shown() -> void:
	PopochiuEngineServices.cursor.unblock()
	PopochiuEngineServices.cursor.show_cursor("gui")


## Called when a [PopochiuDialog] finishes. It shows the default cursor.
func _on_dialog_finished(dialog: PopochiuDialog) -> void:
	PopochiuEngineServices.cursor.show_cursor()


## Called when the active [PopochiuInventoryItem] changes. If there is one, hides the main cursor
## to display the [member PopochiuInventoryItem.texture], otherwise shows the default cursor.
func _on_inventory_item_selected(item: PopochiuInventoryItem) -> void:
	if is_instance_valid(item):
		PopochiuEngineServices.cursor.set_secondary_cursor_texture(item.texture)
		PopochiuEngineServices.cursor.hide_main_cursor()
	else:
		PopochiuEngineServices.cursor.remove_secondary_cursor_texture()
		PopochiuEngineServices.cursor.show_cursor()


## Called when the game is saved. By default, it shows [code]Game saved[/code] in the SystemText
## component.
func _on_game_saved() -> void:
	PopochiuEngineServices.g.show_system_text("Game saved")


## Called when a game is loaded. [param loaded_game] has the loaded data. By default, it shows
## [code]Game loaded[/code] in the SystemText component.
func _on_game_loaded(loaded_game: Dictionary) -> void:
	await PopochiuEngineServices.g.show_system_text("Game loaded")
	
	super(loaded_game)


#endregion
