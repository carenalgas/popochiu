# @popochiu-docs-ignore-class
extends Control

@export var always_visible := false
@export var hide_when_gui_is_blocked := false
## Defines the height in pixels of the zone where moving the mouse in the top of the screen will
## make the bar to show. Note: This value will be affected by the Experimental Scale GUI checkbox
## in Project Settings > Popochiu > GUI.
@export var input_zone_height := 0

var is_disabled := false
var tween: Tween = null

var _is_hidden := true
var _is_mouse_hover := false

@onready var panel_container: PanelContainer = %PanelContainer
@onready var box: HBoxContainer = %Box
@onready var settings_btn: TextureButton = %SettingsBtn
@onready var hidden_y := panel_container.position.y - panel_container.size.y


#region Godot ######################################################################################
func _ready():
	if not always_visible:
		panel_container.position.y = hidden_y
	
	if input_zone_height <= 0:
		input_zone_height = int(panel_container.get_rect().size.y / 2.0)
	
	# Connect to children signals
	settings_btn.pressed.connect(_on_settings_pressed)
	settings_btn.mouse_entered.connect(_on_settings_mouse_entered)
	settings_btn.mouse_exited.connect(_on_settings_mouse_exited)
	
	# Connect to singletons signals
	PopochiuSingletons.i.inventory_show_requested.connect(_show_and_hide)
	PopochiuSingletons.i.inventory_hide_requested.connect(_close)
	PopochiuSingletons.i.item_added.connect(_on_item_added)
	PopochiuSingletons.i.item_removed.connect(_on_item_removed)
	PopochiuSingletons.i.item_replaced.connect(_on_item_replaced)
	PopochiuSingletons.c.player_changed.connect(_on_player_changed)
	PopochiuSingletons.g.blocked.connect(_on_gui_blocked)
	PopochiuSingletons.g.unblocked.connect(_on_gui_unblocked)
	
	# Check if there are already items in the inventory (set manually in the scene)
	for ii in box.get_children():
		if ii is PopochiuInventoryItem:
			PopochiuSingletons.i.register_existing_item(ii)
	
	set_process_input(not always_visible)


func _input(event: InputEvent) -> void:
	if not event is InputEventMouseMotion: return
	if settings_btn.is_hovered(): return
	
	var rect := panel_container.get_rect()
	rect.size += Vector2(0.0, input_zone_height)
	if PopochiuSingletons.e.settings.scale_gui:
		rect = Rect2(
			panel_container.get_rect().position * PopochiuSingletons.e.scale,
			panel_container.get_rect().size * PopochiuSingletons.e.scale
		)
	
	if rect.has_point(get_global_mouse_position()):
		_is_mouse_hover = true
		
		if PopochiuSingletons.i.active:
			PopochiuSingletons.cursor.hide_main_cursor()
			PopochiuSingletons.cursor.show_secondary_cursor()
		else:
			PopochiuSingletons.cursor.show_cursor("gui")
	elif _is_mouse_hover:
		_is_mouse_hover = false
		
		if PopochiuSingletons.d.current_dialog:
			PopochiuSingletons.cursor.show_cursor("gui")
		elif PopochiuSingletons.g.gui.is_showing_dialog_line:
			PopochiuSingletons.cursor.show_cursor("wait")
		else:
			PopochiuSingletons.cursor.show_cursor("normal")
		
		if PopochiuSingletons.i.active:
			PopochiuSingletons.cursor.hide_main_cursor()
			PopochiuSingletons.cursor.show_secondary_cursor()
	
	if _is_hidden and rect.has_point(get_global_mouse_position()):
		_open()
	elif not _is_hidden and not rect.has_point(get_global_mouse_position()):
		_close()


#endregion

#region Private ####################################################################################
# Called when [param item] is added to [param character]'s inventory.
func _on_item_added(item: PopochiuInventoryItem, character: PopochiuCharacter) -> void:
	if character != PopochiuSingletons.c.player: return

	PopochiuSingletons.g.block()
	await show_item(item)
	PopochiuSingletons.i.item_add_done.emit(item, character)
	PopochiuSingletons.g.unblock(true)


# Called when [param item] is removed from [param character]'s inventory.
func _on_item_removed(item: PopochiuInventoryItem, character: PopochiuCharacter) -> void:
	if character != PopochiuSingletons.c.player: return

	PopochiuSingletons.g.block()
	await hide_item(item)
	PopochiuSingletons.i.item_remove_done.emit(item, character)
	PopochiuSingletons.g.unblock()


# Called when [param item] is replaced in [param character]'s inventory by [param new_item].
func _on_item_replaced(
	item: PopochiuInventoryItem, new_item: PopochiuInventoryItem, character: PopochiuCharacter
) -> void:
	if character != PopochiuSingletons.c.player: return

	PopochiuSingletons.g.block()
	await swap_item(item, new_item)
	PopochiuSingletons.i.item_replace_done.emit()
	PopochiuSingletons.g.unblock()


# Repopulates the bar when the player character changes.
func _on_player_changed(
	_old_player: PopochiuCharacter, new_player: PopochiuCharacter
) -> void:
	clear()
	await populate(new_player)


func _on_settings_pressed() -> void:
	PopochiuSingletons.g.popup_requested.emit("SimpleClickSettings")


func _on_settings_mouse_entered() -> void:
	if PopochiuSingletons.i.active:
		PopochiuSingletons.cursor.show_main_cursor()
		PopochiuSingletons.cursor.hide_secondary_cursor()
	
	PopochiuSingletons.cursor.show_cursor("gui")


func _on_settings_mouse_exited() -> void:
	if PopochiuSingletons.g.is_blocked: return
	
	if PopochiuSingletons.d.current_dialog:
		PopochiuSingletons.cursor.show_cursor("gui")
	elif PopochiuSingletons.g.gui.is_showing_dialog_line:
		PopochiuSingletons.cursor.show_cursor("wait")
	else:
		PopochiuSingletons.cursor.show_cursor("normal")
	
	if PopochiuSingletons.i.active:
		PopochiuSingletons.cursor.hide_main_cursor()
		PopochiuSingletons.cursor.show_secondary_cursor()


func _open() -> void:
	if always_visible: return
	if not is_disabled and panel_container.position.y != hidden_y: return
	
	if is_instance_valid(tween) and tween.is_running():
		tween.kill()
	
	tween = create_tween().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tween.tween_property(
		panel_container, "position:y", 0.0, 0.5
	).from(hidden_y if not is_disabled else panel_container.position.y)
	
	_is_hidden = false


func _close() -> void:
	if always_visible: return
	await get_tree().process_frame
	
	if is_instance_valid(tween) and tween.is_running():
		tween.kill()
	
	tween = create_tween()
	tween.tween_property(
		panel_container, "position:y",
		hidden_y if not is_disabled else hidden_y - 3.5,
		0.2
	).from(0.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	
	_is_hidden = true


func _on_tween_finished() -> void:
	_is_hidden = panel_container.position.y == hidden_y


func show_item(item: PopochiuInventoryItem) -> void:
	box.add_child(item)
	
	item.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	item.size_flags_vertical = Control.SIZE_FILL
	item.expand_mode = TextureRect.EXPAND_FIT_WIDTH
	
	if not item.selected.is_connected(_change_cursor):
		item.selected.connect(_change_cursor)
	
	if not always_visible and not PopochiuSingletons.i.is_restoring:
		# Show the inventory for a while and hide after a couple of seconds so players can see the
		# item being added to the inventory
		set_process_input(false)
		
		_open()
		await get_tree().create_timer(2.0).timeout
		
		# The mouse not being on the inventory can close the inventory prior to the 2 seconds
		# expiring. This check fixes this. Bug 350.
		if not _is_hidden:
			_close()
			await get_tree().create_timer(0.5).timeout

		set_process_input(true)
	else:
		await get_tree().process_frame


func hide_item(item: PopochiuInventoryItem) -> void:
	if item.selected.is_connected(_change_cursor):
		item.selected.disconnect(_change_cursor)
	box.remove_child(item)
	
	if not always_visible:
		PopochiuSingletons.cursor.show_cursor()
		PopochiuSingletons.g.show_hover_text()
		
		if not PopochiuSingletons.i.is_restoring:
			_close()
			await get_tree().create_timer(1.0).timeout
	
	await get_tree().process_frame


func _change_cursor(item: PopochiuInventoryItem) -> void:
	PopochiuSingletons.i.set_active_item(item)


func swap_item(item: PopochiuInventoryItem, new_item: PopochiuInventoryItem) -> void:
	if item.selected.is_connected(_change_cursor):
		item.selected.disconnect(_change_cursor)
	item.replace_by(new_item)
	if not new_item.selected.is_connected(_change_cursor):
		new_item.selected.connect(_change_cursor)
	await get_tree().process_frame


func _show_and_hide(time := 1.0) -> void:
	set_process_input(false)
	_open()
	await tween.finished
	await PopochiuSingletons.e.wait(time)
	
	_close()
	await tween.finished
	
	set_process_input(true)
	PopochiuSingletons.i.inventory_shown.emit()


func _on_gui_blocked() -> void:
	set_process_input(false)
	
	if hide_when_gui_is_blocked:
		hide()


func _on_gui_unblocked() -> void:
	set_process_input(true)
	
	if hide_when_gui_is_blocked:
		show()


## Removes all inventory items from the bar without emitting inventory signals.
## Used when switching the displayed player character so the new character's inventory can be
## populated.
func clear() -> void:
	for child: Control in box.get_children():
		if not child is PopochiuInventoryItem:
			continue
		if child.selected.is_connected(_change_cursor):
			child.selected.disconnect(_change_cursor)
		box.remove_child(child)


## Populates the bar with all items from [param character]'s inventory.
## Items are added silently (without entrance animation) by temporarily setting
## [member PopochiuIInventory.is_restoring] to [code]true[/code].
func populate(character: PopochiuCharacter) -> void:
	if not is_instance_valid(character):
		return
	
	var was_restoring := PopochiuSingletons.i.is_restoring
	PopochiuSingletons.i.is_restoring = true
	
	for entry: PopochiuInventoryEntry in character.inventory.values():
		if is_instance_valid(entry.item):
			await show_item(entry.item)
	
	PopochiuSingletons.i.is_restoring = was_restoring


#endregion
