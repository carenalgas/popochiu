@tool
class_name PopochiuConfig
extends RefCounted

enum DialogStyle {
	ABOVE_CHARACTER,
	PORTRAIT,
	CAPTION,
	#PORTRAIT_ABOVE_CHARACTER, # TODO: Create a GUI node to make this option available
	#BUBBLE_ABOVE_CHARACTER, # TODO: Create a GUI node to make this option available
}

enum HotspotBeaconDefaultStyle {
	AUTO,
	RETRO,
	HIGH_RES,
}

# Thanks to @drbloop for providing the bases of the new approach for moving the popochiu settings to
# Godot's ProjectSettings instead of using a Resource file.
# ---- GUI -----------------------------------------------------------------------------------------
const SCALE_GUI = "popochiu/gui/experimental_scale_gui"
# ---- GUI / Transition Layer ----------------------------------------------------------------------
const TL_FADE_COLOR = "popochiu/gui/transition_layer/fade_color"
const TL_DEFAULT_ROOM_TRANSITION = "popochiu/gui/transition_layer/default_room_transition"
const TL_ROOM_TRANSITION_MODE_ENTER = "popochiu/gui/transition_layer/room_transition_mode_enter"
const TL_ROOM_TRANSITION_MODE_LEAVE = "popochiu/gui/transition_layer/room_transition_mode_leave"
const TL_ROOM_TRANSITION_DURATION = "popochiu/gui/transition_layer/room_transition_duration"
const TL_DEFAULT_CUTSCENE_TRANSITION = "popochiu/gui/transition_layer/default_cutscene_transition"
const TL_CUTSCENE_TRANSITION_MODE = "popochiu/gui/transition_layer/cutscene_transition_mode"
const TL_SKIP_CUTSCENE_TIME = "popochiu/gui/transition_layer/skip_cutscene_time"
const TL_IN_FIRST_ROOM = "popochiu/gui/transition_layer/show_transition_layer_in_first_room"
# ---- GUI / Hotspot beacons -----------------------------------------------------------------------
const HOTSPOT_BEACONS_ENABLED = "popochiu/gui/hotspot_beacons/enabled"
const HOTSPOT_BEACONS_DEFAULT_VARIANT = "popochiu/gui/hotspot_beacons/default_variant"
const HOTSPOT_BEACONS_PROP_VARIANT = "popochiu/gui/hotspot_beacons/variant_prop"
const HOTSPOT_BEACONS_HOTSPOT_VARIANT = "popochiu/gui/hotspot_beacons/variant_hotspot"
const HOTSPOT_BEACONS_CHARACTER_VARIANT = "popochiu/gui/hotspot_beacons/variant_character"
const HOTSPOT_BEACONS_OVERLAY_COLOR = "popochiu/gui/hotspot_beacons/overlay_color"
const HOTSPOT_BEACONS_DEFAULT_STYLE = "popochiu/gui/hotspot_beacons/default_style"

# ---- Dialogs -------------------------------------------------------------------------------------
const TEXT_SPEED = "popochiu/dialogs/text_speed"
const AUTO_CONTINUE_TEXT = "popochiu/dialogs/auto_continue_text"
const GIBBERISH_SPOKEN_TEXT = 'popochiu/dialogs/gibberish_spoken_text'
const GIBBERISH_DIALOG_OPTIONS = 'popochiu/dialogs/gibberish_dialog_options'
const DIALOG_STYLE = "popochiu/dialogs/dialog_style"

# ---- Input ---------------------------------------------------------------------------------------
# Seconds a click waits before being accepted as a single click. It must cover the platform
# double-click window, because the OS flags a double click on the second press only: with a
# shorter delay the single click is already committed when the double event arrives, and both
# handlers run. Godot uses the OS setting on Windows and macOS (500 ms by default, user
# adjustable) and a hardcoded 400 ms on Linux, Wayland, and Web, but does not expose the value.
# Set it to 0 to accept that single and double click handlers may both run.
const DOUBLE_CLICK_DELAY = "popochiu/input/double_click_delay"

# ---- Translations --------------------------------------------------------------------------------
const TRANSLATION_EXTRA_SCAN_PATHS = "popochiu/translations/extra_scan_paths"
const TRANSLATION_EXTRA_FUNCTION_NAMES = "popochiu/translations/extra_function_names"
const TRANSLATION_EXTRA_PLURAL_FUNCTION_NAMES = "popochiu/translations/extra_plural_function_names"

# ---- Inventory -----------------------------------------------------------------------------------
const INVENTORY_LIMIT = "popochiu/inventory/inventory_limit"
const INVENTORY_ITEMS_ON_START = "popochiu/inventory/items_on_start"

# ---- Aseprite Importing --------------------------------------------------------------------------
const ASEPRITE_IMPORT_ANIMATION = "popochiu/aseprite_import/import_animation_by_default"
const ASEPRITE_PROPS_VISIBLE = "popochiu/aseprite_import/new_props_visible_by_default"
const ASEPRITE_PROPS_CLICKABLE = "popochiu/aseprite_import/new_props_clickable_by_default"
const ASEPRITE_ONLY_VISIBLE_LAYERS = "popochiu/aseprite_import/only_visible_layers"
const ASEPRITE_WIPE_OLD_ANIMATIONS = "popochiu/aseprite_import/wipe_old_animations"
const ASEPRITE_AUTOTRACE_POLYGONS = "popochiu/aseprite_import/autotrace_polygons"

# ---- Pixel game ----------------------------------------------------------------------------------
const PIXEL_ART_TEXTURES = "popochiu/pixel/pixel_art_textures"
const PIXEL_PERFECT = "popochiu/pixel/pixel_perfect"

# ---- Audio ---------------------------------------------------------------------------------------
const PREFIX_CHARACTER = "popochiu/audio/prefix_character"
const MUSIC_PREFIXES = "popochiu/audio/music_prefixes"
const SOUND_EFFECT_PREFIXES = "popochiu/audio/sound_effect_prefixes"
const VOICE_PREFIXES = "popochiu/audio/voice_prefixes"
const UI_PREFIXES = "popochiu/audio/ui_prefixes"

# ---- DEV -----------------------------------------------------------------------------------------
const DEV_USE_ADDON_TEMPLATE = "popochiu/dev/use_addon_template"

# ---- Auto Tracer ---------------------------------------------------------------------------------
# Every pixel value below the alpha threshold will be black.
const AUTOTRACE_ALPHA_THRESHOLD = "popochiu/auto_tracer/alpha_threshold"
# Controls how closely the traced outline follows pixel boundaries.
# Lower values produce more accurate but more complex polygons; higher values simplify the result.
const AUTOTRACE_APPROXIMATION = "popochiu/auto_tracer/approximation"
# Pixels to expand (positive) or contract (negative) the alpha bitmap mask before tracing.
# Operates at raster level, so values are whole pixels.
const AUTOTRACE_MASK_PADDING = "popochiu/auto_tracer/mask_padding"
# Pixels to expand (positive) or contract (negative) the traced polygon outline after tracing.
# Operates geometrically on the polygon edges via Geometry2D.offset_polygon.
const AUTOTRACE_OUTLINE_MARGIN = "popochiu/auto_tracer/outline_margin"
# When enabled, the image is scaled down by half and back before tracing.
# This blurs single-pixel protrusions and yields simpler polygon outlines.
const AUTOTRACE_NOISE_REDUCTION = "popochiu/auto_tracer/noise_reduction"
# When enabled, all traced polygon points are merged into a single convex hull polygon.
# When disabled, the first (typically largest) concave outline found is used instead.
const AUTOTRACE_CONVEX_OUTLINE = "popochiu/auto_tracer/convex_outline"

static var defaults := {
	SCALE_GUI: false,
	TL_FADE_COLOR: Color.BLACK,
	TL_SKIP_CUTSCENE_TIME: 0.2,
	TL_IN_FIRST_ROOM: false,
	HOTSPOT_BEACONS_ENABLED: true,
	HOTSPOT_BEACONS_DEFAULT_VARIANT: "default",
	HOTSPOT_BEACONS_PROP_VARIANT: "",
	HOTSPOT_BEACONS_HOTSPOT_VARIANT: "",
	HOTSPOT_BEACONS_CHARACTER_VARIANT: "",
	HOTSPOT_BEACONS_OVERLAY_COLOR: Color(0, 0, 0, 0.4),
	HOTSPOT_BEACONS_DEFAULT_STYLE: HotspotBeaconDefaultStyle.AUTO,
	TL_DEFAULT_ROOM_TRANSITION: "Fade",
	TL_ROOM_TRANSITION_MODE_ENTER: PopochiuTransitionLayer.PLAY_MODE.IN,
	TL_ROOM_TRANSITION_MODE_LEAVE: PopochiuTransitionLayer.PLAY_MODE.OUT,
	TL_ROOM_TRANSITION_DURATION: 1.0,
	TL_DEFAULT_CUTSCENE_TRANSITION: "Fade",
	TL_CUTSCENE_TRANSITION_MODE: PopochiuTransitionLayer.PLAY_MODE.IN_OUT,
	TEXT_SPEED: 0.1,
	AUTO_CONTINUE_TEXT: false,
	GIBBERISH_SPOKEN_TEXT: false,
	GIBBERISH_DIALOG_OPTIONS: false,
	DIALOG_STYLE: DialogStyle.ABOVE_CHARACTER,
	DOUBLE_CLICK_DELAY: 0.4,
	INVENTORY_LIMIT: 0,
	INVENTORY_ITEMS_ON_START: [],
	ASEPRITE_IMPORT_ANIMATION: true,
	ASEPRITE_PROPS_VISIBLE: true,
	ASEPRITE_PROPS_CLICKABLE: true,
	ASEPRITE_ONLY_VISIBLE_LAYERS: true,
	ASEPRITE_WIPE_OLD_ANIMATIONS: true,
	ASEPRITE_AUTOTRACE_POLYGONS: true,
	PIXEL_ART_TEXTURES: false,
	PIXEL_PERFECT: false,
	PREFIX_CHARACTER: "_",
	MUSIC_PREFIXES: "mx,",
	SOUND_EFFECT_PREFIXES: "sfx,",
	VOICE_PREFIXES: "vo,",
	UI_PREFIXES: "ui,",
	DEV_USE_ADDON_TEMPLATE: false,
	AUTOTRACE_ALPHA_THRESHOLD: 0.1,
	AUTOTRACE_APPROXIMATION: 1,
	AUTOTRACE_MASK_PADDING: 2,
	AUTOTRACE_OUTLINE_MARGIN: 0,
	AUTOTRACE_NOISE_REDUCTION: false,
	AUTOTRACE_CONVEX_OUTLINE: true,
	TRANSLATION_EXTRA_SCAN_PATHS: [],
	TRANSLATION_EXTRA_FUNCTION_NAMES: "",
	TRANSLATION_EXTRA_PLURAL_FUNCTION_NAMES: "",
}


#region Public #####################################################################################
static func reload_transitions() -> void:
	# Transition Layer
	var transition_hint: String = _get_transitions_hint()

	_initialize_project_setting(
		TL_DEFAULT_ROOM_TRANSITION, TYPE_STRING, PROPERTY_HINT_ENUM, transition_hint
	)
	_initialize_project_setting(
		TL_DEFAULT_CUTSCENE_TRANSITION, TYPE_STRING, PROPERTY_HINT_ENUM, transition_hint
	)


static func initialize_project_settings() -> void:
	# ---- GUI -------------------------------------------------------------------------------------
	_initialize_project_setting(SCALE_GUI, TYPE_BOOL)
	# Transition Layer
	var transition_hint: String = _get_transitions_hint()
	_initialize_project_setting(TL_FADE_COLOR, TYPE_COLOR)
	_initialize_project_setting(TL_SKIP_CUTSCENE_TIME, TYPE_FLOAT)
	_initialize_project_setting(TL_IN_FIRST_ROOM, TYPE_BOOL)
	_initialize_project_setting(
		TL_DEFAULT_ROOM_TRANSITION, TYPE_STRING, PROPERTY_HINT_ENUM, transition_hint
	)
	_initialize_project_setting(
		TL_ROOM_TRANSITION_MODE_ENTER,
		TYPE_INT,
		PROPERTY_HINT_ENUM,
		_get_enum_hint(PopochiuTransitionLayer.PLAY_MODE)
	)
	_initialize_project_setting(
		TL_ROOM_TRANSITION_MODE_LEAVE,
		TYPE_INT,
		PROPERTY_HINT_ENUM,
		_get_enum_hint(PopochiuTransitionLayer.PLAY_MODE)
	)
	_initialize_project_setting(TL_ROOM_TRANSITION_DURATION, TYPE_FLOAT)
	_initialize_project_setting(
		TL_DEFAULT_CUTSCENE_TRANSITION, TYPE_STRING, PROPERTY_HINT_ENUM, transition_hint
	)
	_initialize_project_setting(
		TL_CUTSCENE_TRANSITION_MODE,
		TYPE_INT,
		PROPERTY_HINT_ENUM,
		_get_enum_hint(PopochiuTransitionLayer.PLAY_MODE)
	)
	# Hotspot beacons
	_initialize_project_setting(HOTSPOT_BEACONS_ENABLED, TYPE_BOOL)
	_initialize_project_setting(HOTSPOT_BEACONS_DEFAULT_VARIANT, TYPE_STRING)
	_initialize_project_setting(HOTSPOT_BEACONS_PROP_VARIANT, TYPE_STRING)
	_initialize_project_setting(HOTSPOT_BEACONS_HOTSPOT_VARIANT, TYPE_STRING)
	_initialize_project_setting(HOTSPOT_BEACONS_CHARACTER_VARIANT, TYPE_STRING)
	_initialize_project_setting(HOTSPOT_BEACONS_OVERLAY_COLOR, TYPE_COLOR)
	_initialize_project_setting(
		HOTSPOT_BEACONS_DEFAULT_STYLE, TYPE_INT, PROPERTY_HINT_ENUM, "Auto,Retro,High Res"
	)


	# ---- Dialogs ---------------------------------------------------------------------------------
	_initialize_project_setting(TEXT_SPEED, TYPE_FLOAT, PROPERTY_HINT_RANGE, "0.0,0.1")
	_initialize_project_setting(AUTO_CONTINUE_TEXT, TYPE_BOOL)
	#_initialize_project_setting(
		#DIALOG_STYLE,
		#TYPE_INT,
		#PROPERTY_HINT_ENUM,
		## TODO: Add other options: Portrait Above Character, Bubble Above Character
		#"Above Character,Portrait,Caption"
	#)
	_initialize_project_setting(GIBBERISH_SPOKEN_TEXT, TYPE_BOOL)
	_initialize_project_setting(GIBBERISH_DIALOG_OPTIONS, TYPE_BOOL)

	# ---- Input -----------------------------------------------------------------------------------
	_initialize_project_setting(
		DOUBLE_CLICK_DELAY, TYPE_FLOAT, PROPERTY_HINT_RANGE, "0.0,1.0,0.01"
	)

	# ---- Inventory -------------------------------------------------------------------------------
	_initialize_project_setting(INVENTORY_LIMIT, TYPE_INT)
	_initialize_project_setting(
		INVENTORY_ITEMS_ON_START,
		TYPE_ARRAY,
		PROPERTY_HINT_TYPE_STRING,
		"%d:" % [TYPE_STRING]
	)

	# ---- Aseprite Importing ----------------------------------------------------------------------
	_initialize_project_setting(ASEPRITE_IMPORT_ANIMATION, TYPE_BOOL)
	_initialize_project_setting(ASEPRITE_PROPS_VISIBLE, TYPE_BOOL)
	_initialize_project_setting(ASEPRITE_PROPS_CLICKABLE, TYPE_BOOL)
	_initialize_project_setting(ASEPRITE_ONLY_VISIBLE_LAYERS, TYPE_BOOL)
	_initialize_project_setting(ASEPRITE_WIPE_OLD_ANIMATIONS, TYPE_BOOL)
	_initialize_project_setting(ASEPRITE_AUTOTRACE_POLYGONS, TYPE_BOOL)

	# ---- Pixel game ------------------------------------------------------------------------------
	_initialize_project_setting(PIXEL_ART_TEXTURES, TYPE_BOOL)
	_initialize_project_setting(PIXEL_PERFECT, TYPE_BOOL)

	# ---- Audio -----------------------------------------------------------------------------------
	_initialize_project_setting(PREFIX_CHARACTER, TYPE_STRING)
	_initialize_project_setting(MUSIC_PREFIXES, TYPE_STRING)
	_initialize_project_setting(SOUND_EFFECT_PREFIXES, TYPE_STRING)
	_initialize_project_setting(VOICE_PREFIXES, TYPE_STRING)
	_initialize_project_setting(UI_PREFIXES, TYPE_STRING)

	# ---- DEV -------------------------------------------------------------------------------------
	_initialize_advanced_project_setting(DEV_USE_ADDON_TEMPLATE, TYPE_BOOL)

	# ---- Auto Tracer -----------------------------------------------------------------------------
	_initialize_project_setting(AUTOTRACE_ALPHA_THRESHOLD, TYPE_FLOAT, PROPERTY_HINT_RANGE, 
		"0.0,1.0,0.01"
	)
	_initialize_project_setting(
		AUTOTRACE_APPROXIMATION, TYPE_FLOAT, PROPERTY_HINT_RANGE, "0.0,10.0,0.1"
	)
	_initialize_project_setting(
		AUTOTRACE_MASK_PADDING, TYPE_INT, PROPERTY_HINT_RANGE, "-20,20,1"
	)
	_initialize_project_setting(
		AUTOTRACE_OUTLINE_MARGIN, TYPE_INT, PROPERTY_HINT_RANGE, "-20,20,1"
	)
	_initialize_project_setting(AUTOTRACE_NOISE_REDUCTION, TYPE_BOOL)
	_initialize_project_setting(AUTOTRACE_CONVEX_OUTLINE, TYPE_BOOL)

	# ---- Translations ---------------------------------------------------------------------------
	_initialize_project_setting(
		TRANSLATION_EXTRA_SCAN_PATHS,
		TYPE_ARRAY,
		PROPERTY_HINT_TYPE_STRING,
		"%d/%d:" % [TYPE_STRING, PROPERTY_HINT_DIR]
	)
	_initialize_project_setting(TRANSLATION_EXTRA_FUNCTION_NAMES, TYPE_STRING)
	_initialize_project_setting(TRANSLATION_EXTRA_PLURAL_FUNCTION_NAMES, TYPE_STRING)

	ProjectSettings.save()


static func set_project_setting(key: String, value: Variant) -> void:
	ProjectSettings.set_setting(key, value)
	ProjectSettings.save()


# ---- GUI -----------------------------------------------------------------------------------------
static func is_scale_gui() -> bool:
	return _get_project_setting(SCALE_GUI)


# ---- GUI / Transition Layer ----------------------------------------------------------------------
static func get_tl_fade_color() -> Color:
	return _get_project_setting(TL_FADE_COLOR)


static func get_tl_skip_cutscene_time() -> float:
	return _get_project_setting(TL_SKIP_CUTSCENE_TIME)


static func should_show_tl_in_first_room() -> bool:
	return _get_project_setting(TL_IN_FIRST_ROOM)


static func get_tl_default_room_transition() -> String:
	return _get_project_setting(TL_DEFAULT_ROOM_TRANSITION)


static func get_tl_room_transition_mode_enter() -> int:
	return _get_project_setting(TL_ROOM_TRANSITION_MODE_ENTER)


static func get_tl_room_transition_mode_leave() -> int:
	return _get_project_setting(TL_ROOM_TRANSITION_MODE_LEAVE)


static func get_tl_room_transition_duration() -> float:
	return _get_project_setting(TL_ROOM_TRANSITION_DURATION)


static func get_tl_default_cutscene_transition() -> String:
	return _get_project_setting(TL_DEFAULT_CUTSCENE_TRANSITION)


static func get_tl_cutscene_transition_mode() -> int:
	return _get_project_setting(TL_CUTSCENE_TRANSITION_MODE)


# ---- GUI / Hotspot beacons -----------------------------------------------------------------------
static func is_hotspot_beacons_enabled() -> bool:
	return _get_project_setting(HOTSPOT_BEACONS_ENABLED)


static func get_hotspot_beacons_default_variant() -> String:
	return _get_project_setting(HOTSPOT_BEACONS_DEFAULT_VARIANT)


static func get_hotspot_beacons_prop_variant() -> String:
	return _get_project_setting(HOTSPOT_BEACONS_PROP_VARIANT)


static func get_hotspot_beacons_hotspot_variant() -> String:
	return _get_project_setting(HOTSPOT_BEACONS_HOTSPOT_VARIANT)


static func get_hotspot_beacons_character_variant() -> String:
	return _get_project_setting(HOTSPOT_BEACONS_CHARACTER_VARIANT)


static func get_hotspot_beacons_overlay_color() -> Color:
	return _get_project_setting(HOTSPOT_BEACONS_OVERLAY_COLOR)


static func get_hotspot_beacons_default_style() -> int:
	return _get_project_setting(HOTSPOT_BEACONS_DEFAULT_STYLE)


# ---- Dialogs -------------------------------------------------------------------------------------
static func get_text_speed() -> float:
	return _get_project_setting(TEXT_SPEED)


static func is_auto_continue_text() -> bool:
	return _get_project_setting(AUTO_CONTINUE_TEXT)


static func get_dialog_style() -> int:
	return _get_project_setting(DIALOG_STYLE)


static func should_talk_gibberish() -> bool:
	return _get_project_setting(GIBBERISH_SPOKEN_TEXT)


static func should_dialog_options_be_gibberish() -> bool:
	return _get_project_setting(GIBBERISH_DIALOG_OPTIONS)


# ---- Input ---------------------------------------------------------------------------------------
static func get_double_click_delay() -> float:
	return _get_project_setting(DOUBLE_CLICK_DELAY)


# ---- Inventory -----------------------------------------------------------------------------------
static func get_inventory_limit() -> int:
	return _get_project_setting(INVENTORY_LIMIT)


static func set_inventory_items_on_start(items: Array) -> void:
	set_project_setting(INVENTORY_ITEMS_ON_START, items)


static func get_inventory_items_on_start() -> Array:
	return _get_project_setting(INVENTORY_ITEMS_ON_START)


# ---- Aseprite Importing --------------------------------------------------------------------------
static func is_default_animation_import_enabled() -> bool:
	return _get_project_setting(ASEPRITE_IMPORT_ANIMATION)


static func is_default_animation_prop_visible() -> bool:
	return _get_project_setting(ASEPRITE_PROPS_VISIBLE)


static func is_default_animation_prop_clickable() -> bool:
	return _get_project_setting(ASEPRITE_PROPS_CLICKABLE)

static func is_default_only_visible_layers() -> bool:
	return _get_project_setting(ASEPRITE_ONLY_VISIBLE_LAYERS)

static func is_default_wipe_old_anims_enabled() -> bool:
	return _get_project_setting(ASEPRITE_WIPE_OLD_ANIMATIONS)

static func is_default_autotrace_polygons() -> bool:
	return _get_project_setting(ASEPRITE_AUTOTRACE_POLYGONS)


# ---- Pixel game ----------------------------------------------------------------------------------
static func set_pixel_art_textures(use_pixel_art_textures: bool) -> void:
	set_project_setting(PIXEL_ART_TEXTURES, use_pixel_art_textures)


static func is_pixel_art_textures() -> bool:
	return _get_project_setting(PIXEL_ART_TEXTURES)


static func is_pixel_perfect() -> bool:
	return _get_project_setting(PIXEL_PERFECT)


# ---- Audio ---------------------------------------------------------------------------------------
static func get_prefix_character() -> String:
	return _get_project_setting(PREFIX_CHARACTER)


static func get_music_prefixes() -> String:
	return _get_project_setting(MUSIC_PREFIXES)


static func get_sound_effect_prefixes() -> String:
	return _get_project_setting(SOUND_EFFECT_PREFIXES)


static func get_voice_prefixes() -> String:
	return _get_project_setting(VOICE_PREFIXES)


static func get_ui_prefixes() -> String:
	return _get_project_setting(UI_PREFIXES)


# ---- Translations -------------------------------------------------------------------------------
static func get_translation_extra_scan_paths() -> Array[String]:
	var result:Array[String]
	result.append_array(_get_project_setting(TRANSLATION_EXTRA_SCAN_PATHS))
	return result


static func get_translation_extra_function_names() -> String:
	return _get_project_setting(TRANSLATION_EXTRA_FUNCTION_NAMES)


static func get_translation_extra_plural_function_names() -> String:
	return _get_project_setting(TRANSLATION_EXTRA_PLURAL_FUNCTION_NAMES)


# ---- POT file list management --------------------------------------------------------------------
static func get_pot_files() -> PackedStringArray:
	return ProjectSettings.get_setting(
		"internationalization/locale/translations_pot_files",
		PackedStringArray()
	)


static func add_to_pot_files(path: String) -> void:
	var files := get_pot_files()
	if path not in files:
		files.append(path)
		ProjectSettings.set_setting("internationalization/locale/translations_pot_files", files)
		ProjectSettings.save()


static func remove_from_pot_files(path: String) -> void:
	var files := get_pot_files()
	var idx := files.find(path)
	if idx >= 0:
		files.remove_at(idx)
		ProjectSettings.set_setting("internationalization/locale/translations_pot_files", files)
		ProjectSettings.save()


static func sync_pot_files(paths: PackedStringArray) -> void:
	ProjectSettings.set_setting("internationalization/locale/translations_pot_files", paths)
	ProjectSettings.save()


# ---- DEV -----------------------------------------------------------------------------------------
static func is_use_addon_template() -> bool:
	return _get_project_setting(DEV_USE_ADDON_TEMPLATE)


# ---- Auto Tracer ---------------------------------------------------------------------------------
static func get_autotrace_alpha_threshold() -> float:
	return _get_project_setting(AUTOTRACE_ALPHA_THRESHOLD)

static func get_autotrace_approximation() -> float:
	return _get_project_setting(AUTOTRACE_APPROXIMATION)


static func get_autotrace_mask_padding() -> int:
	return _get_project_setting(AUTOTRACE_MASK_PADDING)


static func get_autotrace_outline_margin() -> int:
	return _get_project_setting(AUTOTRACE_OUTLINE_MARGIN)


static func is_autotrace_noise_reduction() -> bool:
	return _get_project_setting(AUTOTRACE_NOISE_REDUCTION)


static func is_autotrace_convex_outline() -> bool:
	return _get_project_setting(AUTOTRACE_CONVEX_OUTLINE)


#endregion

#region Private ####################################################################################
static func _initialize_project_setting(
	key: String, type: int, hint := PROPERTY_HINT_NONE, hint_string := ""
) -> void:
	_create_setting(key, type, hint, hint_string)
	ProjectSettings.set_as_basic(key, true)


static func _initialize_advanced_project_setting(
	key: String, type: int, hint := PROPERTY_HINT_NONE, hint_string := ""
) -> void:
	_create_setting(key, type, hint, hint_string)


static func _create_setting(
	key: String, type: int, hint := PROPERTY_HINT_NONE, hint_string := ""
) -> void:
	ProjectSettings.set_setting(key, ProjectSettings.get_setting(key, defaults[key]))
	ProjectSettings.set_initial_value(key, defaults[key])
	ProjectSettings.add_property_info({
		"name": key,
		"type": type,
		"hint": hint,
		"hint_string": hint_string,
	})


static func _get_project_setting(key: String) -> Variant:
	var p = ProjectSettings.get_setting(key)
	return p if p != null else defaults[key]


# Build a hint string according to the keys of an enum.
# You can pass a function [param f] to control how the enum keys are converted to strings.
static func _get_enum_hint(e, f: Callable = Callable()) -> String:
	if f.is_null():
		f = func(s: String):
			return s.capitalize()

	return ",".join(e.keys().map(f))


# Gets the list of available transitions, with graceful fallback.
# Uses a scene-based approach to avoid singleton timing issues during editor startup.
static func _get_transitions_hint() -> String:
	# Try game-folder scene first, fallback to addon scene
	var scene_path = (
		PopochiuResources.TRANSITION_LAYER_SCENE
		if ResourceLoader.exists(PopochiuResources.TRANSITION_LAYER_SCENE)
		else PopochiuResources.TL_BASE_SCENE
	)

	if not ResourceLoader.exists(scene_path):
		# Fallback on default transition (capitalized)
		return defaults[TL_DEFAULT_ROOM_TRANSITION].capitalize()

	var tl = load(scene_path).instantiate()
	if not tl:
		# Fallback on default transition (capitalized) - again
		return defaults[TL_DEFAULT_ROOM_TRANSITION].capitalize()

	var transitions: PackedStringArray = tl.get_all_transitions_list()
	tl.queue_free()
	# Capitalize transition names for display in project settings
	# Split by "/" to handle animation library prefixes (e.g., "User/anim_name")
	# Convert PackedStringArray to Array to use map()
	var capitalized_transitions := Array(transitions).map(func(name):
		var parts = Array(name.split("/")).map(func(s): return s.capitalize())
		return "/".join(PackedStringArray(parts))
	)
	return ",".join(capitalized_transitions)


#endregion
