# @popochiu-docs-ignore-class
class_name PopochiuHotspotBeaconsTrigger
extends Node
## Default hotspot beacons trigger shared by every [PopochiuGraphicInterface].
##
## Shows the beacons while the [code]popochiu-show-hotspot-beacons[/code] input action is held
## (Space by default) or while two fingers rest on the screen. The GUI inherits the trigger and
## can override the [code]_on_hotspot_beacons_trigger_pressed()[/code] and
## [code]_on_hotspot_beacons_trigger_released()[/code] hooks to change how beacons are revealed.

const SHOW_BEACONS_ACTION := "popochiu-show-hotspot-beacons"
const REQUIRED_TOUCHES := 2

var _active_touches := {}
var _is_triggered := false


#region Godot ######################################################################################
func _ready() -> void:
	PopochiuUtils.g.blocked.connect(_reset_trigger)
	PopochiuUtils.g.hidden.connect(_reset_trigger)
	PopochiuUtils.e.game_load_started.connect(_reset_trigger)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_touch(event as InputEventScreenTouch)
		return

	_handle_action(event)


#endregion

#region Private ####################################################################################
func _handle_touch(touch: InputEventScreenTouch) -> void:
	if touch.pressed:
		_active_touches[touch.index] = true
	else:
		_active_touches.erase(touch.index)

	_update_trigger_state()


func _handle_action(event: InputEvent) -> void:
	if not InputMap.has_action(SHOW_BEACONS_ACTION):
		return

	if not event.is_action(SHOW_BEACONS_ACTION):
		return

	if event.is_action_released(SHOW_BEACONS_ACTION):
		if _is_triggered:
			_set_triggered(false)
			get_viewport().set_input_as_handled()
		return

	if not event.is_action_pressed(SHOW_BEACONS_ACTION) or not _can_trigger():
		return

	_set_triggered(true)
	get_viewport().set_input_as_handled()


func _can_trigger() -> bool:
	if not PopochiuUtils.e.settings.hotspot_beacons_enabled:
		return false

	if PopochiuUtils.g.is_blocked:
		return false

	var gui := get_parent() as PopochiuGraphicInterface
	return gui != null and gui.visible


func _update_trigger_state() -> void:
	if not PopochiuUtils.g.is_blocked and _active_touches.size() >= REQUIRED_TOUCHES:
		if _can_trigger():
			_set_triggered(true)
		return

	_set_triggered(false)


func _set_triggered(value: bool) -> void:
	if _is_triggered == value:
		return

	_is_triggered = value
	var gui := get_parent() as PopochiuGraphicInterface

	if gui == null:
		return

	if value:
		gui._on_hotspot_beacons_trigger_pressed()
	else:
		gui._on_hotspot_beacons_trigger_released()


func _reset_trigger() -> void:
	_is_triggered = false
	_active_touches.clear()


#endregion
