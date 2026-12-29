@tool
extends RefCounted
class_name PopochiuResultCodes
## Numeric result codes and error messages shared by runtime and editor code.

enum {
	## Base codes
	FAILURE, # generic failure state
	SUCCESS, # generic success state
	## Popochiu Object factories errors
	# Starts at 15 to preserve old values and stay clear of Aseprite codes (2-14).
	ERR_CANT_CREATE_OBJ_FOLDER = 15,
	ERR_CANT_OPEN_OBJ_SCRIPT_TEMPLATE,
	ERR_CANT_CREATE_OBJ_SCRIPT,
	ERR_CANT_SAVE_OBJ_SCENE,
	ERR_CANT_SAVE_OBJ_RESOURCE,
	## TransitionLayer errors
	ERR_ANIMATION_LIBRARY_NOT_FOUND,
	ERR_ANIMATION_NOT_FOUND,
	ERR_ANIMATION_ALREADY_EXISTS,
	ERR_ANIMATION_PLAY_MODE_UNKNOWN,
}


# ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░ PUBLIC ░░░░
static func get_error_message(code: int) -> String:
	## TODO: these messages are a bit dull, having params would be better.
	## Maybe add a param argument
	match code:
		# Popochiu object factories error messages
		ERR_CANT_CREATE_OBJ_FOLDER:
			return "Can't create folder to host new Popochiu object"
		ERR_CANT_OPEN_OBJ_SCRIPT_TEMPLATE:
			return "Can't open script template for new Popochiu object"
		ERR_CANT_CREATE_OBJ_SCRIPT:
			return "Can't create new Popochiu object's script file (.gd)"
		ERR_CANT_SAVE_OBJ_SCENE:
			return "Can't create new Popochiu object's scene (.tscn)"
		ERR_CANT_SAVE_OBJ_RESOURCE:
			return "Can't create new Popochiu object's resource (.tres)"
		ERR_ANIMATION_NOT_FOUND:
			return "Animation not found in target node"
		ERR_ANIMATION_ALREADY_EXISTS:
			return "Animation name collision in target node"
		ERR_ANIMATION_LIBRARY_NOT_FOUND:
			return "AnimationLibrary not found in target node"
		ERR_ANIMATION_PLAY_MODE_UNKNOWN:
			return "Animation play mode unknown"
		# Generic error message
		_:
			return "Unknown result code %d" % code
