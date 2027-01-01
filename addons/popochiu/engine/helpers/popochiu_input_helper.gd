# @popochiu-docs-ignore-class
@tool
class_name PopochiuInputHelper
extends RefCounted
## Checks pointer input events and exposes Popochiu's deprecated input aliases.
##
## Holds stateless input predicates only; logging and singleton access live in their own classes.


#region Public #####################################################################################
## Checks if [param event] is a mouse click event.
##
## On touchscreens a tap reaches the game as a mouse event: Godot emulates mouse events from touch
## when [code]input_devices/pointing/emulate_mouse_from_touch[/code] is enabled (the default), and
## most desktop OSes map touchscreen input to the mouse as well. Consuming raw
## [InputEventScreenTouch] events on top of those would fire every click handler twice.
static func is_click(event: InputEvent) -> bool:
	return event is InputEventMouseButton


## @deprecated Available in 2.2 - Will be removed in 2.3. Use [method is_click] instead.
## Checks if [param event] is a mouse click event.
static func is_click_or_touch(event: InputEvent) -> bool:
	PopochiuLogHelper.warn_deprecated("is_click_or_touch", "is_click")
	return is_click(event)


## Checks if [param event] is an [InputEventMouseButton] with
## [member InputEventMouseButton.double_click] as [code]true[/code].
static func is_double_click(event: InputEvent) -> bool:
	return event is InputEventMouseButton and event.double_click


## @deprecated Available in 2.2 - Will be removed in 2.3. Use [method is_double_click] instead.
## Checks if [param event] is a double click event.
static func is_double_click_or_double_tap(event: InputEvent) -> bool:
	PopochiuLogHelper.warn_deprecated("is_double_click_or_double_tap", "is_double_click")
	return is_double_click(event)


## Checks if [param event] is an [InputEventMouseButton] event and if it is pressed.
static func is_click_pressed(event: InputEvent) -> bool:
	return is_click(event) and event.pressed


## @deprecated Available in 2.2 - Will be removed in 2.3. Use [method is_click_pressed] instead.
## Checks if [param event] is a pressed mouse click event.
static func is_click_or_touch_pressed(event: InputEvent) -> bool:
	PopochiuLogHelper.warn_deprecated("is_click_or_touch_pressed", "is_click_pressed")
	return is_click_pressed(event)


## Returns the button index of [param event] when it is an [InputEventMouseButton] event, which is
## [member InputEventMouseButton.button_index]. Returns [code]0[/code] if the event isn't pressed
## or is not an [InputEventMouseButton].
static func get_click_button_index(event: InputEvent) -> int:
	var index := 0

	if is_click_pressed(event):
		index = event.button_index

	return index


## @deprecated Available in 2.2 - Will be removed in 2.3. Use [method get_click_button_index]
## instead.
## Returns the button index of a pressed mouse click event.
static func get_click_or_touch_index(event: InputEvent) -> int:
	PopochiuLogHelper.warn_deprecated(
		"get_click_or_touch_index", "get_click_button_index"
	)
	return get_click_button_index(event)


#endregion
