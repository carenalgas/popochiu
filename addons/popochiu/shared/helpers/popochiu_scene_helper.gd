@tool
extends RefCounted
class_name PopochiuSceneHelper
## Packs a node into a scene resource so runtime and editor code share one implementation.

static func pack_scene(node: Node, path := "") -> int:
	var packed_scene := PackedScene.new()
	packed_scene.pack(node)

	if path.is_empty():
		path = node.scene_file_path

	return ResourceSaver.save(packed_scene, path)
