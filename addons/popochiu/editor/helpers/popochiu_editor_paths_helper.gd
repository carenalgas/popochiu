@tool
class_name PopochiuEditorPathsHelper
extends RefCounted
# Handles filesystem scans and cleanup, path validation and function-name validation.
# Editor-only static helper; does not open dialogs, inspect node types or persist state.

# Godot 4.x reserved names from:
# - Language keywords:
#   https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_basics.html
# - Global scope: https://docs.godotengine.org/en/stable/classes/class_%40globalscope.html
const GDSCRIPT_RESERVED_NAMES: Array[String] = [
	# Language Keywords
	"if", "elif", "else", "for", "while", "match", "when",
	"break", "continue", "pass", "return",
	"class", "class_name", "extends", "is", "in", "as",
	"self", "super", "signal", "func", "static",
	"const", "enum", "var", "breakpoint", "preload",
	"await", "yield", "assert", "void",
	
	# Global Constants
	"PI", "TAU", "INF", "NAN",
	
	# Literals
	"null", "true", "false",
	
	# Basic Built-in Types
	"bool", "int", "float", "String", "StringName", "NodePath",
	
	# Vector/Matrix Types
	"Vector2", "Vector2i", "Rect2", "Rect2i",
	"Vector3", "Vector3i", "Vector4", "Vector4i",
	"Transform2D", "Transform3D", "Projection",
	"Plane", "Quaternion", "AABB", "Basis",
	
	# Engine Types
	"Color", "RID", "Object",
	
	# Container Types
	"Array", "Dictionary", "Signal", "Callable",
	
	# Packed Array Types
	"PackedByteArray", "PackedInt32Array", "PackedInt64Array",
	"PackedFloat32Array", "PackedFloat64Array", "PackedStringArray",
	"PackedVector2Array", "PackedVector3Array", "PackedVector4Array",
	"PackedColorArray",

	# Global Enum Types (@GlobalScope)
	"Side", "Corner", "Orientation", "ClockDirection",
	"HorizontalAlignment", "VerticalAlignment", "InlineAlignment",
	"EulerOrder", "Key", "KeyModifierMask", "KeyLocation",
	"MouseButton", "MouseButtonMask",
	"JoyButton", "JoyAxis", "MIDIMessage",
	"Error", "PropertyHint", "PropertyUsageFlags",
	"MethodFlags", "Variant",
]


#region Public #####################################################################################
static func filesystem_scanned() -> void:
	EditorInterface.get_resource_filesystem().scan.call_deferred()
	await EditorInterface.get_resource_filesystem().filesystem_changed


# Helper function to recursively remove all folders and files inside [param folder_path].
static func remove_recursive(folder_path: String) -> bool:
	if DirAccess.dir_exists_absolute(folder_path):
		# Delete subfolders and their contents recursively in folder_path
		for subfolder_path: String in get_absolute_directory_paths_at(folder_path):
			remove_recursive(subfolder_path)

		# Delete all files in folder_path
		for file_path: String in get_absolute_file_paths_at(folder_path):
			if DirAccess.remove_absolute(file_path) != OK:
				return false

		# Once all files are deleted in folder_path, remove folder_path
		if DirAccess.remove_absolute(folder_path) != OK:
			return false
	return true


# Helper function to get the absolute directory paths for all folders under [param folder_path].
static func get_absolute_directory_paths_at(folder_path: String) -> Array:
	var dir_array: PackedStringArray = []

	if DirAccess.dir_exists_absolute(folder_path):
		for folder in DirAccess.get_directories_at(folder_path):
			dir_array.append(folder_path.path_join(folder))

	return Array(dir_array)


# Helper function to get the absolute file paths for all files under [param folder_path].
static func get_absolute_file_paths_at(folder_path: String) -> PackedStringArray:
	var file_array: PackedStringArray = []

	if DirAccess.dir_exists_absolute(folder_path):
		for file in DirAccess.get_files_at(folder_path):
			file_array.append(folder_path.path_join(file))

	return file_array


# Check if a string represents a valid path (optionally including a file name).
static func is_valid_godot_path(path: String, expect_file: bool = false) -> bool:
	if path.is_empty():
		return false

	# Must start with a supported prefix
	if not (path.begins_with("res://") or path.begins_with("user://")):
		PopochiuLogHelper.print_warning("Path must start with 'res://' or 'user://'")
		return false

	# Optional: validate the filename part doesn't contain illegal chars
	if expect_file:
		var filename: String = path.get_file()
		if not filename.is_valid_filename():
			PopochiuLogHelper.print_warning("Filename contains invalid characters.")
			return false
		# Check existence
		if not FileAccess.file_exists(path):
			PopochiuLogHelper.print_warning("File does not exist.")
			return false
		
		return true

	if not DirAccess.dir_exists_absolute(path):
		PopochiuLogHelper.print_warning("Directory does not exist.")
		return false
	
	return true


# Check if a string represents a valid GDScript function name.
static func is_valid_function_name(name: String, check_snake_case: bool = false) -> bool:
	var _valid_name_regex: RegEx = RegEx.new()
	_valid_name_regex.compile("^[a-zA-Z_][a-zA-Z0-9_]*$")

	# 1. Cannot be empty
	if name.is_empty():
		PopochiuLogHelper.print_warning("Function name cannot be empty.")
		return false

	# 2. Must match valid identifier pattern
	if not _valid_name_regex.search(name):
		PopochiuLogHelper.print_warning("Function name contains invalid characters.")
		return false

	# 3. Cannot be a reserved name
	if name in GDSCRIPT_RESERVED_NAMES:
		PopochiuLogHelper.print_warning(
			"Function name cannot be a reserved keyword or a global scope symbol."
		)
		return false

	# 4. Obey snake case convention
	if check_snake_case and name != name.to_snake_case():
		PopochiuLogHelper.print_warning("Function name is not snake case.")
		return false
	
	return true


#endregion #########################################################################################
