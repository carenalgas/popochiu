@tool
class_name PopochiuEditorServices
extends RefCounted
# Owns shared editor service state independently of the plugin lifecycle.
# Editor-only; starts with the signal bus and hosts editor state moved in #672.

static var instance: PopochiuEditorServices

var signal_bus: PopochiuSignalBus = PopochiuSignalBus.new()


static func _static_init() -> void:
	instance = PopochiuEditorServices.new()
