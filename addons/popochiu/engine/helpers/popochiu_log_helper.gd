# @popochiu-docs-ignore-class
@tool
class_name PopochiuLogHelper
extends RefCounted
## Prints Popochiu console messages and deprecation warnings.
##
## Owns message styling and deduplicates deprecation notices per session. Does not own input
## predicates or utility functions.

static var _warned_deprecations := {}


#region Public #####################################################################################
## Prints [param msg] with Popochiu's error style.
static func print_error(msg: String) -> void:
	print_rich("[bgcolor=c46c71][color=ffffff][b][Popochiu][/b] %s[/color][/bgcolor]" % msg)


## Prints [param msg] with Popochiu's warning style.
static func print_warning(msg: String) -> void:
	print_rich("[bgcolor=edf171][color=000000][b][Popochiu][/b] %s[/color][/bgcolor]" % msg)


## Prints [param msg] with Popochiu's normal style.
static func print_normal(msg: String) -> void:
	print_rich("[bgcolor=75cec8][color=000000][b][Popochiu][/b] %s[/color][/bgcolor]" % msg)


## Prints a deprecation warning for [param old_name] at most once per session, pointing to
## [param new_name].
static func warn_deprecated(old_name: String, new_name: String) -> void:
	if _warned_deprecations.has(old_name):
		return

	_warned_deprecations[old_name] = true
	print_warning("%s() is deprecated. Use %s() instead." % [old_name, new_name])


#endregion
