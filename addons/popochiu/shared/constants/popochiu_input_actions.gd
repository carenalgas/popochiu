# @popochiu-docs-ignore-class
class_name PopochiuInputActions
extends RefCounted
## Input action names and default bindings registered in Project Settings by the editor plugin.

const INTERACT := 'popochiu-interact'
const LOOK := 'popochiu-look'
const SKIP := 'popochiu-skip'
const ACTIONS := [
	{
		name = INTERACT,
		button = MOUSE_BUTTON_LEFT
	},
	{
		name = LOOK,
		button = MOUSE_BUTTON_RIGHT
	},
	{
		name = SKIP,
		key = KEY_ESCAPE
	}
]
