@tool
class_name PopochiuEditorTypesHelper
extends RefCounted
# Classifies editor nodes/contexts and validates saved custom-state scripts.
# Editor-only static helper; does not open dialogs, touch paths or persist state.

const STATE_SCRIPT_BASES := [
	"PopochiuRoom",
	"PopochiuCharacter",
	"PopochiuProp",
	"PopochiuHotspot",
	"PopochiuWalkableArea",
	"PopochiuRegion",
	"PopochiuInventoryItem",
	"PopochiuDialog",
]


#region Public #####################################################################################
# Type-checking functions
static func is_popochiu_clickable(node: Node) -> bool:
	return node is PopochiuCharacter \
	or node is PopochiuProp \
	or node is PopochiuHotspot


static func is_popochiu_object(node: Node) -> bool:
	return node is PopochiuRoom \
	or is_popochiu_room_object(node)


static func is_popochiu_room_object(node: Node) -> bool:
	return node is PopochiuCharacter \
	or node is PopochiuProp \
	or node is PopochiuHotspot \
	or node is PopochiuWalkableArea \
	or node is PopochiuRegion


static func is_room(node: Node) -> bool:
	return node is PopochiuRoom


static func is_character(node: Node) -> bool:
	return node is PopochiuCharacter


static func is_prop(node: Node) -> bool:
	return node is PopochiuProp


static func is_hotspot(node: Node) -> bool:
	return node is PopochiuHotspot


static func is_walkable_area(node: Node) -> bool:
	return node is PopochiuWalkableArea


static func is_region(node: Node) -> bool:
	return node is PopochiuRegion


static func is_marker(node: Node) -> bool:
	return node is Marker2D


static func is_popochiu_obj_polygon(node: Node) -> bool:
	return node.is_in_group(PopochiuObjectGroups.POPOCHIU_OBJECT_POLYGON_GROUP)


static func is_popochiu_obstacle_polygon(node: Node) -> bool:
	return node is NavigationObstacle2D


# Context-checking functions
static func is_editing_room() -> bool:
	# If the open scene in the editor is a PopochiuRoom, return true
	return is_room(EditorInterface.get_edited_scene_root())


static func is_editing_character() -> bool:
	# If the open scene in the editor is a PopochiuRoom, return true
	return is_character(EditorInterface.get_edited_scene_root())


# Quick-access functions
static func get_first_child_by_group(node: Node, group: StringName) -> Node:
	if (node == null):
		return null
	for n in node.get_children():
		if n.is_in_group(group):
			return n
	return null


static func get_all_children(node, children := []) -> Array:
	if node == null:
		return children # empty array
	children.push_back(node)
	for child in node.get_children():
		children = get_all_children(child, children)
	return children


# Returns an array of [PopochiuRoom] (instances) for all the rooms in the project.
static func get_rooms() -> Array[PopochiuRoom]:
	var rooms: Array[PopochiuRoom] = []
	rooms.assign(PopochiuResources.get_section_keys("rooms").map(
		func(room_name: String) -> PopochiuRoom:
			var scene_path := PopochiuResources.get_object_scene_path("rooms", room_name)
			var scene := (load(scene_path) as PackedScene).instantiate(
				PackedScene.GEN_EDIT_STATE_INSTANCE
			)
			return scene
	))
	return rooms


# Returns the public untyped variables on a state-bearing script. Save/load cannot persist them.
static func get_untyped_state_properties(script: Script) -> Array[String]:
	var result: Array[String] = []
	if not is_state_script(script):
		return result

	var engine_properties := _get_engine_property_names(script)

	for property: Dictionary in script.get_script_property_list():
		if property.name in engine_properties:
			continue
		if not (property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		if not (property.usage & PROPERTY_USAGE_NIL_IS_VARIANT):
			continue
		if String(property.name).begins_with("_"):
			continue

		result.append(String(property.name))

	return result


# Returns true if the script is a Popochiu object or Globals script with saved custom state.
static func is_state_script(script: Script) -> bool:
	if not is_instance_valid(script) or script.resource_path.is_empty():
		return false
	if not script.resource_path.begins_with("res://game/"):
		return false
	if script.resource_path == PopochiuResources.GLOBALS_SNGL:
		return true

	var base := script.get_base_script()
	while base:
		if String(base.get_global_name()) in STATE_SCRIPT_BASES:
			return true
		base = base.get_base_script()

	return false


#region Private ####################################################################################
# Collects property names declared by Popochiu base scripts so they are not reported.
static func _get_engine_property_names(script: Script) -> Dictionary:
	var names := {}
	var current: Script = script
	while current:
		if String(current.get_global_name()).begins_with("Popochiu"):
			for property: Dictionary in current.get_script_property_list():
				names[property.name] = true
		current = current.get_base_script()

	return names


#endregion #########################################################################################
