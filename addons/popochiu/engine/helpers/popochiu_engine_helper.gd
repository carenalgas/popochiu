# @popochiu-docs-category engine
class_name PopochiuEngineHelper
extends RefCounted
## Helpers shared by engine scripts that are also shipped with exported games.
##
## Exported builds do not have editor classes ([EditorInterface], [EditorSettings],
## [EditorUndoRedoManager], ...), so engine scripts cannot reference [PopochiuEditorHelper]: the
## whole class would fail to compile and break every script that loads it. Anything the engine
## needs at runtime belongs here (#614).

## Group used by the editor gizmos to find the interaction polygons of Popochiu objects.
const POPOCHIU_OBJECT_POLYGON_GROUP = "popochiu_object_polygon"
# Loaded dynamically by refresh_filesystem() to keep editor classes out of exported scripts.
const _EDITOR_HELPER_PATH := "res://addons/popochiu/editor/helpers/popochiu_editor_helper.gd"


## Saves [param node] as a packed scene at [param path], or at its own scene path when empty.
## Returns [enum Error].
static func pack_scene(node: Node, path := "") -> int:
	var packed_scene := PackedScene.new()
	packed_scene.pack(node)

	if path.is_empty():
		path = node.scene_file_path

	return ResourceSaver.save(packed_scene, path)


## Refreshes the editor's resource filesystem. Editor scripts call it after writing files. Exported
## builds have no resource filesystem, so this does nothing there.
static func refresh_filesystem() -> void:
	if not Engine.is_editor_hint():
		return

	# The editor helper is loaded at runtime so this script can compile without editor classes.
	var editor_helper: Script = load(_EDITOR_HELPER_PATH)
	if editor_helper:
		await editor_helper.filesystem_scanned()
