@tool
class_name PopochiuPlugin
extends EditorPlugin
# Main Popochiu editor plugin that manages singletons, the dock, and Inspector integrations.

# Some icons that might be useful: godot\editor\editor_themes.cpp

const ES := "[es] Estás usando Popochiu, un plugin para crear juegos point n' click"
const EN := "[en] You're using Popochiu, a plugin for making point n' click games"
const SYMBOL := "▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒ \\( u )3(u )/ ▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒"
const POPOCHIU_CANVAS_EDITOR_MENU = preload(
	"res://addons/popochiu/editor/canvas_editor_menu/popochiu_canvas_editor_menu.tscn"
)

var dock: Panel
var _canvas_editor_menu: PopochiuCanvasEditorMenu = null

var _editor_file_system := EditorInterface.get_resource_filesystem()
var _is_first_install := false
var _export_plugin: PopochiuExportPlugin = null
var _translation_parser_plugin: PopochiuTranslationParserPlugin = null
var _inspector_plugins: Array[EditorInspectorPlugin] = []
# Maps script paths to the last reported issues. Introduced for #602 under the #600 epic to keep
# repeated editor scans from spamming the Output panel with the same untyped-state warning.
#
# Values are currently Array[String] of untyped variable names, one entry per script. If other
# checks need several issue types per script, store a nested dictionary instead of expanding it.
#
# TODO: Audit existing error and warning reporting, including error-code messages, for places that
# can use this deduplication.
var _reported_script_issues := {}


#region Godot ######################################################################################
func _get_plugin_name():
	return "Popochiu 2.0"


func _init():
	if Engine.is_editor_hint():
		_is_first_install = PopochiuEditorServices.project.init_file_structure()
	
	# Load Popochiu singletons
	add_autoload_singleton("Globals", PopochiuProject.GLOBALS_SNGL)
	add_autoload_singleton("Cursor", PopochiuProject.CURSOR_SNGL)
	add_autoload_singleton("E", PopochiuProject.POPOCHIU_SNGL)
	add_autoload_singleton("R", PopochiuProject.R_SNGL)
	add_autoload_singleton("C", PopochiuProject.C_SNGL)
	add_autoload_singleton("I", PopochiuProject.I_SNGL)
	add_autoload_singleton("D", PopochiuProject.D_SNGL)
	add_autoload_singleton("A", PopochiuProject.A_SNGL)
	add_autoload_singleton("G", PopochiuProject.IGRAPHIC_INTERFACE_SNGL)
	add_autoload_singleton("T", PopochiuProject.ITRANSITION_LAYER_SNGL)


func _enter_tree() -> void:
	# Good morning, starshine. The Earth says hello.
	# Check system language and print the appropriate message
	var locale := OS.get_locale()
	if locale.begins_with("es"):
		prints(ES)
	else:
		prints(EN)
	print_rich("[wave]%s[/wave]" % SYMBOL)
	
	# ---- Assign shared editor state consumed by the plugin components -----------------------------
	PopochiuEditorServices.undo_redo = get_undo_redo()
	
	# ---- Add custom categories to the Editor settings and Project settings -----------------------
	PopochiuEditorSettings.initialize_editor_settings()
	PopochiuProjectSettings.initialize_project_settings()
	
	# ---- Load Popochiu's Inspector plugins -------------------------------------------------------
	for inspector_plugin: EditorInspectorPlugin in [
		PopochiuCharacterInspectorPlugin.new(),
		PopochiuAudioCueInspectorPlugin.new(),
		PopochiuPropInspectorPlugin.new(),
	]:
		_inspector_plugins.append(inspector_plugin)
		add_inspector_plugin(inspector_plugin)

	_export_plugin = PopochiuExportPlugin.new()
	add_export_plugin(_export_plugin)

	_translation_parser_plugin = PopochiuTranslationParserPlugin.new()
	add_translation_parser_plugin(_translation_parser_plugin)
	
	# ---- Load the Popochiu dock and add it to the Editor -----------------------------------------
	dock = load(PopochiuProject.MAIN_DOCK_PATH).instantiate()
	dock.focus_mode = Control.FOCUS_ALL
	dock.ready.connect(_on_dock_ready)
	
	add_control_to_dock(DOCK_SLOT_LEFT_UL, dock)
	
	# ---- Add Popochiu's menus for the Canvas Editor ----------------------------------------------
	_canvas_editor_menu = POPOCHIU_CANVAS_EDITOR_MENU.instantiate() as PopochiuCanvasEditorMenu
	add_control_to_container(
		EditorPlugin.CONTAINER_CANVAS_EDITOR_MENU,
		_canvas_editor_menu
	)

	# ---- Warn about untyped custom state that save/load cannot persist ---------------------------
	resource_saved.connect(_on_resource_saved)
	_connect_script_editor.call_deferred()
	_check_open_scripts.call_deferred()


func _exit_tree() -> void:
	if resource_saved.is_connected(_on_resource_saved):
		resource_saved.disconnect(_on_resource_saved)

	var script_editor := EditorInterface.get_script_editor()
	if (
		is_instance_valid(script_editor)
		and script_editor.editor_script_changed.is_connected(_on_editor_script_changed)
	):
		script_editor.editor_script_changed.disconnect(_on_editor_script_changed)

	PopochiuEditorServices.clear_plugin_state()

	if is_instance_valid(_canvas_editor_menu):
		remove_control_from_container(
			EditorPlugin.CONTAINER_CANVAS_EDITOR_MENU, _canvas_editor_menu
		)
		_canvas_editor_menu.queue_free()
	_canvas_editor_menu = null

	if is_instance_valid(dock):
		remove_control_from_docks(dock)
		dock.queue_free()
	dock = null

	if is_instance_valid(_export_plugin):
		remove_export_plugin(_export_plugin)
	_export_plugin = null

	if is_instance_valid(_translation_parser_plugin):
		remove_translation_parser_plugin(_translation_parser_plugin)
	_translation_parser_plugin = null

	for eip: EditorInspectorPlugin in _inspector_plugins:
		if is_instance_valid(eip):
			remove_inspector_plugin(eip)
	_inspector_plugins.clear()


#endregion

#region Virtual ####################################################################################
func _enable_plugin() -> void:
	_create_input_actions()
	EditorInterface.set_plugin_enabled("popochiu/editor/gizmos", true)
	EditorInterface.set_plugin_enabled("popochiu/editor/importers", true)


func _disable_plugin() -> void:
	remove_autoload_singleton("Globals")
	remove_autoload_singleton("Cursor")
	remove_autoload_singleton("E")
	remove_autoload_singleton("R")
	remove_autoload_singleton("C")
	remove_autoload_singleton("I")
	remove_autoload_singleton("D")
	remove_autoload_singleton("G")
	remove_autoload_singleton("A")
	_remove_input_actions()
	EditorInterface.set_plugin_enabled("popochiu/editor/gizmos", false)
	EditorInterface.set_plugin_enabled("popochiu/editor/importers", false)
	if is_instance_valid(dock):
		remove_control_from_docks(dock)


#endregion

#region Private ####################################################################################
func _create_input_actions() -> void:
	# Register in the Project settings the Inputs for popochiu-interact,
	# popochiu-look and popochiu-skip. Thanks QuentinCaffeino ;)
	for d in PopochiuInputActions.ACTIONS:
		var setting_name = "input/" + d.name
		
		if not ProjectSettings.has_setting(setting_name):
			var event: InputEvent
			
			if d.has("button"):
				event = InputEventMouseButton.new()
				event.button_index = d.button
			elif d.has("key"):
				event = InputEventKey.new()
				event.keycode = d.key
			
			ProjectSettings.set_setting(
				setting_name,
				{
					deadzone = float(d.deadzone if d.has("deadzone") else 0.5),
					events = [event]
				}
			)

	var result = ProjectSettings.save()
	assert(result == OK)


func _remove_input_actions() -> void:
	for d in PopochiuInputActions.ACTIONS:
		var setting_name = "input/" + d.name
		
		if ProjectSettings.has_setting(setting_name):
			ProjectSettings.clear(setting_name)
	
	var result = ProjectSettings.save()
	assert(result == OK)


func _on_dock_ready() -> void:
	PopochiuEditorServices.dock = dock
	
	# Check if new migrations exist and run them if they do
	await PopochiuEditorServices.migrations.do_migrations()
	if not is_instance_valid(dock):
		return
	
	# Fill the dock with Rooms, Characters, Inventory items, Dialogs and AudioCues
	dock.grab_focus()
	
	scene_changed.connect(_on_scene_changed)
	scene_closed.connect(_on_scene_closed)
	
	if EditorInterface.get_edited_scene_root():
		dock.scene_changed(EditorInterface.get_edited_scene_root())
	else:
		dock.check_open_scenes()
	
	PopochiuEditorServices.project.create_auto_loads()
	PopochiuEditorServices.project.update_autoloads(true)
	_editor_file_system.scan_sources()
	dock.fill_data()
	
	if not PopochiuEditorServices.project.is_setup_done() or not PopochiuEditorServices.project.is_gui_set():
		PopochiuEditorUIHelper.show_setup()
	
	if not EditorInterface.is_plugin_enabled("popochiu/editor/gizmos"):
		EditorInterface.set_plugin_enabled("popochiu/editor/gizmos", true)

	if not EditorInterface.is_plugin_enabled("popochiu/editor/importers"):
		EditorInterface.set_plugin_enabled("popochiu/editor/importers", true)

	# The editor restores open scripts after _enter_tree, so scan again here.
	_connect_script_editor()
	_check_open_scripts.call_deferred()


func _on_scene_changed(scene_root: Node) -> void:
	PopochiuEditorServices.signal_bus.scene_changed.emit(scene_root)


func _on_scene_closed(filepath: String) -> void:
	PopochiuEditorServices.signal_bus.scene_closed.emit(filepath)


# Connects to the script editor so opening or activating a script triggers a state check.
func _connect_script_editor() -> void:
	var script_editor := EditorInterface.get_script_editor()
	if not is_instance_valid(script_editor):
		return

	if not script_editor.editor_script_changed.is_connected(_on_editor_script_changed):
		script_editor.editor_script_changed.connect(_on_editor_script_changed)


# Checks the script that became active, including scripts restored when the editor starts.
func _on_editor_script_changed(script: Script) -> void:
	_check_state_script(script)


# Checks scripts after they are saved, so newly written untyped state is reported.
func _on_resource_saved(resource: Resource) -> void:
	if resource is Script:
		_check_state_script(resource as Script)


# Checks scripts that were already open when the plugin was enabled.
func _check_open_scripts() -> void:
	var script_editor := EditorInterface.get_script_editor()
	if not is_instance_valid(script_editor):
		return

	for script: Script in script_editor.get_open_scripts():
		_check_state_script(script)


# Warns when a state-bearing script declares public untyped variables, since save/load skips
# Variants.
#
# The issue cache stores the last reported property names per script. An unchanged set is skipped,
# and an empty set clears the entry so a later regression warns again.
#
# TODO: Document a generic plugin reporting API, or make the reporting helpers aware of this cache,
# so other editor checks can reuse it instead of implementing their own deduplication.
func _check_state_script(script: Script) -> void:
	if not is_instance_valid(script):
		return

	var script_path: String = script.resource_path
	var untyped_properties := PopochiuEditorTypesHelper.get_untyped_state_properties(script)

	if untyped_properties.is_empty():
		_reported_script_issues.erase(script_path)
		return

	if _reported_script_issues.get(script_path, []) == untyped_properties:
		return

	_reported_script_issues[script_path] = untyped_properties

	var names := PackedStringArray(untyped_properties)
	var message := (
		"Untyped variables are excluded from save/load in %s: %s. "
		+ "If they hold game state, use ':=' or an explicit type."
	) % [script_path, ", ".join(names)]
	PopochiuLogHelper.print_warning(message)


#endregion
