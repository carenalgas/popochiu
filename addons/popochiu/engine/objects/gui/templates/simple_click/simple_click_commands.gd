# @popochiu-docs-category game-user-interface
class_name SimpleClickCommands
extends PopochiuCommands
## Defines the commands and fallback methods for the 2-click Context-sensitive GUI.
##
## In this GUI, players interact with objects in the game based on the clicked mouse button.
## Usually, the left click is used to INTERACT with objects, while the RIGHT click is used to
## EXAMINE objects. This behavior is based on the one used in Beneath A Steel Sky and Broken Sword.


#region Public #####################################################################################
## Called by [Popochiu] when a command doesn't have an associated method.
func fallback() -> void:
	if is_instance_valid(PopochiuSingletons.e.clicked):
		if PopochiuSingletons.e.clicked.last_click_button == MOUSE_BUTTON_LEFT:
			await click_clickable()
		elif PopochiuSingletons.e.clicked.last_click_button == MOUSE_BUTTON_RIGHT:
			await right_click_clickable()
		else:
			await RenderingServer.frame_post_draw
	
	if is_instance_valid(PopochiuSingletons.i.clicked):
		if PopochiuSingletons.i.clicked.last_click_button == MOUSE_BUTTON_LEFT:
			await click_inventory_item()
		elif PopochiuSingletons.i.clicked.last_click_button == MOUSE_BUTTON_RIGHT:
			await right_click_inventory_item()
		else:
			await RenderingServer.frame_post_draw


## Called when players click (LMB) a [PopochiuClickable].
func click_clickable() -> void:
	if PopochiuSingletons.i.active:
		await PopochiuSingletons.g.show_system_text("Can't USE %s with %s", [
			PopochiuSingletons.i.active.description, PopochiuSingletons.e.clicked.description
		])
	else:
		await PopochiuSingletons.g.show_system_text("Can't INTERACT with it")


## Called when players right click (RMB) a [PopochiuClickable].
func right_click_clickable() -> void:
	await PopochiuSingletons.g.show_system_text("Can't EXAMINE it")


## Called when players click (left mouse button) a [PopochiuInventoryItem].
func click_inventory_item() -> void:
	if PopochiuSingletons.i.active and PopochiuSingletons.i.active != PopochiuSingletons.i.clicked:
		await PopochiuSingletons.g.show_system_text("Can't USE %s with %s", [
			PopochiuSingletons.i.active.description, PopochiuSingletons.i.clicked.description
		])
	else:
		PopochiuSingletons.i.clicked.set_active()


## Called when players right click (right mouse button) a [PopochiuInventoryItem].
func right_click_inventory_item() -> void:
	await PopochiuSingletons.g.show_system_text('Nothing to see in this item')


#endregion
