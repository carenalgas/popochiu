@tool
class_name PopochiuEditorServices
extends RefCounted
# Owns shared editor service state independently of the plugin lifecycle.
# Editor-only; starts with the signal bus and hosts editor state moved in #672.

static var signal_bus: PopochiuSignalBus = PopochiuSignalBus.new()
static var project: PopochiuProject = PopochiuProject.new()
