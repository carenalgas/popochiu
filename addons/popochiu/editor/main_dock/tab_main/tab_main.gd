@tool
extends PopochiuTreeDock
# Acts like a HUD for working with Popochiu objects: Rooms, Characters, Inventory items, and Dialog
# trees. Uses a native [Tree] control to display the objects grouped by type.
#
# Each object type is handled by a specialized row class (see rows/), which knows how to create
# its group and items and how to handle clicks, buttons, and context-menu options.
#
# Ref: #558

const PLAYER_ICON = preload("res://addons/popochiu/icons/player_character.svg")
const START_ICON = preload("res://addons/popochiu/icons/inventory_item_start.svg")

var rows_paths := []
var has_data := false

var _rows := {
	PopochiuProject.Types.ROOM: PopochiuRoomRow,
	PopochiuProject.Types.CHARACTER: PopochiuCharacterRow,
	PopochiuProject.Types.INVENTORY_ITEM: PopochiuInventoryItemRow,
	PopochiuProject.Types.DIALOG: PopochiuDialogRow,
}
var _row_instances := {}


#region Godot ######################################################################################
func _ready() -> void:
	super()
	
	# Create the row instances and their groups for each object type
	_ensure_groups()
	
	# Connect to the base class signals
	item_clicked.connect(_on_item_clicked)
	button_clicked.connect(_on_item_button_clicked)
	menu_item_selected.connect(_on_menu_item_selected)
	create_clicked.connect(_on_create_clicked)
	
	# Connect to helper signals
	PopochiuEditorServices.instance.signal_bus.main_scene_changed.connect(_set_main_scene)
	PopochiuEditorServices.instance.signal_bus.pc_changed.connect(_set_pc)
	PopochiuEditorServices.instance.signal_bus.main_object_added.connect(_add_to_list)


#endregion

#region Public #####################################################################################
func fill_data() -> void:
	# Make sure the groups exist before adding rows to them.
	_ensure_groups()
	
	# Search the FileSystem for Rooms, Characters, InventoryItems and Dialogs
	for type_key: int in _rows:
		var row: PopochiuDockRow = _row_instances[type_key]
		for dir_name: String in DirAccess.get_directories_at(row.get_folder_path()):
			var source := _get_popochiu_object(dir_name, type_key)
			if source == null:
				continue

			row.create_row(source)

			# Scene-based sources are temporary instances used only to read their metadata.
			if source is Node:
				source.free()


func check_data() -> void:
	if not has_data:
		# Try to load the Main tab data in case they couldn't be loaded while
		# opening the engine
		fill_data()


# Rebuilds the tree groups if needed and repopulates the rows. Called after the setup finishes,
# since the dock is populated before the game data exists.
func refresh() -> void:
	fill_data()


#endregion

#region Virtual ####################################################################################
func _get_menu_cfg(item: TreeItem) -> Array:
	var data := item.get_metadata(COL_TEXT)
	return _row_instances[data.type].get_menu_cfg(item)


func _remove_from_core(item: TreeItem, should_save_and_delete := true) -> void:
	var data := item.get_metadata(COL_TEXT)
	_row_instances[data.type].remove_from_core(item, should_save_and_delete)


#endregion

#region Signals handlers ###########################################################################
func _set_main_scene(path: String) -> void:
	ProjectSettings.set_setting(PopochiuProjectSettings.MAIN_SCENE, path)
	assert(
		ProjectSettings.save() == OK,
		"[Popochiu] Couldn't set %s as the Main Scene in Project Settings" % path
	)
	clear_group_tags(_row_instances[PopochiuProject.Types.ROOM].group, "is_main")


func _set_pc(script_name: String) -> void:
	if PopochiuData.get_data_value("setup", "pc", "") == script_name:
		return
	
	assert(
		PopochiuData.set_data_value("setup", "pc", script_name) == OK,
		"[Popochiu] Couldn't set %s as the Player-controlled Character (PC)" % script_name
	)
	
	clear_group_tags(_row_instances[PopochiuProject.Types.CHARACTER].group, "is_pc")
	
	var item := get_item(_row_instances[PopochiuProject.Types.CHARACTER].group, script_name)
	if item:
		set_tag(item, PLAYER_ICON, true)
		item.get_metadata(COL_TEXT).is_pc = true


func _add_to_list(type: int, name_to_add: String) -> TreeItem:
	return _row_instances[type].create_item(name_to_add)


#endregion

#region Private ####################################################################################
# Creates the row instances and their group items, rebuilding the Tree when it was cleared or
# never built (e.g. the dock was created before the addon's classes were available).
func _ensure_groups() -> void:
	if not is_instance_valid(tree):
		return
	
	var root := tree.get_root()
	if root == null or root.get_child_count() == 0:
		# The Tree has no groups: forget stale bookkeeping so rows can be repopulated.
		_row_instances.clear()
		rows_paths.clear()
	
	for type_key: int in _rows:
		var row: PopochiuDockRow = _row_instances.get(type_key)
		if row == null:
			row = _rows[type_key].new(self)
			_row_instances[type_key] = row
		
		if not is_instance_valid(row.group):
			row.create_group()


func _get_popochiu_object(
	dir_name: String, type_key: PopochiuProject.Types
) -> Variant:
	var dir_path := (_row_instances[type_key].get_folder_path() as String).path_join(dir_name)
	var expected_extension := "tres" if type_key == PopochiuProject.Types.DIALOG else "tscn"
	
	for file_name: String in DirAccess.get_files_at(dir_path):
		if file_name.get_extension() != expected_extension:
			continue

		var resource: Resource = load(dir_path.path_join(file_name))

		if type_key == PopochiuProject.Types.DIALOG:
			if resource is PopochiuDialog:
				return resource
			continue
		
		if not resource is PackedScene:
			continue

		var instance: Node = (resource as PackedScene).instantiate(
			PackedScene.GEN_EDIT_STATE_INSTANCE
		)
		if (
			instance is PopochiuRoom
			or instance is PopochiuCharacter
			or instance is PopochiuInventoryItem
		):
			return instance

		if is_instance_valid(instance):
			instance.free()
	
	PopochiuLogHelper.print_error(
		"No data file (.%s) found for [b]%s[/b]" % [expected_extension, dir_path]
	)
	return null


func _on_item_clicked(item: TreeItem) -> void:
	var data := item.get_metadata(COL_TEXT)
	_row_instances[data.type].on_item_clicked(item)


func _on_item_button_clicked(item: TreeItem, id: int) -> void:
	var data := item.get_metadata(COL_TEXT)
	_row_instances[data.type].on_button_clicked(item, id)


func _on_menu_item_selected(item: TreeItem, id: int) -> void:
	var data := item.get_metadata(COL_TEXT)
	_row_instances[data.type].on_menu_item_selected(item, id)


func _on_create_clicked(group_item: TreeItem) -> void:
	var type_key: int = group_item.get_metadata(COL_TEXT).type
	PopochiuEditorUIHelper.show_creation_popup(_row_instances[type_key].get_popup())


#endregion