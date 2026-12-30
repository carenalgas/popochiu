# @popochiu-docs-ignore-class
@tool
class_name PopochiuUtilsHelper
extends RefCounted
## Static utility functions used by addon scripts.
##
## Holds stateless helpers only; singleton access lives in [PopochiuEngineServices], input
## predicates in [PopochiuInputHelper] and logging in [PopochiuLogHelper].


#region Public #####################################################################################
## Used by the GUI to get the position of [param node] in the scene transformed to the space of the
## [CanvasLayer] where it is is rendered.
static func get_screen_coords_for(node: Node, offset: Vector2 = Vector2.ZERO) -> Vector2:
	return node.get_viewport().canvas_transform * (node.get_global_position() + offset)


## Gets a random index from [param array].
static func get_random_array_idx(array: Array) -> int:
	randomize()
	var idx := randi() % array.size()

	return idx


## Compares the name of files [param a] and [param b] to check which one comes first in alphabetical
## order.
static func sort_by_file_name(a: String, b: String) -> bool:
	if a.get_file() < b.get_file():
		return true
	return false


## Overrides the font [param font_name] in [param node] by [param font].
static func override_font(node: Control, font_name: String, font: Font) -> void:
	node.add_theme_font_override(font_name, font)


## For each element in [param array] calls [param callback] passing the element as a parameter. If
## any of the calls returns [code]true[/code], then this function returns [code]true[/code],
## otherwise [code]false[/code] is returned.
##
## This is an alternate version for [method Array.any] that doesn't stops execution even when one
## of the results is [code]true[/code].
static func any_exhaustive(array: Array, callback: Callable) -> bool:
	var any_updated := false
	for element in array:
		var updated: bool = callback.call(element)
		if updated:
			any_updated = true
	return any_updated


## Returns a [Vector2] with the values of [param source]. If it is a [String], it will be unpacked
## using a regular expression. If it is a [Dictionary], it's [code]x[/code] and [code]y[/code] keys
## will be used. If it is a [Vector2], it will be returned as is. Otherwise [constant Vector2.ZERO]
## is returned.
static func unpack_vector_2(source) -> Vector2:
	if source is Dictionary:
		return Vector2(source.x, source.y)
	elif source is String:
		var regex = RegEx.new()
		regex.compile(r'(Vector2\(|\()\s*(?<x>-?\d+)\s*,\s*(?<y>-?\d+)\s*\)')
		var result := regex.search(source)
		if result:
			return Vector2(float(result.get_string("x")), float(result.get_string("y")))
	elif source is Vector2:
		return source
	return Vector2.ZERO


#endregion
