# @popochiu-docs-ignore-class
@tool
class_name PopochiuEngineServices
extends RefCounted
## Exposes engine singleton accessors to addon scripts.
##
## Owns only the singleton accessors and their lazy fallback instances. Does not provide
## utility functions; use [PopochiuUtilsHelper], [PopochiuInputHelper] or [PopochiuLogHelper].

static var e: Popochiu = null:
	get = get_popochiu
static var r: PopochiuIRoom = null:
	get = get_iroom
static var c: PopochiuICharacter = null:
	get = get_icharacter
static var i: PopochiuIInventory = null:
	get = get_iinventory
static var d: PopochiuIDialog = null:
	get = get_idialog
static var a: PopochiuIAudio = null:
	get = get_iaudio
static var g: PopochiuIGraphicInterface = null:
	get = get_igraphic_interface
static var t: PopochiuITransitionLayer = null:
	get = get_itransition_layer
static var cursor: PopochiuCursor = null:
	get = get_popochiu_cursor
static var globals: Node = null:
	get = get_popochiu_globals


#region SetGet #####################################################################################
static func get_popochiu() -> Popochiu:
	if not is_instance_valid(e):
		if Engine.get_singleton(&"E"):
			e = Engine.get_singleton(&"E")
		else:
			e = Popochiu.new()
	return e


static func get_iroom() -> PopochiuIRoom:
	if not is_instance_valid(r):
		if Engine.get_singleton(&"R"):
			r = Engine.get_singleton(&"R")
		else:
			r = PopochiuIRoom.new()
	return r


static func get_icharacter() -> PopochiuICharacter:
	if not is_instance_valid(c):
		if Engine.get_singleton(&"C"):
			c = Engine.get_singleton(&"C")
		else:
			c = PopochiuICharacter.new()
	return c


static func get_iinventory() -> PopochiuIInventory:
	if not is_instance_valid(i):
		if Engine.get_singleton(&"I"):
			i = Engine.get_singleton(&"I")
		else:
			i = PopochiuIInventory.new()
	return i


static func get_idialog() -> PopochiuIDialog:
	if not is_instance_valid(d):
		if Engine.get_singleton(&"D"):
			d = Engine.get_singleton(&"D")
		else:
			d = PopochiuIDialog.new()
	return d


static func get_iaudio() -> PopochiuIAudio:
	if not is_instance_valid(a):
		if Engine.get_singleton(&"A"):
			a = Engine.get_singleton(&"A")
		else:
			a = PopochiuIAudio.new()
	return a


static func get_igraphic_interface() -> PopochiuIGraphicInterface:
	if not is_instance_valid(g):
		if Engine.get_singleton(&"G"):
			g = Engine.get_singleton(&"G")
		else:
			g = PopochiuIGraphicInterface.new()
	return g


static func get_itransition_layer() -> PopochiuITransitionLayer:
	if not is_instance_valid(t):
		if Engine.get_singleton(&"T"):
			t = Engine.get_singleton(&"T")
		else:
			t = PopochiuITransitionLayer.new()
	return t


static func get_popochiu_cursor() -> PopochiuCursor:
	if not is_instance_valid(cursor):
		if Engine.get_singleton(&"Cursor"):
			cursor = Engine.get_singleton(&"Cursor")
		else:
			cursor = PopochiuCursor.new()
	return cursor


static func get_popochiu_globals() -> Node:
	if not is_instance_valid(globals):
		globals = e.get_node("/root/Globals")
	return globals


#endregion
