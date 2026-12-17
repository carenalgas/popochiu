# @popochiu-docs-ignore-class
class_name PopochiuHotspotBeacons
extends CanvasLayer
## Renders the hotspot beacon overlay and the beacons of every clickable in the current room.
##
## It sits in its own [CanvasLayer] above the room and below the GUI, so the overlay can dim the
## room while beacons stay on top of it. Access it through
## [method PopochiuIGraphicInterface.show_hotspot_beacons] (or
## [code]G.show_hotspot_beacons()[/code]) instead of calling it directly.

## Layer between the room (0) and the GUI (10), so the overlay sits above the room and the
## beacons sit above the overlay without covering the GUI.
const LAYER := 5
## Built-in variant used when no other variant applies.
const DEFAULT_VARIANT := "default"
## Built-in variant for exits. Objects can select it with their `hotspot_beacon_variant`.
const EXIT_VARIANT := "exit"
## Built-in animation used for retro/low-resolution GUIs when no catalog match exists.
const DEFAULT_RETRO_FRAMES := preload(
	"res://addons/popochiu/engine/objects/gui/resources/hotspot_beacons/"
	+ "hotspot_beacon_default_retro.tres"
)
## Built-in animation used for high-resolution GUIs when no catalog match exists.
const DEFAULT_HIGH_RES_FRAMES := preload(
	"res://addons/popochiu/engine/objects/gui/resources/hotspot_beacons/"
	+ "hotspot_beacon_default_high_res.tres"
)
## Built-in exit animation for retro/low-resolution GUIs.
const EXIT_RETRO_FRAMES := preload(
	"res://addons/popochiu/engine/objects/gui/resources/hotspot_beacons/"
	+ "hotspot_beacon_exit_retro.tres"
)
## Built-in exit animation for high-resolution GUIs.
const EXIT_HIGH_RES_FRAMES := preload(
	"res://addons/popochiu/engine/objects/gui/resources/hotspot_beacons/"
	+ "hotspot_beacon_exit_high_res.tres"
)

var _overlay: ColorRect
var _beacons: Array[PopochiuHotspotBeacon] = []
var _catalog: Dictionary = {}
var _builtin_frames: Dictionary = {}
var _warned_variants := {}


#region Godot ######################################################################################
func _init() -> void:
	layer = LAYER
	set_process(false)


func _ready() -> void:
	_overlay = ColorRect.new()
	_overlay.name = "Overlay"
	_overlay.color = PopochiuUtils.e.settings.hotspot_beacons_overlay_color
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.hide()
	add_child(_overlay)
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Beacons must never stay on screen when the game blocks play (room changes, cutscenes,
	# dialogs, system text, loading a game...) or hides the GUI.
	PopochiuUtils.g.blocked.connect(_on_gui_blocked)
	PopochiuUtils.g.hidden.connect(_on_gui_blocked)
	PopochiuUtils.e.game_load_started.connect(_on_game_loaded_or_started)


func _process(_delta: float) -> void:
	_update_beacons()


#endregion

#region Public #####################################################################################
## Creates and shows the beacons of every clickable in the current room.
func show_hotspot_beacons() -> void:
	_clear_beacons()
	_catalog = _get_gui_catalog()
	_builtin_frames = _pick_builtin_frames()

	var current_room := PopochiuUtils.r.current
	if not is_instance_valid(current_room):
		return

	for node in get_tree().get_nodes_in_group("PopochiuClickable"):
		var clickable := node as PopochiuClickable
		if clickable == null or not current_room.is_ancestor_of(clickable):
			continue

		var beacon_data := _resolve_beacon(clickable)
		var source := beacon_data.get("source") as AnimatedSprite2D
		var frames := beacon_data.get("frames") as SpriteFrames

		var beacon := PopochiuHotspotBeacon.new()
		add_child(beacon)
		beacon.setup(clickable, source, frames)
		_beacons.append(beacon)

	_overlay.color = PopochiuUtils.e.settings.hotspot_beacons_overlay_color
	_overlay.show()
	_update_beacons()
	set_process(true)


## Hides the beacons and frees their runtime nodes.
func hide_hotspot_beacons() -> void:
	_clear_beacons()
	_catalog.clear()

	if is_instance_valid(_overlay):
		_overlay.hide()

	set_process(false)


#endregion

#region Private ####################################################################################
func _resolve_beacon(clickable: PopochiuClickable) -> Dictionary:
	for candidate: String in [
		clickable.hotspot_beacon_variant,
		_get_type_variant(clickable),
		PopochiuUtils.e.settings.hotspot_beacons_default_variant,
	]:
		if candidate.is_empty():
			continue

		if _catalog.has(candidate):
			return { source = _catalog[candidate] as AnimatedSprite2D }

		_warn_missing_variant(candidate)

		# Built-in variants stay available even when the GUI has no catalog.
		if _builtin_frames.has(candidate):
			return { frames = _builtin_frames[candidate] as SpriteFrames }

	return { frames = _builtin_frames[DEFAULT_VARIANT] as SpriteFrames }


func _get_type_variant(clickable: PopochiuClickable) -> String:
	var settings := PopochiuUtils.e.settings

	if clickable is PopochiuCharacter:
		return settings.hotspot_beacons_character_variant
	if clickable is PopochiuProp:
		return settings.hotspot_beacons_prop_variant
	if clickable is PopochiuHotspot:
		return settings.hotspot_beacons_hotspot_variant

	return ""


func _get_gui_catalog() -> Dictionary:
	var gui := PopochiuUtils.g.gui
	if not is_instance_valid(gui):
		return {}

	return gui.get_hotspot_beacon_catalog()


func _pick_builtin_frames() -> Dictionary:
	var high_res := _uses_high_res_style()

	return {
		DEFAULT_VARIANT: DEFAULT_HIGH_RES_FRAMES if high_res else DEFAULT_RETRO_FRAMES,
		EXIT_VARIANT: EXIT_HIGH_RES_FRAMES if high_res else EXIT_RETRO_FRAMES,
	}


func _uses_high_res_style() -> bool:
	match PopochiuUtils.e.settings.hotspot_beacons_default_style:
		PopochiuConfig.HotspotBeaconDefaultStyle.RETRO:
			return false
		PopochiuConfig.HotspotBeaconDefaultStyle.HIGH_RES:
			return true

	# Auto: pick the art style that matches the active GUI template.
	var template := str(PopochiuResources.get_data_value("ui", "template", "")).to_lower()
	template = template.replace("_", "").replace(" ", "").replace("-", "")

	return template.contains("highres")


func _update_beacons() -> void:
	var canvas_transform := get_viewport().get_canvas_transform()

	for beacon in _beacons:
		beacon.update_beacon(canvas_transform)


func _clear_beacons() -> void:
	for beacon in _beacons:
		if is_instance_valid(beacon):
			beacon.hide()
			beacon.queue_free()

	_beacons.clear()


func _warn_missing_variant(variant_name: String) -> void:
	if _warned_variants.has(variant_name):
		return

	_warned_variants[variant_name] = true
	PopochiuUtils.print_warning(
		"Hotspot beacon variant '%s' was not found in the GUI catalog." % variant_name
	)


func _on_gui_blocked() -> void:
	PopochiuUtils.g.hide_hotspot_beacons()


func _on_game_loaded_or_started() -> void:
	PopochiuUtils.g.hide_hotspot_beacons()


#endregion
