@tool
class_name PopochiuProject
extends RefCounted
# Owns editor-only project scaffolding: folders, autoload scripts, setup state and templates.
# Editor-only; does not read or write popochiu_data.cfg or serialize object state.

enum Types {
	ROOM,
	CHARACTER,
	INVENTORY_ITEM,
	DIALOG,
	# Room object types
	PROP,
	HOTSPOT,
	REGION,
	MARKER,
	WALKABLE_AREA
}
enum CursorType {
	NONE,
	ACTIVE,
	DOWN,
	IDLE,
	LEFT,
	LOOK,
	RIGHT,
	SEARCH,
	TALK,
	UP,
	USE,
	WAIT,
}
enum AudioTypes {
	NONE = -1,
	MUSIC,
	SOUND_EFFECT,
	VOICE,
	UI
}

const MAIN_DOCK_PATH = "res://addons/popochiu/editor/main_dock/popochiu_dock.tscn"
const MAIN_TYPES = [
	Types.ROOM, Types.CHARACTER, Types.INVENTORY_ITEM, Types.DIALOG
]
const ROOM_TYPES = [Types.PROP, Types.HOTSPOT, Types.REGION, Types.MARKER, Types.WALKABLE_AREA]
const DOCUMENTATION = "https://carenalgas.github.io/popochiu/"
const CFG = "res://addons/popochiu/plugin.cfg"

# SINGLETONS ---------------------------------------------------------------------------------------
const GLOBALS_SNGL = "res://game/popochiu_globals.gd"
const CURSOR_SNGL = "res://addons/popochiu/engine/cursor/cursor.tscn"
const POPOCHIU_SNGL = "res://addons/popochiu/engine/popochiu.tscn"
const IROOM = "res://addons/popochiu/engine/interfaces/i_room.gd"
const ICHARACTER = "res://addons/popochiu/engine/interfaces/i_character.gd"
const IINVENTORY = "res://addons/popochiu/engine/interfaces/i_inventory.gd"
const IDIALOG = "res://addons/popochiu/engine/interfaces/i_dialog.gd"
const IGRAPHIC_INTERFACE_SNGL = "res://addons/popochiu/engine/interfaces/i_graphic_interface.gd"
const ITRANSITION_LAYER_SNGL = "res://addons/popochiu/engine/interfaces/i_transition_layer.gd"
const IAUDIO = "res://addons/popochiu/engine/interfaces/i_audio.gd"
const R_SNGL = "res://game/autoloads/r.gd"
const C_SNGL = "res://game/autoloads/c.gd"
const I_SNGL = "res://game/autoloads/i.gd"
const D_SNGL = "res://game/autoloads/d.gd"
const A_SNGL = "res://game/autoloads/a.gd"
const G_SNGL = "res://game/autoloads/g.gd"
# FIRST INSTALL ------------------------------------------------------------------------------------
const GI = 0
const TL = 1

const CURSOR_TYPE = \
preload("res://addons/popochiu/engine/cursor/cursor.gd").Type
const SNGL_TEMPLATE = "@tool\n" +\
"extends \"%s\"\n\n" +\
"# classes ----\n" +\
"# ---- classes\n" +\
"\n" +\
"# nodes ----\n" +\
"# ---- nodes\n" +\
"\n" +\
"# functions ----\n" +\
"# ---- functions\n" +\
"\n"
const SNGL_SETUP = {
	R_SNGL : {
		interface = IROOM,
		section = "rooms",
		"class" = "res://game/rooms/%s/room_%s.gd",
		"const" = "const PR%s := preload(\"%s\")\n",
		node = "var %s: PR%s : get = get_%s\n",
		"func" = "func get_%s() -> PR%s: return get_runtime_room(\"%s\")\n",
		prefix = "R",
	},
	C_SNGL : {
		interface = ICHARACTER,
		section = "characters",
		"class" = "res://game/characters/%s/character_%s.gd",
		"const" = "const PC%s := preload(\"%s\")\n",
		node = "var %s: PC%s : get = get_%s\n",
		"func" = "func get_%s() -> PC%s: return get_runtime_character(\"%s\")\n",
		prefix = "C",
	},
	I_SNGL : {
		interface = IINVENTORY,
		section = "inventory_items",
		"class" = "res://game/inventory_items/%s/inventory_item_%s.gd",
		"const" = "const PII%s := preload(\"%s\")\n",
		node = "var %s: PII%s : get = get_%s\n",
		"func" = "func get_%s() -> PII%s: return get_item_instance(\"%s\")\n",
		prefix = "I",
	},
	D_SNGL : {
		interface = IDIALOG,
		section = "dialogs",
		"class" = "res://game/dialogs/%s/dialog_%s.gd",
		"const" = "const PD%s := preload(\"%s\")\n",
		node = "var %s: PD%s : get = get_%s\n",
		"func" = "func get_%s() -> PD%s: return get_instance(\"%s\")\n",
		prefix = "D",
	}
}
const A_TEMPLATE = "@tool\n" +\
"extends \"%s\"\n\n" +\
"# cues ----\n" +\
"# ---- cues\n" +\
"\n"
const AUDIO_CUE_SOUND =\
"res://addons/popochiu/engine/audio_manager/audio_cue_sound.gd"
const AUDIO_CUE_MUSIC =\
"res://addons/popochiu/engine/audio_manager/audio_cue_music.gd"
const VAR_AUDIO_CUE_SOUND = "var %s: AudioCueSound = load(\"%s\")\n"
const VAR_AUDIO_CUE_MUSIC = "var %s: AudioCueMusic = load(\"%s\")\n"


#region Public #####################################################################################
## Converts the given text into a string that can be used as a GDScript identifier: everything
## that is not a letter, a digit or an underscore becomes an underscore, and a leading digit
## gets an underscore in front of it. Used when generating the autoload scripts whose variables
## derive from names the developers may type freely.
static func get_valid_identifier(text: String) -> String:
	var regex := RegEx.new()
	regex.compile("[^a-z0-9_]")
	var sanitized: String = regex.sub(text.to_lower(), "_", true)

	if not sanitized.is_empty() and sanitized[0].is_valid_int():
		sanitized = sanitized.insert(0, "_")

	return sanitized


# Verify if the folders (where Popochiu's objects will be) exists
static func init_file_structure() -> bool:
	var is_first_install := !DirAccess.dir_exists_absolute(PopochiuData.GAME_PATH)

	# Create the folders that does not exist
	for d in _get_directories().values():
		if not DirAccess.dir_exists_absolute(d):
			DirAccess.make_dir_recursive_absolute(d)

	# Copy the transition layer scene
	if is_first_install:
		var obj = load(PopochiuData.TL_BASE_SCENE) as PackedScene

		if ResourceSaver.save(obj, PopochiuData.TRANSITION_LAYER_SCENE) != OK:
			PopochiuLogHelper.print_error("Couldn't copy the transition layer.")

		if not FileAccess.file_exists(PopochiuData.TRANSITION_LAYER_SCRIPT):
			var tl_file = FileAccess.open(
				PopochiuData.TRANSITION_LAYER_SCRIPT, FileAccess.WRITE
			)
			tl_file.store_string("@tool\nextends PopochiuTransitionLayer")
			tl_file.close()

		# Assign the transition layer script
		obj = (
			load(PopochiuData.TRANSITION_LAYER_SCENE) as PackedScene
		).instantiate()
		obj.set_script(load(PopochiuData.TRANSITION_LAYER_SCRIPT))

		# Add the User animation library if it doesn't exist
		var animation_player = obj.get_node("AnimationPlayer")
		if animation_player and not animation_player.has_animation_library(
			PopochiuData.TRANSITION_LAYER_CUSTOM_ANIMLIB
		):
			animation_player.add_animation_library(
				PopochiuData.TRANSITION_LAYER_CUSTOM_ANIMLIB, AnimationLibrary.new()
			)

		var packed_scene := PackedScene.new()
		packed_scene.pack(obj)

		if ResourceSaver.save(packed_scene, PopochiuData.TRANSITION_LAYER_SCENE) != OK:
			PopochiuLogHelper.print_error(
				"Couldn't assign the transition layer script."
			)


	# ---- Create config files ---------------------------------------------------------------------
	# Create .cfg file
	if not FileAccess.file_exists(PopochiuData.DATA):
		_create_empty_file(PopochiuData.DATA)

	# Create Globals file
	if not FileAccess.file_exists(GLOBALS_SNGL):
		var globals_file = FileAccess.open(GLOBALS_SNGL, FileAccess.WRITE)
		globals_file.store_string("extends Node")
		globals_file.close()

	# ---- Create autoload files -------------------------------------------------------------------
	create_auto_loads()

	return is_first_install


static func create_auto_loads() -> void:
	for key: String in SNGL_SETUP:
		if not FileAccess.file_exists(key):
			var file := FileAccess.open(key, FileAccess.WRITE)
			file.store_string(SNGL_TEMPLATE % SNGL_SETUP[key].interface)
			file.close()

	if not FileAccess.file_exists(A_SNGL):
		var file := FileAccess.open(A_SNGL, FileAccess.WRITE)
		file.store_string(A_TEMPLATE % IAUDIO)
		file.close()


static func update_autoloads(save := false) -> void:
	# ---- Update autoload files -------------------------------------------------------------------
	for id: String in SNGL_SETUP:
		if FileAccess.file_exists(id):
			var s: Script = load(id)
			var code := s.source_code
			var modified := false
			var sngl_setup: Dictionary = SNGL_SETUP[id]

			if not PopochiuData.get_data_cfg().has_section(sngl_setup.section):
				continue

			for key in PopochiuData.get_data_cfg().get_section_keys(sngl_setup.section):
				var var_name: String = key
				var snake_name := key.to_snake_case()

				if var_name[0].is_valid_int():
					var_name = var_name.insert(0, sngl_setup.prefix)

				if not ("var %s" % var_name) in code:
					var classes_idx := code.find("# ---- classes")
					var class_path: String = sngl_setup["class"] % [
						snake_name, snake_name
					]

					code = code.insert(
						classes_idx,
						sngl_setup["const"] % [key, class_path]
					)

					var nodes_idx := code.find("# ---- nodes")
					code = code.insert(
						nodes_idx,
						sngl_setup.node % [var_name, key, key]
					)

					var functions_idx := code.find("# ---- functions")
					code = code.insert(
						functions_idx,
						sngl_setup["func"] % [key, key, key]
					)

					modified = true

			if modified:
				s.source_code = code
				if save:
					ResourceSaver.save(s, id)

	# ---- Populate the A singleton ----------------------------------------------------------------
	if not PopochiuData.get_data_cfg().has_section("audio") or not FileAccess.file_exists(A_SNGL):
		return

	# [mx_cues, sfx_cues, vo_cues, ui_cues]
	var audio_groups := PopochiuData.get_data_cfg().get_section_keys("audio")
	var s: Script = load(A_SNGL)
	var code := s.source_code
	var modified := false

	var old_audio_cues := []

	# Add all the AudioCues as variables
	for group in audio_groups:
		for path in PopochiuData.get_data_value("audio", group, []):
			# Check if the AudioCue is of a valid type
			var audio_cue: Resource = load(path)
			var script_path: String = audio_cue.get_script().resource_path

			if not script_path in [AUDIO_CUE_MUSIC, AUDIO_CUE_SOUND]:
				# Backup the properties of the AudioCue
				var values = audio_cue.get_values()

				if group == "mx_cues":
					audio_cue.set_script(load(AUDIO_CUE_MUSIC))
				else:
					audio_cue.set_script(load(AUDIO_CUE_SOUND))

				# Restore the properties of the AudioCue
				audio_cue.set_values(values)
				old_audio_cues.append(audio_cue)

				ResourceSaver.save(audio_cue, path)

			# The variable names derive from names developers may type freely (e.g. audio
			# file names), so sanitize them or the generated script won't parse (#539)
			var var_name := get_valid_identifier(audio_cue.resource_name)

			if ("var %s" % var_name) in code:
				continue

			var cues_idx := code.find("# ---- cues")

			if group == "mx_cues":
				code = code.insert(
					cues_idx, VAR_AUDIO_CUE_MUSIC % [var_name, path]
				)
			else:
				code = code.insert(
					cues_idx, VAR_AUDIO_CUE_SOUND % [var_name, path]
				)

			modified = true

	if modified:
		s.source_code = code

		if save:
			ResourceSaver.save(s, A_SNGL)

	# Save the script changes in the AudioCues
	for cue in old_audio_cues:
		ResourceSaver.call_deferred("save", cue.resource_path, cue)


static func remove_autoload_obj(id: String, script_name: String) -> void:
	var sngl_setup: Dictionary = SNGL_SETUP[id]
	var snake_name := script_name.to_snake_case()
	var class_path: String = sngl_setup["class"] % [snake_name, snake_name]
	var s: Script = load(id)
	var code := s.source_code

	code = code.replace(sngl_setup["const"] % [script_name, class_path], "")
	code = code.replace(sngl_setup.node % [script_name, script_name, script_name], "")
	code = code.replace(sngl_setup["func"] % [script_name, script_name, script_name], "")

	s.source_code = code
	ResourceSaver.save(s, id)


static func remove_audio_autoload(type: String, var_name: String, path: String) -> void:
	var s: Script = load(A_SNGL)
	var code := s.source_code

	if type == "mx_cues":
		code = code.replace(VAR_AUDIO_CUE_MUSIC % [var_name, path], "")
	else:
		code = code.replace(VAR_AUDIO_CUE_SOUND % [var_name, path], "")

	s.source_code = code
	ResourceSaver.save(s, A_SNGL)


static func get_plugin_cfg() -> ConfigFile:
	var config := ConfigFile.new()
	var err: int = config.load(CFG)

	if err == OK:
		return config

	PopochiuLogHelper.print_error("Couldn't load plugin config.")
	return null


static func get_version() -> String:
	return get_plugin_cfg().get_value("plugin", "version")


static func is_setup_done() -> bool:
	return PopochiuData.get_data_value("setup", "done", false)


static func is_gui_set() -> bool:
	return (
		!PopochiuData.get_data_value("ui", "template", "").is_empty()
		and DirAccess.dir_exists_absolute(PopochiuData.GUI_GAME_FOLDER)
	)


#endregion

#region Private ####################################################################################
static func _create_empty_file(path):
	var file = FileAccess.open(path, FileAccess.WRITE)
	file.store_string("")
	file.close()


static func _get_directories() -> Dictionary:
	return {
		BASE = PopochiuData.GAME_PATH,
		AUTOLOADS = PopochiuData.GAME_PATH + "/autoloads/",
		ROOMS = PopochiuData.ROOMS_PATH,
		CHARACTERS = PopochiuData.CHARACTERS_PATH,
		INVENTORY_ITEMS = PopochiuData.INVENTORY_ITEMS_PATH,
		DIALOGS = PopochiuData.DIALOGS_PATH,
		TRANSITION_LAYER = PopochiuData.TRANSITION_LAYER_PATH,
		TRANSITION_LAYER_TEXTURES = PopochiuData.TRANSITION_LAYER_MASKS,
	}


#endregion
