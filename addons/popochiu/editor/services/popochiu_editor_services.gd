@tool
class_name PopochiuEditorServices
extends RefCounted
# Owns shared editor service state independently of the plugin lifecycle.
# Editor-only; PopochiuPlugin sets and clears lifecycle references while the services keep their
# own transient state.

static var signal_bus: PopochiuSignalBus = PopochiuSignalBus.new()
static var project: PopochiuProject = PopochiuProject.new()
static var gui_templates: PopochiuGuiTemplatesService = PopochiuGuiTemplatesService.new()
static var migrations: PopochiuMigrationsService = PopochiuMigrationsService.new()

static var dock: Panel = null
static var undo_redo: EditorUndoRedoManager = null
static var setup_dialog: ConfirmationDialog = null


static func clear_plugin_state() -> void:
	dock = null
	undo_redo = null
	setup_dialog = null
	gui_templates.reset()
	migrations.reset()
