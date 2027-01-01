@tool
class_name PopochiuEditorUIHelper
extends RefCounted
# Handles editor dialogs, setup, selection, progress, migrations panel, fonts and editor waits.
# Editor-only; uses shared dock/undo/setup state in PopochiuEditorServices; does not classify nodes or paths.

# ---- Strings, paths, scenes, and other values ----------------------------------------------------
const POPUPS_FOLDER = "res://addons/popochiu/editor/popups/"
const CREATE_OBJECT_FOLDER = "res://addons/popochiu/editor/popups/create_object/"
const CREATE_ROOM = preload(CREATE_OBJECT_FOLDER + "create_room/create_room.tscn")
const CREATE_CHARACTER = preload(CREATE_OBJECT_FOLDER + "create_character/create_character.tscn")
const CREATE_INVENTORY_ITEM = preload(
	CREATE_OBJECT_FOLDER + "create_inventory_item/create_inventory_item.tscn"
)
const CREATE_DIALOG = preload(CREATE_OBJECT_FOLDER + "create_dialog/create_dialog.tscn")
const CREATE_PROP = preload(CREATE_OBJECT_FOLDER + "create_prop/create_prop.tscn")
const CREATE_HOTSPOT = preload(CREATE_OBJECT_FOLDER + "create_hotspot/create_hotspot.tscn")
const CREATE_WALKABLE_AREA = preload(
	CREATE_OBJECT_FOLDER + "create_walkable_area/create_walkable_area.tscn"
)
const CREATE_REGION = preload(CREATE_OBJECT_FOLDER + "create_region/create_region.tscn")
const CREATE_MARKER = preload(CREATE_OBJECT_FOLDER + "create_marker/create_marker.tscn")
const DELETE_CONFIRMATION_SCENE = preload(
	POPUPS_FOLDER + "delete_confirmation/delete_confirmation.tscn"
)
const PROGRESS_DIALOG_SCENE = preload(POPUPS_FOLDER + "progress/progress.tscn")
const SETUP_SCENE = preload("res://addons/popochiu/editor/popups/setup/setup.tscn")
const MIGRATIONS_PANEL_SCENE = preload(
	"res://addons/popochiu/editor/popups/migrations_panel/migrations_panel.tscn"
)
# ---- Classes -------------------------------------------------------------------------------------
const DeleteConfirmation = preload(POPUPS_FOLDER + "delete_confirmation/delete_confirmation.gd")
const Progress = preload(POPUPS_FOLDER + "progress/progress.gd")
const CreateObject = preload(CREATE_OBJECT_FOLDER + "create_object.gd")
const MigrationsPanel = preload(
	"res://addons/popochiu/editor/popups/migrations_panel/migrations_panel.gd"
)

#region Public #####################################################################################
static func select_node(node: Node) -> void:
	EditorInterface.get_selection().clear()
	EditorInterface.get_selection().add_node(node)


static func show_popup(popup_name: String) -> void:
	PopochiuLogHelper.print_normal(popup_name)


static func add_resource_to_popochiu(target: String, resource: Variant) -> int:
	var object_path: String = ""
	if resource is Node:
		object_path = resource.scene_file_path
	elif resource is Resource:
		object_path = resource.resource_path

	return PopochiuData.set_data_value(target, resource.script_name, object_path)


static func show_delete_confirmation(
	content: DeleteConfirmation, min_size := Vector2i(640, 160)
) -> void:
	var dialog := ConfirmationDialog.new()
	dialog.title = content.title

	# Connect the content callbacks directly instead of wrapping them in lambdas. Running
	# a destructive callback (filesystem updates, scans and the scene save that follow it)
	# from inside a lambda has been observed to fault the GDScript VM and crash the editor,
	# so we avoid the extra lambda frame here.
	if content.on_confirmed.is_valid():
		dialog.confirmed.connect(content.on_confirmed)
	dialog.confirmed.connect(dialog.queue_free)
	if content.on_canceled.is_valid():
		dialog.canceled.connect(content.on_canceled)
	dialog.canceled.connect(dialog.queue_free)
	dialog.about_to_popup.connect(content.on_about_to_popup)
	dialog.add_child(content)

	await show_dialog(dialog, min_size)


static func show_progress(min_size := Vector2i(640, 80)) -> Progress:
	var dialog := AcceptDialog.new()
	var content: Progress = PROGRESS_DIALOG_SCENE.instantiate()

	dialog.borderless = true
	dialog.add_child(content)
	dialog.get_ok_button().hide()
	await show_dialog(dialog, min_size)

	return content


static func show_creation_popup(scene: PackedScene, min_size := Vector2i(640, 180)) -> void:
	var content: CreateObject = scene.instantiate()
	var dialog := ConfirmationDialog.new()

	content.content_changed.connect(
		func() -> void:
			content.custom_minimum_size = content.get_child(0).size
			content.size = content.get_child(0).size

			dialog.reset_size()
			dialog.move_to_center()
	)
	dialog.confirmed.connect(content.create)
	dialog.canceled.connect(dialog.queue_free)
	dialog.about_to_popup.connect(content.on_about_to_popup)
	dialog.add_child(content)
	await show_dialog(dialog, min_size)

	dialog.register_text_enter(content.input)


static func show_setup() -> void:
	if is_instance_valid(PopochiuEditorServices.setup_dialog):
		await show_dialog(PopochiuEditorServices.setup_dialog)

		return

	var dialog := ConfirmationDialog.new()
	var content := SETUP_SCENE.instantiate()

	dialog.title = "Setup your game"
	dialog.ok_button_text = "Create"
	dialog.dialog_hide_on_ok = false
	# Run the (heavy) setup from the content script and finish in a static method instead
	# of a lambda: a lambda frame that spans the destructive work faults the GDScript VM
	# and crashes the editor (same reason as in show_delete_confirmation).
	dialog.confirmed.connect(content.on_dialog_confirmed.bind(dialog))
	dialog.close_requested.connect(content.on_close)
	dialog.about_to_popup.connect(content.on_about_to_popup)

	dialog.add_child(content)
	PopochiuEditorServices.dock.add_child.call_deferred(dialog)
	await dialog.ready

	content.define_content()
	content.size_calculated.connect(
		func() -> void:
			dialog.reset_size()
			dialog.move_to_center()
	)

	await show_dialog(dialog, content.custom_minimum_size)


# Called by the setup content once the game has been created. The instance is stored only
# now, since doing it when the ConfirmationDialog is instantiated crashes the engine after
# creating Popochiu objects during the installation process.
static func complete_setup(dialog: ConfirmationDialog) -> void:
	PopochiuEditorServices.setup_dialog = dialog
	PopochiuEditorServices.setup_dialog.hide()
	
	# The dock is filled before the game exists, so repopulate it now that setup is done.
	if is_instance_valid(PopochiuEditorServices.dock):
		PopochiuEditorServices.dock.refresh()


static func show_migrations(
	content: MigrationsPanel, min_size := Vector2i(640, 640)
) -> AcceptDialog:
	var dialog := AcceptDialog.new()
	dialog.title = "Migration Tool"
	content.anchors_preset = Control.PRESET_FULL_RECT
	dialog.add_child(content)
	await show_dialog(dialog, min_size)

	return dialog


# The editor's ProgressDialog reparents itself into the last exclusive window before
# showing. If a Popochiu dialog is that window and gets freed, the still-referenced
# ProgressDialog dies with it and the editor crashes on the next scan, reimport or
# save (see #539). Keeping Popochiu dialogs non-exclusive takes them out of that chain.
static func set_dialog_non_exclusive(dialog: Window) -> void:
	dialog.exclusive = false


static func show_dialog(dialog: Window, min_size := Vector2i.ZERO) -> void:
	if not dialog.is_inside_tree():
		PopochiuEditorServices.dock.add_child.call_deferred(dialog)
		await dialog.ready

	set_dialog_non_exclusive(dialog)
	dialog.popup_centered(min_size * EditorInterface.get_editor_scale())


# Overrides the font [param font_name] in [param node] by the theme [Font] identified by
# [param editor_font_name].
static func override_font(node: Control, font_name: String, editor_font_name: String) -> void:
	node.add_theme_font_override(font_name, node.get_theme_font(editor_font_name, "EditorFonts"))


static func frame_processed() -> void:
	await EditorInterface.get_base_control().get_tree().process_frame


static func secs_passed(secs := 1.0) -> void:
	await EditorInterface.get_base_control().get_tree().create_timer(secs).timeout


#endregion #########################################################################################
