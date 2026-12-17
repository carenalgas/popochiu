# @popochiu-docs-category base-classes
@tool
class_name PopochiuClickable
extends Area2D
## Base class for interactive objects that respond to mouse events.
##
## This is the parent class for [PopochiuProp], [PopochiuHotspot], and [PopochiuCharacter].
## It handles click detection, hover states, and provides a baseline system for rendering order.
## Two [CollisionPolygon2D] nodes are used: one for player interaction and one for scaling.

## Used to allow devs to define the cursor type for the clickable.
const CURSOR := preload("res://addons/popochiu/engine/cursor/cursor.gd")

## The identifier of the object used in scripts.
@export var script_name := ""
## The text shown to players when the cursor hovers the object.
@export var description := ""
## Whether the object will react to interactions.
@export var clickable := true: set = set_clickable
## The [code]y[/code] position of the baseline relative to the center of the object.
@export var baseline := 0
## The [Vector2] position where characters will move when approaching the object.
@export var walk_to_point := Vector2.ZERO
## The [Vector2] position where characters will turn looking at the object.
@export var look_at_point := Vector2.ZERO
## The [Vector2] position where the hotspot beacon is drawn, relative to the object.
@export var hotspot_beacon_pos := Vector2.ZERO
## Name of the [b]HotspotBeacons[/b] child to use as this object's beacon, from the GUI scene.
## Leave empty to use the default variant from Project Settings.
@export var hotspot_beacon_variant := ""
## The cursor to use when the mouse hovers the object.
@export var cursor: CURSOR.Type = CURSOR.Type.NONE
## Whether the object will be rendered always above other objects in the room.
@export var always_on_top := false
## Stores the vertices to assign to the [b]InteractionPolygon[/b] child during runtime.
## This is used by [PopochiuRoom] to store the info in its [code].tscn[/code].
@export var interaction_polygon := PackedVector2Array()
## Stores the position to assign to the [b]InteractionPolygon[/b] child during runtime.
## This is used by [PopochiuRoom] to store the info in its [code].tscn[/code].
@export var interaction_polygon_position := Vector2.ZERO

## Emitted when the clickable starts moving.
signal movement_started
## Emitted when the clickable finishes moving or is repositioned.
signal movement_ended

## The [PopochiuRoom] to which the object belongs.
var room: Node2D = null: set = set_room
## The [Vector2] center of the [b]InteractionPolygon[/b] in the object's local coordinates.
## Use [method update_centroid] to recalculate it after changing the polygon.
var centroid := Vector2.ZERO
## The number of times this object has been left-clicked.
var times_clicked := 0
## The number of times this object has been double-clicked.
var times_double_clicked := 0
## The number of times this object has been right-clicked.
var times_right_clicked := 0
## The number of times this object has been middle-clicked.
var times_middle_clicked := 0
# NOTE: Don't know if this will make sense, or if this object should emit a signal about the click
# 		(command execution).
## Stores the last [enum MouseButton] pressed on this object.
var last_click_button := -1
## Whether the clickable is currently moving via the move_to function.
var is_moving := false

# Dictionary storing command usage counts {command_id: count}
var _command_usage_count := {}
# Used for tracking if a double click has occurred.
var _has_double_click: bool = false
# Current active tween for movement
var _movement_tween: Tween = null


#region Godot ######################################################################################
func _ready():
	add_to_group("PopochiuClickable")

	if Engine.is_editor_hint():
		# Add interaction polygon to the proper group
		if (get_node_or_null("InteractionPolygon") != null):
			get_node("InteractionPolygon").add_to_group(
				PopochiuEditorHelper.POPOCHIU_OBJECT_POLYGON_GROUP
			)

		# Ignore assigning the polygon when:
		if (
			get_node_or_null("InteractionPolygon") == null # there is no InteractionPolygon node
			or not get_parent() is Node2D # editing it in the .tscn file of the object directly
			or self is PopochiuCharacter # avoid resetting the polygon for characters (see issue #158))
		):
			return

		if interaction_polygon.is_empty():
			interaction_polygon = get_node("InteractionPolygon").polygon
			interaction_polygon_position = get_node("InteractionPolygon").position
		else:
			get_node("InteractionPolygon").polygon = interaction_polygon
			get_node("InteractionPolygon").position = interaction_polygon_position

		update_centroid()

		# If we are in the editor, we're done
		return

	# When the game is running...
	# Update the node's polygon when:
	if (
		get_node_or_null("InteractionPolygon") # there is an InteractionPolygon node
		and not self is PopochiuCharacter # avoids resetting the polygon (see issue #158)
	):
		get_node("InteractionPolygon").polygon = interaction_polygon
		get_node("InteractionPolygon").position = interaction_polygon_position

	update_centroid()

	visibility_changed.connect(_toggle_input)

	# Ignore this object if it is a temporary one (its name has *)
	if clickable and not has_meta("EDITOR_TMP_COPY_OF"):
		# Connect to own signals
		mouse_entered.connect(_on_mouse_entered)
		mouse_exited.connect(_on_mouse_exited)
		# Fix #183 by listening only to inputs in this CollisionObject2D
		input_event.connect(_on_input_event)


func _notification(event: int) -> void:
	if event == NOTIFICATION_EDITOR_PRE_SAVE:
		interaction_polygon = get_node("InteractionPolygon").polygon
		interaction_polygon_position = get_node("InteractionPolygon").position
		update_centroid()


#endregion

#region Virtual ####################################################################################
## Called when the room containing this node is set.
func _on_room_set() -> void:
	pass


## Called when the node is clicked.[br]
## Override to implement custom click behavior.
func _on_click() -> void:
	pass


## Called when the node is double-clicked.[br]
## Override to implement custom double click behavior.
func _on_double_click() -> void:
	pass


## Called when the node is right-clicked.[br]
## Override to implement custom right click behavior.
func _on_right_click() -> void:
	pass


## Called when the node is middle-clicked.[br]
## Override to implement custom middle click behavior.
func _on_middle_click() -> void:
	pass


## Called when the node is clicked and there is an active inventory item.
## [param item] is the currently selected (active) inventory item.[br]
## Override to implement custom behavior when an inventory item is used on this clickable.
func _on_item_used(item: PopochiuInventoryItem) -> void:
	pass


## Called after the clickable's position changes to synchronize internal state.
##
## This is intended to be overridden by child classes to update any internal variables.
## Use it in game scripts only if you know what you're doing.
func _on_position_changed() -> void:
	pass


## Called when the clickable starts moving.
func _on_movement_started() -> void:
	pass


## Called when the clickable stops moving.
func _on_movement_ended() -> void:
	pass


#endregion

#region Public #####################################################################################
## Hides and disables this node.
##
## [i]This method is intended to be used inside a [method Popochiu.queue] of instructions.[/i]
func queue_disable() -> Callable:
	return func(): await disable()


## Hides and disables this node.
func disable() -> void:
	visible = false
	clickable = false

	await get_tree().process_frame


## Shows and enables this node.
##
## [i]This method is intended to be used inside a [method Popochiu.queue] of instructions.[/i]
func queue_enable() -> Callable:
	return func(): await enable()


## Shows and enables this node.
func enable() -> void:
	visible = true
	clickable = true

	await get_tree().process_frame


## Returns whether this object is currently enabled (visible, clickable and - for good measure
## - input pickable).
func is_enabled() -> bool:
	return visible and clickable and input_pickable


## Enables the clickable property and makes the object input pickable.
##
## [i]This method is intended to be used inside a [method Popochiu.queue] of instructions.[/i]
func queue_enable_clickable() -> Callable:
	return func(): await enable_clickable()


## Enables the clickable property and makes the object input pickable.
func enable_clickable() -> void:
	clickable = true
	input_pickable = true


## Disables the clickable property and makes the object not input pickable.
##
## [i]This method is intended to be used inside a [method Popochiu.queue] of instructions.[/i]
func queue_disable_clickable() -> Callable:
	return func(): await disable_clickable()


## Disables the clickable property and makes the object not input pickable.
func disable_clickable() -> void:
	clickable = false
	input_pickable = false


## Recalculates [member centroid] from the [b]InteractionPolygon[/b] child polygon.
func update_centroid() -> void:
	var polygon_node := get_node_or_null("InteractionPolygon") as CollisionPolygon2D

	if polygon_node == null or polygon_node.polygon.is_empty():
		centroid = Vector2.ZERO
		return

	# Transform the polygon to this object's local space so the centroid is independent of the
	# polygon node's offset, rotation, or scale.
	var points := PackedVector2Array()
	for point in polygon_node.polygon:
		points.append(polygon_node.transform * point)

	centroid = _compute_polygon_centroid(points)


## Returns the [member description] of the node translated via [method Object.tr].
func get_description() -> String:
	if Engine.is_editor_hint():
		if description.is_empty():
			description = name
		return description
	return tr(description)


## Called by the engine when the object is left clicked.
func on_click() -> void:
	await _on_click()


## Called by the engine when the object is double clicked.
func on_double_click() -> void:
	_reset_double_click()
	await _on_double_click()

	# Single clicks clear the target when their command ends. Do the same here, or the stale
	# target would block every later click on this object (#624).
	if PopochiuUtils.e.clicked == self:
		PopochiuUtils.e.clicked = null


## Called by the engine when the object is right clicked.
func on_right_click() -> void:
	await _on_right_click()


## Called by the engine when the object is middle clicked.
func on_middle_click() -> void:
	await _on_middle_click()


## Called by the engine when an [param item] is used on this object.
## Using an items means clicking on the object while an inventory item is active.
func on_item_used(item: PopochiuInventoryItem) -> void:
	await _on_item_used(item)
	# after item has been used return to normal state
	PopochiuUtils.i.active = null


## Triggers the proper GUI command for the clicked mouse button identified with [param button_idx],
## which can be [enum MouseButton].MOUSE_BUTTON_LEFT, [enum MouseButton].MOUSE_BUTTON_RIGHT or
## [enum MouseButton].MOUSE_BUTTON_MIDDLE.[br]
## This is a plumbing method called by the engine when the object is clicked,
## and it's not intended for game scripts. Use it only if you know what you're doing.
func handle_command(button_idx: int) -> void:
	var command: String = PopochiuUtils.e.get_current_command_name().to_snake_case()
	var prefix := "on_%s"
	var suffix := "click"

	match button_idx:
		MOUSE_BUTTON_RIGHT:
			suffix = "right_" + suffix
		MOUSE_BUTTON_MIDDLE:
			suffix = "middle_" + suffix

	if not command.is_empty():
		var command_method := suffix.replace("click", command)

		if has_method(prefix % command_method):
			suffix = command_method

	PopochiuUtils.e.add_history({
		action = suffix if command.is_empty() else command,
		target = description
	})

	await call(prefix % suffix)

	# Track command usage
	_increment_command_count(PopochiuUtils.e.current_command)


## Smoothly moves the clickable to [param pos] (absolute)in the current room.
## [param speed] sets the movement speed in pixels per second. [param transition_type] and
## [param ease_type] control the tweening behavior.
## [b]Note:[/b] For [PopochiuCharacter], this ignores walkable areas and doesn't affect
## animation states.
##
## [i]This method is intended to be used inside a [method Popochiu.queue] of instructions.[/i]
func queue_move_to(
	pos: Vector2,
	speed: float = 100.0,
	transition_type: Tween.TransitionType = Tween.TRANS_LINEAR,
	ease_type: Tween.EaseType = Tween.EASE_IN_OUT
) -> Callable:
	return func(): await move_to(pos, speed, transition_type, ease_type)


## Smoothly moves the clickable to [param pos] (absolute) in the current room.
## [param speed] sets the movement speed in pixels per second. [param transition_type] and
## [param ease_type] control the tweening behavior.
## [b]Note:[/b] For [PopochiuCharacter], this ignores walkable areas and doesn't affect
## animation states.
func move_to(
	pos: Vector2,
	speed: float = 100.0,
	transition_type: Tween.TransitionType = Tween.TRANS_LINEAR,
	ease_type: Tween.EaseType = Tween.EASE_IN_OUT
) -> void:
	# Ignore if already moving
	if is_moving:
		await get_tree().process_frame
		return

	# Cancel any existing movement tween
	if _movement_tween and _movement_tween.is_valid():
		_movement_tween.kill()
		_movement_tween = null

	# Create new tween
	_movement_tween = create_tween()
	_movement_tween.set_trans(transition_type)
	_movement_tween.set_ease(ease_type)
	_movement_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_movement_tween.set_pause_mode(Tween.TWEEN_PAUSE_BOUND)

	# Calculate duration based on speed and distance
	var distance: float = position.distance_to(pos)
	var duration: float = distance / speed if speed > 0.0 else 0.0

	# Start movement
	is_moving = true
	movement_started.emit()

	# Create the tween animation
	_movement_tween.tween_property(self, "position", pos, duration)

	# Await for the movement to me completed
	await _movement_tween.finished

	# After the movement is completed
	is_moving = false

	# Sync internal position state
	_on_position_changed()

	_movement_tween = null
	movement_ended.emit()


## Instantly teleports the clickable to [param pos] (absolute) in the current room.
## You can set an [param offset] relative to the target position.
##
## [i]This method is intended to be used inside a [method Popochiu.queue] of instructions.[/i]
func queue_teleport_to_position(pos: Vector2, offset := Vector2.ZERO) -> Callable:
	return func(): await teleport_to_position(pos, offset)


## Instantly teleports the clickable to [param pos] (absolute) in the current room.
## You can set an [param offset] relative to the target position.
func teleport_to_position(pos: Vector2, offset: Vector2 = Vector2.ZERO) -> void:
	# Ignore if already moving
	if is_moving:
		return

	# Cancel any active movement
	if _movement_tween and _movement_tween.is_valid():
		_movement_tween.kill()
		_movement_tween = null

	# Update position immediately
	position = pos + offset

	# Sync internal position state
	_on_position_changed()

	# Notify that movement has ended
	movement_ended.emit()


## Instantly teleports the clickable to the [PopochiuProp] with matching [param id].
## You can set an [param offset] relative to the target position.
##
## [i]This method is intended to be used inside a [method Popochiu.queue] of instructions.[/i]
func queue_teleport_to_prop(id: String, offset := Vector2.ZERO) -> Callable:
	return func(): await teleport_to_prop(id, offset)


## Instantly teleports the clickable to the [PopochiuProp] with matching [param id].
## You can set an [param offset] relative to the target position.
func teleport_to_prop(id: String, offset := Vector2.ZERO) -> void:
	await _teleport_to_node(PopochiuUtils.r.current.get_prop(id), offset)


## Instantly teleports the clickable to the [PopochiuHotspot] with matching [param id].
## You can set an [param offset] relative to the target position.
##
## [i]This method is intended to be used inside a [method Popochiu.queue] of instructions.[/i]
func queue_teleport_to_hotspot(id: String, offset := Vector2.ZERO) -> Callable:
	return func(): await teleport_to_hotspot(id, offset)


## Instantly teleports the clickable to the [PopochiuHotspot] with matching [param id].
## You can set an [param offset] relative to the target position.
func teleport_to_hotspot(id: String, offset := Vector2.ZERO) -> void:
	await _teleport_to_node(PopochiuUtils.r.current.get_hotspot(id), offset)


## Instantly teleports the clickable to the [Marker2D] with matching [param id].
## You can set an [param offset] relative to the target position.
##
## [i]This method is intended to be used inside a [method Popochiu.queue] of instructions.[/i]
func queue_teleport_to_marker(id: String, offset := Vector2.ZERO) -> Callable:
	return func(): await teleport_to_marker(id, offset)


## Instantly teleports the clickable to the [Marker2D] with matching [param id].
## You can set an [param offset] relative to the target position.
func teleport_to_marker(id: String, offset := Vector2.ZERO) -> void:
	await _teleport_to_node(PopochiuUtils.r.current.get_marker(id), offset)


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
func set_clickable(value: bool) -> void:
	clickable = value
	input_pickable = clickable


func set_room(value: Node2D) -> void:
	room = value

	_on_room_set()


#endregion

#region Private ####################################################################################
# Area-weighted polygon centroid. Degenerate polygons fall back to the average of their vertices.
static func _compute_polygon_centroid(points: PackedVector2Array) -> Vector2:
	if points.is_empty():
		return Vector2.ZERO

	var area_sum := 0.0
	var weighted_sum := Vector2.ZERO
	var average := Vector2.ZERO

	for idx in points.size():
		var current := points[idx]
		var next := points[(idx + 1) % points.size()]
		var cross := current.x * next.y - next.x * current.y

		area_sum += cross
		weighted_sum += (current + next) * cross
		average += current

	area_sum *= 0.5
	average /= points.size()

	if is_zero_approx(area_sum):
		return average

	return weighted_sum / (6.0 * area_sum)


# Increments the usage count for the specified command
func _increment_command_count(command_id: int) -> void:
	_command_usage_count.get_or_add(command_id, 0)
	_command_usage_count[command_id] += 1


func _on_mouse_entered() -> void:
	if PopochiuUtils.e.hovered and is_instance_valid(PopochiuUtils.e.hovered) and (
		PopochiuUtils.e.hovered.get_parent() == self
		or get_index() < PopochiuUtils.e.hovered.get_index()
	):
		PopochiuUtils.e.add_hovered(self, true)
		return

	PopochiuUtils.e.add_hovered(self)

	PopochiuUtils.g.mouse_entered_clickable.emit(self)


func _on_mouse_exited() -> void:
	last_click_button = -1

	if PopochiuUtils.e.remove_hovered(self):
		PopochiuUtils.g.mouse_exited_clickable.emit(self)


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if PopochiuUtils.g.is_blocked or not PopochiuUtils.e.hovered or PopochiuUtils.e.hovered != self:
		return

	if _is_double_click(event):
		# The OS can report a double click after the single click was committed if its window is
		# longer than the project setting (#622). While the single command runs, the target is
		# this object, so drop the late double instead of running both handlers.
		if PopochiuUtils.e.clicked == self:
			_has_double_click = false
			return

		times_double_clicked += 1
		PopochiuUtils.e.clicked = self
		on_double_click()

		return

	if not await _is_click_pressed(event): return

	# A click on an object while its command is still running would start a second, concurrent
	# command (#624). The target is set to this object for the whole command.
	if PopochiuUtils.e.clicked == self:
		return

	var event_index := PopochiuUtils.get_click_button_index(event)

	# Record the button even for clicks that end up ignored, so game code can still tell which
	# event was the last one on this object.
	last_click_button = event_index

	# Active inventory items are used with left clicks only. Ignore right and middle clicks before
	# setting the target, or it stays set and the running-command guard ignores later clicks on
	# this object.
	if event_index != MOUSE_BUTTON_LEFT and PopochiuUtils.i.active:
		get_viewport().set_input_as_handled()
		return

	PopochiuUtils.e.clicked = self

	get_viewport().set_input_as_handled()

	match event_index:
		MOUSE_BUTTON_LEFT:
			if PopochiuUtils.i.active:
				await on_item_used(PopochiuUtils.i.active)
			else:
				await handle_command(event_index)
				times_clicked += 1
		MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE:
			await handle_command(event_index)

			if event_index == MOUSE_BUTTON_RIGHT:
				times_right_clicked += 1
			elif event_index == MOUSE_BUTTON_MIDDLE:
				times_middle_clicked += 1

	# Only release the target if it still points here. Another object may have been clicked
	# while this command was running.
	if PopochiuUtils.e.clicked == self:
		PopochiuUtils.e.clicked = null


# Instantly move the clickable to the node position
func _teleport_to_node(node: Node2D, offset: Vector2) -> void:
	# Ignore if already moving or the node is not valid
	if is_moving or not is_instance_valid(node):
		await get_tree().process_frame
		return

	# Cancel any active movement
	if _movement_tween and _movement_tween.is_valid():
		_movement_tween.kill()
		_movement_tween = null

	position = node.to_global(
		node.walk_to_point if node is PopochiuClickable else Vector2.ZERO
	) + offset

	# Sync internal position state
	_on_position_changed()

	# Notify that movement has ended
	movement_ended.emit()


func _toggle_input() -> void:
	if clickable:
		input_pickable = visible


# ---- Click and double-click resolution -----------------------------------------------------------
# The OS flags a double click only on the second press; the first press is an ordinary click, so
# the engine cannot know in advance that another one is coming. To run either the single or the
# double handler (never both), a single click is held for `double_click_delay` seconds and dropped
# if a double click arrives in the meantime.
#
# The delay must cover the platform double-click window. Godot uses the OS setting on Windows
# (GetDoubleClickTime, 500 ms by default and user adjustable) and on macOS (NSEvent.clickCount,
# also 500 ms by default), while Linux, Wayland, and Web use a hardcoded 400 ms. Godot does not
# expose the value read by (or set after) the environment, so `popochiu/input/double_click_delay` lets
# each project choose a window that fits its audience. A window shorter than the OS one means a
# slow double click arrives after the single click was committed: #622 drops it only while the single
# command is still running.
#
# This delay cannot live in PopochiuUtils. Its click predicates are synchronous and are used by
# dialog text, popups, GUI templates, inventory items, and room ground clicks, all of which must
# react immediately. Only object clicks pay the delay. See #198 for the original implementation,
# #512/#528 for the refactor that left the stale "duplicated functions" note, and #622/#624 for
# the current behavior.

# Checks if [param event] is an [InputEventMouseButton] event that is not a double click.
func _is_click(event: InputEvent) -> bool:
	if PopochiuUtils.is_click(event) and not PopochiuUtils.is_double_click(event):
		# Wait to let a potential double-click event arrive and set _has_double_click first.
		await PopochiuUtils.e.wait(_get_double_click_delay())

		if not _has_double_click:
			return true

	return false


# Checks if [param event] is a valid pressed click.
func _is_click_pressed(event: InputEvent) -> bool:
	if not _has_double_click:
		return await _is_click(event) and event.pressed
	else:
		return false


# Checks if [param event] is a double click event.
func _is_double_click(event: InputEvent) -> bool:
	if PopochiuUtils.is_double_click(event):
		_has_double_click = true
		return true

	return false


# Resets the double click state; the delay ensures the single-click path has already bailed out
# before the flag is cleared for the next interaction.
func _reset_double_click(double_click: bool = false) -> void:
	await PopochiuUtils.e.wait(_get_double_click_delay())
	_has_double_click = double_click


# Reads the delay on every use so a changed project setting applies without reloading scenes.
func _get_double_click_delay() -> float:
	return PopochiuUtils.e.settings.double_click_delay


#endregion
