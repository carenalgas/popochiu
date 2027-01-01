class_name PopochiuGUIInfo
extends Resource
# Metadata for a GUI template shown in the setup popup.
# Data holder only; template copying lives in PopochiuEditorServices.gui_templates.

enum GUITargetRes {
	LOW_RESOLUTION,
	HIGH_RESOLUTION,
}

@export var title := ""
@export_multiline var description := ""
@export var icon: Texture
@export var target_resolution: GUITargetRes
