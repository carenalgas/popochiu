extends EditorInspectorPlugin

const PROPERTY := "hotspot_beacon_variant"
const BEACONS_CONTAINER_NAME := "HotspotBeacons"
const DEFAULT_VARIANT := "default"


#region Virtual ####################################################################################
func _can_handle(object: Object) -> bool:
	return object is PopochiuClickable


func _parse_property(
	object: Object,
	type,
	path: String,
	hint,
	hint_text: String,
	usage,
	wide: bool
) -> bool:
	if (
		object.get_class() == "EditorDebuggerRemoteObject"
		or object is not PopochiuClickable
		or path != PROPERTY
	):
		return false

	# Without a catalog (custom GUIs or projects without a GUI scene), keep the default text
	# editor so developers can still type a variant name.
	if _get_variant_names().is_empty():
		return false

	var ep := EditorProperty.new()
	var ob := OptionButton.new()

	_populate_variant_list(ob, object)

	ob.item_selected.connect(_on_variant_selected.bind(ob, ep))
	ob.pressed.connect(_populate_variant_list.bind(ob, object))

	ep.add_child(ob)
	add_property_editor(path, ep)

	return true


#endregion

#region Private ####################################################################################
func _populate_variant_list(ob: OptionButton, clickable: PopochiuClickable) -> void:
	ob.clear()

	var variants := _get_variant_names()
	if not variants.has(DEFAULT_VARIANT):
		variants.push_front(DEFAULT_VARIANT)

	if (
		not clickable.hotspot_beacon_variant.is_empty()
		and not variants.has(clickable.hotspot_beacon_variant)
	):
		variants.append(clickable.hotspot_beacon_variant)

	for variant_name in variants:
		ob.add_item(variant_name)

	var target := clickable.hotspot_beacon_variant
	if target.is_empty():
		target = DEFAULT_VARIANT

	var selected_idx := 0
	for idx in ob.item_count:
		if ob.get_item_text(idx) == target:
			selected_idx = idx
			break

	ob.select(selected_idx)


func _on_variant_selected(idx: int, ob: OptionButton, ep: EditorProperty) -> void:
	ep.emit_changed(PROPERTY, ob.get_item_text(idx))


# Reads variant names from the HotspotBeacons container of the active GUI scene without
# instantiating it, so tool scripts are not run just to fill the dropdown.
func _get_variant_names() -> Array[String]:
	var names: Array[String] = []

	if not FileAccess.file_exists(PopochiuResources.GUI_GAME_SCENE):
		return names

	var packed_scene := ResourceLoader.load(
		PopochiuResources.GUI_GAME_SCENE, "PackedScene"
	) as PackedScene

	if packed_scene == null:
		return names

	var state := packed_scene.get_state()
	if state == null:
		return names

	var container_marker := BEACONS_CONTAINER_NAME + "/"
	for idx in state.get_node_count():
		var node_path := String(state.get_node_path(idx))

		if node_path.begins_with("./"):
			node_path = node_path.trim_prefix("./")

		var container_start := node_path.find(container_marker)
		if (
			container_start < 0
			or (container_start > 0 and node_path[container_start - 1] != "/")
		):
			continue

		var variant_name := node_path.substr(container_start + container_marker.length())
		if not variant_name.contains("/") and not variant_name.is_empty():
			names.append(variant_name)

	return names


#endregion
