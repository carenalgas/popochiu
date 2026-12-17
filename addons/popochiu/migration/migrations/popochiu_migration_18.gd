@tool
class_name PopochiuMigration18
extends PopochiuMigration

const VERSION = 18
const DESCRIPTION = "Add hotspot beacons to the GUI and the input map"
const STEPS = [
	"Add default and exit hotspot beacon variants to the GUI scene",
	"Add popochiu-show-hotspot-beacons input action",
]

const GUI_SCENE_PATH := "res://game/gui/gui.tscn"
const BEACONS_CONTAINER_NAME := "HotspotBeacons"
const SHOW_BEACONS_ACTION := "popochiu-show-hotspot-beacons"
const DEFAULT_VARIANT := "default"
const EXIT_VARIANT := "exit"
const BEACONS_RESOURCES_FOLDER := (
	"res://addons/popochiu/engine/objects/gui/resources/hotspot_beacons/"
)


#region Virtual ####################################################################################
func _is_migration_needed() -> bool:
	return _gui_needs_beacons_catalog() or not ProjectSettings.has_setting(
		"input/" + SHOW_BEACONS_ACTION
	)


func _do_migration() -> bool:
	return await PopochiuMigrationHelper.execute_migration_steps(
		self,
		[
			_add_hotspot_beacons_catalog,
			_ensure_show_hotspot_beacons_input_action,
		]
	)


#endregion

#region Private ####################################################################################
func _gui_needs_beacons_catalog() -> bool:
	if not FileAccess.file_exists(GUI_SCENE_PATH):
		return false

	var packed_scene := ResourceLoader.load(
		GUI_SCENE_PATH, "", ResourceLoader.CACHE_MODE_IGNORE
	) as PackedScene

	if packed_scene == null:
		return false

	var scene := packed_scene.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	if scene == null:
		return false

	var needs_catalog := scene is Control and scene.get_node_or_null(BEACONS_CONTAINER_NAME) == null
	scene.free()
	return needs_catalog


func _add_hotspot_beacons_catalog() -> Completion:
	if not _gui_needs_beacons_catalog():
		PopochiuUtils.print_normal(
			"Migration %d: HotspotBeacons node is already present or GUI is custom." % VERSION
		)
		return Completion.IGNORED

	var packed_scene := ResourceLoader.load(
		GUI_SCENE_PATH, "", ResourceLoader.CACHE_MODE_IGNORE
	) as PackedScene
	var scene := packed_scene.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)

	var container := Node2D.new()
	container.name = BEACONS_CONTAINER_NAME
	container.visible = false
	scene.add_child(container)
	container.owner = scene

	for variant_name: String in [DEFAULT_VARIANT, EXIT_VARIANT]:
		var variant := AnimatedSprite2D.new()
		variant.name = variant_name
		variant.sprite_frames = load(_get_builtin_frames_path(variant_name))
		container.add_child(variant)
		variant.owner = scene

	var err := PopochiuEditorHelper.pack_scene(scene, GUI_SCENE_PATH)
	scene.free()

	if err != OK:
		PopochiuUtils.print_error(
			"Migration %d: Couldn't add HotspotBeacons catalog to %s" % [VERSION, GUI_SCENE_PATH]
		)
		return Completion.FAILED

	PopochiuUtils.print_normal(
		"Migration %d: Added HotspotBeacons catalog to %s" % [VERSION, GUI_SCENE_PATH]
	)
	return Completion.DONE


func _get_builtin_frames_path(variant_name: String) -> String:
	var template := str(PopochiuResources.get_data_value("ui", "template", "")).to_lower()
	template = template.replace("_", "").replace(" ", "").replace("-", "")
	var style := "high_res" if template.contains("highres") else "retro"

	return BEACONS_RESOURCES_FOLDER + "hotspot_beacon_%s_%s.tres" % [variant_name, style]


func _ensure_show_hotspot_beacons_input_action() -> Completion:
	var setting_name := "input/" + SHOW_BEACONS_ACTION
	if ProjectSettings.has_setting(setting_name):
		return Completion.IGNORED

	var event := InputEventKey.new()
	event.keycode = KEY_SPACE

	ProjectSettings.set_setting(
		setting_name,
		{
			deadzone = 0.5,
			events = [event],
		}
	)
	ProjectSettings.save()

	PopochiuUtils.print_normal(
		"Migration %d: Added the %s input action (Space)." % [VERSION, SHOW_BEACONS_ACTION]
	)
	return Completion.DONE


#endregion
