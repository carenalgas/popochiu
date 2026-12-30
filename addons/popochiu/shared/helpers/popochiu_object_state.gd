@tool
class_name PopochiuObjectState
extends RefCounted
## Copies, stores and restores Popochiu object state using JSON-friendly values.
##
## Shared by editor and runtime code. Owns custom-state property filtering and ignore lists;
## does not read project data or persist snapshots itself.

const VALID_TYPES = [
	TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING,
	TYPE_ARRAY, TYPE_PACKED_STRING_ARRAY,
	TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_INT64_ARRAY,
	TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_FLOAT64_ARRAY
]
# These lists keep scene configuration and transient runtime flags out of stored room state.
# Polygons are written into the .tscn by the editor, and JSON cannot round-trip them.
const PROPS_IGNORE = [
	"description",
	"baseline",
	"clickable",
	"cursor",
	"always_on_top",
	"frames",
	"v_frames",
	"link_to_item",
	"last_click_button",
	"is_moving",
	"obstacle_polygon",
	"_has_double_click",
]
const HOTSPOTS_IGNORE = [
	"description",
	"baseline",
	"clickable",
	"cursor",
	"always_on_top",
	"last_click_button",
	"is_moving",
	"_has_double_click",
]
const WALKABLE_AREAS_IGNORE = [
	"description",
	"interaction_polygon",
	"tint"
]
const REGIONS_IGNORE = [
	"description",
	"tint",
	"scaling",
	"scale_top",
	"scale_bottom"
]
const _IGNORE_PROPERTIES := {
	"props": PROPS_IGNORE,
	"hotspots": HOTSPOTS_IGNORE,
	"walkable_areas": WALKABLE_AREAS_IGNORE,
	"regions": REGIONS_IGNORE,
}


#region Public #####################################################################################
static func get_ignore_properties(category: String) -> Array:
	return _IGNORE_PROPERTIES.get(category, [])


static func store_properties(
	target: Dictionary, source: Object, ignore_too := []
) -> void:
	copy_popochiu_object_properties(target, source, ignore_too)

	# ---- Call custom function to store extra data ------------------------------------------------
	if source.has_method("on_save"):
		target.custom_data = source.on_save()
		if target.custom_data.is_empty(): target.erase("custom_data")


## Stores only the properties declared by [param source]'s own script, ignoring everything it
## inherits. This is the persistence contract for game objects: their script variables are their
## custom state.
static func store_custom_properties(target: Dictionary, source: Object) -> void:
	for property_name: String in _get_script_defined_properties(source):
		target[property_name] = source[property_name]

	# ---- Call custom function to store extra data ------------------------------------------------
	if source.has_method("on_save"):
		target.custom_data = source.on_save()
		if target.custom_data.is_empty(): target.erase("custom_data")


## Applies a stored state (a [Dictionary] or a legacy state [Resource]) to [param target].
## Properties are only restored when the target script still declares them.
static func restore_custom_properties(target: Object, state: Variant) -> void:
	if not is_instance_valid(target):
		return

	var data := state_to_dictionary(state)
	for property_name: String in data:
		if property_name == "custom_data":
			continue
		if has_property(target, property_name):
			target[property_name] = data[property_name]

	if data.has("custom_data") and target.has_method("on_load"):
		target.on_load(data.custom_data)


## Converts a stored state into a plain [Dictionary], accepting legacy state resources.
static func state_to_dictionary(state: Variant) -> Dictionary:
	if state is Dictionary:
		return state
	if state is Object:
		var data := {}
		store_properties(data, state)
		return data
	return {}


static func copy_popochiu_object_properties(target, source: Object, ignore_too := []) -> void:
	var properties_to_ignore := ["script_name", "scene"]

	if not ignore_too.is_empty():
		properties_to_ignore.append_array(ignore_too)

	# ---- Store basic type properties -------------------------------------------------------------
	# prop = {class_name, hint, hint_string, name, type, usage}
	for prop in source.get_script().get_script_property_list():
		if prop.name in properties_to_ignore: continue
		if not prop.type in VALID_TYPES: continue

		# Check if the property is a script variable (8192)
		# or a export variable (8199)
		if prop.usage == PROPERTY_USAGE_SCRIPT_VARIABLE or prop.usage == (
			PROPERTY_USAGE_DEFAULT | PROPERTY_USAGE_SCRIPT_VARIABLE
		):
			target[prop.name] = source[prop.name]


static func has_property(source: Object, property: String) -> bool:
	for prop in source.get_script().get_script_property_list():
		if prop.name == property:
			return true

	return false


#endregion

#region Private ####################################################################################
# Returns the names of the script variables declared by [param source]'s own script or by its
# user-defined base scripts. Properties inherited from Popochiu's engine classes are excluded.
static func _get_script_defined_properties(source: Object) -> Array[String]:
	var property_names: Array[String] = []
	var script := source.get_script()
	if script == null:
		return property_names

	var engine_properties := {}
	var current_script: Script = script
	while current_script:
		var global_name := current_script.get_global_name()
		if global_name.begins_with("Popochiu"):
			for property: Dictionary in current_script.get_script_property_list():
				engine_properties[property.name] = true

		current_script = current_script.get_base_script()

	for property: Dictionary in script.get_script_property_list():
		if property.name in engine_properties:
			continue
		if not property.type in VALID_TYPES:
			continue
		# Check if the property is a script variable (8192) or an export variable (8199).
		if property.usage == PROPERTY_USAGE_SCRIPT_VARIABLE or property.usage == (
			PROPERTY_USAGE_DEFAULT | PROPERTY_USAGE_SCRIPT_VARIABLE
		):
			property_names.append(property.name)

	return property_names


#endregion
