@tool
class_name PopochiuData
extends RefCounted
## Reads and writes the project's [code]popochiu_data.cfg[/code] and exposes project data paths.
##
## Shared by editor and runtime code. Holds no runtime state and owns no project scaffolding.

const DATA = "res://game//popochiu_data.cfg"

const GAME_PATH = "res://game/"
const ROOMS_PATH = GAME_PATH + "rooms/"
const CHARACTERS_PATH = GAME_PATH + "characters/"
const INVENTORY_ITEMS_PATH = GAME_PATH + "inventory_items/"
const DIALOGS_PATH = GAME_PATH + "dialogs/"
const GUI_GAME_FOLDER = GAME_PATH + "gui/"
const GUI_GAME_SCENE = GUI_GAME_FOLDER + "gui.tscn"
const GUI_COMMANDS = GUI_GAME_FOLDER + "gui_commands.gd"
const TRANSITION_LAYER_PATH = GAME_PATH + "transition_layer/"
const TRANSITION_LAYER_MASKS = TRANSITION_LAYER_PATH + "textures/"
const TRANSITION_LAYER_SCENE = TRANSITION_LAYER_PATH + "transition_layer.tscn"
const TRANSITION_LAYER_SCRIPT = TRANSITION_LAYER_PATH + "transition_layer.gd"
const TRANSITION_LAYER_CUSTOM_ANIMLIB = "User"

const POPOCHIU_SCENE = "res://addons/popochiu/engine/popochiu.tscn"
const AUDIO_MANAGER = "res://addons/popochiu/engine/audio_manager/audio_manager.tscn"
const RETRO_RESOLUTION = Vector2(356.0, 200.0)
const TL_ADDON_FOLDER = "res://addons/popochiu/engine/objects/transition_layer/"
const TL_BASE_SCENE = TL_ADDON_FOLDER + "popochiu_transition_layer.tscn"
const GUI_ADDON_FOLDER = "res://addons/popochiu/engine/objects/gui/"
const GUI_TEMPLATES_FOLDER = GUI_ADDON_FOLDER + "templates/"
const GUI_SCRIPT_TEMPLATES_FOLDER = "res://addons/popochiu/engine/templates/gui/"
const GUI_CUSTOM = "custom"
const GUI_CUSTOM_SCENE = GUI_ADDON_FOLDER + "popochiu_gui.tscn"
const GUI_CUSTOM_TEMPLATE = GUI_SCRIPT_TEMPLATES_FOLDER + "custom_commands_template.gd"


#region Public #####################################################################################
static func get_data_cfg() -> ConfigFile:
	var config := ConfigFile.new()
	var err: int = config.load(DATA)

	if err == OK:
		return config

	push_error("Popochiu: Couldn't load popochiu_data.cfg")
	return null


static func set_data_value(section: String, key: String, value) -> int:
	var config := get_data_cfg()

	config.set_value(section, key, value)
	return config.save(DATA)


static func has_data_value(section: String, key: String) -> bool:
	return get_data_cfg().has_section_key(section, key)


static func get_data_value(section: String, key: String, default):
	var config := get_data_cfg()

	if not config:
		return default

	if not config.has_section(section):
		return default

	return config.get_value(section, key, default)


## Returns the scene path of the project object identified by [param key] in [param section].
## Legacy descriptors (`.tres`) are resolved to their sibling scene without loading the resource.
static func get_object_scene_path(section: String, key: String) -> String:
	return _resolve_object_scene_path(get_data_value(section, key, ""))


static func erase_data_value(section: String, key: String) -> void:
	var config := get_data_cfg()

	if config.has_section_key(section, key):
		config.erase_section_key(section, key)
		config.save(DATA)
	else:
		push_error("Popochiu: Can't delete %s key from %s section" % [key, section])


static func get_section(section: String) -> Array:
	var config := get_data_cfg()
	var resource_paths := []

	if config.has_section(section):
		for key in config.get_section_keys(section):
			resource_paths.append(config.get_value(section, key))

	return resource_paths


static func get_section_keys(section: String) -> Array:
	var keys := []
	var config := get_data_cfg()

	if config.has_section(section):
		keys = config.get_section_keys(section)

	return keys


#endregion

#region Private ####################################################################################
# Returns the scene path for [param path], which may be a legacy `.tres` descriptor.
# Descriptors used the same base name as their scene, so the sibling `.tscn` is authoritative.
static func _resolve_object_scene_path(path: String) -> String:
	if path.is_empty() or path.get_extension() != "tres":
		return path

	return path.get_basename() + ".tscn"


#endregion
