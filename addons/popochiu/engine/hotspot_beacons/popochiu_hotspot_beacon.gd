# @popochiu-docs-ignore-class
class_name PopochiuHotspotBeacon
extends AnimatedSprite2D
## Runtime sprite shown over a [PopochiuClickable] while hotspot beacons are revealed.
##
## Instances are created by [PopochiuHotspotBeacons] from the GUI catalog or the built-in
## default animation and follow their clickable every frame.

const DEFAULT_ANIMATION := &"default"

var _clickable_ref: WeakRef = null


#region Public #####################################################################################
## Sets up this beacon for [param clickable]. When [param source] is provided its frames and
## visual properties are copied, otherwise [param frames] are used as the fallback animation.
func setup(
	clickable: PopochiuClickable,
	source: AnimatedSprite2D = null,
	frames: SpriteFrames = null
) -> void:
	_clickable_ref = weakref(clickable)

	if source != null:
		sprite_frames = source.sprite_frames
		centered = source.centered
		offset = source.offset
		scale = source.scale
		rotation = source.rotation
		modulate = source.modulate
		self_modulate = source.self_modulate
		flip_h = source.flip_h
		flip_v = source.flip_v
		speed_scale = source.speed_scale
	elif frames != null:
		sprite_frames = frames

	_play_animation(source)


## Updates the screen position and visibility of this beacon. [param canvas_transform] converts
## room coordinates to viewport coordinates (camera included).
func update_beacon(canvas_transform: Transform2D) -> void:
	var clickable := get_clickable()

	if clickable == null:
		hide()
		return

	visible = (
		clickable.is_enabled()
		and clickable.is_inside_tree()
		and clickable.is_visible_in_tree()
	)

	if not visible:
		return

	position = canvas_transform * clickable.to_global(clickable.hotspot_beacon_pos)


## Returns the [PopochiuClickable] this beacon belongs to, or [code]null[/code] if it was freed.
func get_clickable() -> PopochiuClickable:
	if _clickable_ref == null:
		return null

	var clickable := _clickable_ref.get_ref() as PopochiuClickable
	return clickable if is_instance_valid(clickable) else null


#endregion

#region Private ####################################################################################
func _play_animation(source: AnimatedSprite2D) -> void:
	if sprite_frames == null:
		return

	if source != null and sprite_frames.has_animation(source.animation):
		play(source.animation)
		return

	if sprite_frames.has_animation(DEFAULT_ANIMATION):
		play(DEFAULT_ANIMATION)
	elif not sprite_frames.get_animation_names().is_empty():
		play(sprite_frames.get_animation_names()[0])


#endregion
