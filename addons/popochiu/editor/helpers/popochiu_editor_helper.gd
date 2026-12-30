@tool
class_name PopochiuEditorHelper
extends RefCounted
# Temporary boundary shim for PopochiuTransitionLayer authoring; remove in #614 phase 3.

static func filesystem_scanned() -> void:
	await PopochiuEditorPathsHelper.filesystem_scanned()
