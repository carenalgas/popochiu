class_name PopochiuResources
extends RefCounted
# Compatibility facade for project scaffolding, data access and custom-state helpers.
# Prefer PopochiuProject, PopochiuData and PopochiuObjectState directly; this class is kept for
# one release before it is deprecated.

const Types = PopochiuProject.Types
const CursorType = PopochiuProject.CursorType
const AudioTypes = PopochiuProject.AudioTypes

# PLUGIN -------------------------------------------------------------------------------------------
const MAIN_DOCK_PATH = PopochiuProject.MAIN_DOCK_PATH
const MAIN_TYPES = PopochiuProject.MAIN_TYPES
const ROOM_TYPES = PopochiuProject.ROOM_TYPES
const DOCUMENTATION = PopochiuProject.DOCUMENTATION
const CFG = PopochiuProject.CFG
const RETRO_RESOLUTION = PopochiuData.RETRO_RESOLUTION
const GUI_ADDON_FOLDER = PopochiuData.GUI_ADDON_FOLDER
const GUI_TEMPLATES_FOLDER = PopochiuData.GUI_TEMPLATES_FOLDER
const GUI_SCRIPT_TEMPLATES_FOLDER = PopochiuData.GUI_SCRIPT_TEMPLATES_FOLDER
const TL_BASE_SCENE = PopochiuData.TL_BASE_SCENE
# SINGLETONS ---------------------------------------------------------------------------------------
const GLOBALS_SNGL = PopochiuProject.GLOBALS_SNGL
const UTILS_SNGL = "res://addons/popochiu/engine/services/popochiu_engine_services.gd"
const CURSOR_SNGL = PopochiuProject.CURSOR_SNGL
const POPOCHIU_SNGL = PopochiuProject.POPOCHIU_SNGL
const IROOM = PopochiuProject.IROOM
const ICHARACTER = PopochiuProject.ICHARACTER
const IINVENTORY = PopochiuProject.IINVENTORY
const IDIALOG = PopochiuProject.IDIALOG
const IGRAPHIC_INTERFACE_SNGL = PopochiuProject.IGRAPHIC_INTERFACE_SNGL
const ITRANSITION_LAYER_SNGL = PopochiuProject.ITRANSITION_LAYER_SNGL
const IAUDIO = PopochiuProject.IAUDIO
const R_SNGL = PopochiuProject.R_SNGL
const C_SNGL = PopochiuProject.C_SNGL
const I_SNGL = PopochiuProject.I_SNGL
const D_SNGL = PopochiuProject.D_SNGL
const A_SNGL = PopochiuProject.A_SNGL
const G_SNGL = PopochiuProject.G_SNGL
# FIRST INSTALL ------------------------------------------------------------------------------------
const GI = PopochiuProject.GI
const TL = PopochiuProject.TL

# ENGINE -------------------------------------------------------------------------------------------
const POPOCHIU_SCENE = PopochiuData.POPOCHIU_SCENE
const AUDIO_MANAGER = PopochiuData.AUDIO_MANAGER
const CURSOR_TYPE = PopochiuProject.CURSOR_TYPE
const TL_PLAY_MODE = PopochiuProjectSettings.TransitionMode
const DATA = PopochiuData.DATA
const ROOM_CHILDREN = ["props", "hotspots", "walkable_areas", "regions"]
const VALID_TYPES = PopochiuObjectState.VALID_TYPES
const PROPS_IGNORE = PopochiuObjectState.PROPS_IGNORE
const HOTSPOTS_IGNORE = PopochiuObjectState.HOTSPOTS_IGNORE
const WALKABLE_AREAS_IGNORE = PopochiuObjectState.WALKABLE_AREAS_IGNORE
const REGIONS_IGNORE = PopochiuObjectState.REGIONS_IGNORE
const SNGL_TEMPLATE = PopochiuProject.SNGL_TEMPLATE
const SNGL_SETUP = PopochiuProject.SNGL_SETUP
const A_TEMPLATE = PopochiuProject.A_TEMPLATE
const AUDIO_CUE_SOUND = PopochiuProject.AUDIO_CUE_SOUND
const AUDIO_CUE_MUSIC = PopochiuProject.AUDIO_CUE_MUSIC
const VAR_AUDIO_CUE_SOUND = PopochiuProject.VAR_AUDIO_CUE_SOUND
const VAR_AUDIO_CUE_MUSIC = PopochiuProject.VAR_AUDIO_CUE_MUSIC
# GODOT PROJECT SETTINGS ---------------------------------------------------------------------------
const DISPLAY_WIDTH = PopochiuProjectSettings.DISPLAY_WIDTH
const DISPLAY_HEIGHT = PopochiuProjectSettings.DISPLAY_HEIGHT
const MAIN_SCENE = PopochiuProjectSettings.MAIN_SCENE
const TEST_WIDTH = PopochiuProjectSettings.TEST_WIDTH
const TEST_HEIGHT = PopochiuProjectSettings.TEST_HEIGHT
const STRETCH_MODE = PopochiuProjectSettings.STRETCH_MODE
const STRETCH_ASPECT = PopochiuProjectSettings.STRETCH_ASPECT
const DEFAULT_TEXTURE_FILTER = PopochiuProjectSettings.DEFAULT_TEXTURE_FILTER
const DEFAULT_TEXTURE_FILTER_NEAREST = PopochiuProjectSettings.DEFAULT_TEXTURE_FILTER_NEAREST
const DEFAULT_TEXTURE_FILTER_LINEAR = PopochiuProjectSettings.DEFAULT_TEXTURE_FILTER_LINEAR
# GUI TEMPLATES ------------------------------------------------------------------------------------
const GUI_CUSTOM = PopochiuData.GUI_CUSTOM
const GUI_CUSTOM_SCENE = PopochiuData.GUI_CUSTOM_SCENE
const GUI_CUSTOM_TEMPLATE = PopochiuData.GUI_CUSTOM_TEMPLATE
# GAME ---------------------------------------------------------------------------------------------
const GAME_PATH = PopochiuData.GAME_PATH
const ROOMS_PATH = PopochiuData.ROOMS_PATH
const CHARACTERS_PATH = PopochiuData.CHARACTERS_PATH
const INVENTORY_ITEMS_PATH = PopochiuData.INVENTORY_ITEMS_PATH
const DIALOGS_PATH = PopochiuData.DIALOGS_PATH
const GUI_GAME_FOLDER = PopochiuData.GUI_GAME_FOLDER
const GUI_GAME_SCENE = PopochiuData.GUI_GAME_SCENE
const GUI_COMMANDS = PopochiuData.GUI_COMMANDS
const TRANSITION_LAYER_PATH = PopochiuData.TRANSITION_LAYER_PATH
const TRANSITION_LAYER_MASKS = PopochiuData.TRANSITION_LAYER_MASKS
const TRANSITION_LAYER_SCENE = PopochiuData.TRANSITION_LAYER_SCENE
const TRANSITION_LAYER_SCRIPT = PopochiuData.TRANSITION_LAYER_SCRIPT
const TRANSITION_LAYER_CUSTOM_ANIMLIB = PopochiuData.TRANSITION_LAYER_CUSTOM_ANIMLIB


#region Public #####################################################################################
static func get_valid_identifier(text: String) -> String:
	return PopochiuEditorServices.project.get_valid_identifier(text)


static func init_file_structure() -> bool:
	return PopochiuEditorServices.project.init_file_structure()


static func create_auto_loads() -> void:
	PopochiuEditorServices.project.create_auto_loads()


static func update_autoloads(save := false) -> void:
	PopochiuEditorServices.project.update_autoloads(save)


static func remove_autoload_obj(id: String, script_name: String) -> void:
	PopochiuEditorServices.project.remove_autoload_obj(id, script_name)


static func remove_audio_autoload(type: String, var_name: String, path: String) -> void:
	PopochiuEditorServices.project.remove_audio_autoload(type, var_name, path)


static func get_data_cfg() -> ConfigFile:
	return PopochiuData.get_data_cfg()


static func set_data_value(section: String, key: String, value) -> int:
	return PopochiuData.set_data_value(section, key, value)


static func has_data_value(section: String, key: String) -> bool:
	return PopochiuData.has_data_value(section, key)


static func get_data_value(section: String, key: String, default):
	return PopochiuData.get_data_value(section, key, default)


static func get_object_scene_path(section: String, key: String) -> String:
	return PopochiuData.get_object_scene_path(section, key)


static func erase_data_value(section: String, key: String) -> void:
	PopochiuData.erase_data_value(section, key)


static func get_section(section: String) -> Array:
	return PopochiuData.get_section(section)


static func store_properties(
	target: Dictionary, source: Object, ignore_too := []
) -> void:
	PopochiuObjectState.store_properties(target, source, ignore_too)


static func store_custom_properties(target: Dictionary, source: Object) -> void:
	PopochiuObjectState.store_custom_properties(target, source)


static func restore_custom_properties(target: Object, state: Variant) -> void:
	PopochiuObjectState.restore_custom_properties(target, state)


static func state_to_dictionary(state: Variant) -> Dictionary:
	return PopochiuObjectState.state_to_dictionary(state)


static func copy_popochiu_object_properties(target, source: Object, ignore_too := []) -> void:
	PopochiuObjectState.copy_popochiu_object_properties(target, source, ignore_too)


static func has_property(source: Object, property: String) -> bool:
	return PopochiuObjectState.has_property(source, property)


static func get_section_keys(section: String) -> Array:
	return PopochiuData.get_section_keys(section)


static func get_plugin_cfg() -> ConfigFile:
	return PopochiuEditorServices.project.get_plugin_cfg()


static func get_version() -> String:
	return PopochiuEditorServices.project.get_version()


static func is_setup_done() -> bool:
	return PopochiuEditorServices.project.is_setup_done()


static func is_gui_set() -> bool:
	return PopochiuEditorServices.project.is_gui_set()


#endregion
