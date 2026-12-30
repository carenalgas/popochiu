# @popochiu-docs-ignore-class
extends GridContainer

const MIN_VOLUME := -30
const MUTE_VOLUME := -70

## Determines whether only the Master bus is displayed.
@export var show_master_only := false
## Specifies whether labels are displayed in front of each volume slider.
@export var show_labels := true

var dflt_volumes := {}


#region Godot ######################################################################################
func _ready() -> void:
	# Connect to AudioManager ready signal
	PopochiuEngineServices.e.am.ready.connect(_on_audio_manager_ready)


#endregion

#region Public #####################################################################################
func update_sliders() -> void:
	for slider in $SlidersContainer.get_children():
		if not slider.has_meta("bus_name"): continue
		
		var bus_name: String = slider.get_meta("bus_name")
		
		slider.value = PopochiuEngineServices.e.am.volume_settings[bus_name]
		dflt_volumes[bus_name] = slider.value


func restore_last_volumes() -> void:
	for slider in $SlidersContainer.get_children():
		if not slider.has_meta("bus_name"): continue
		
		var bus_name: String = slider.get_meta("bus_name")
		PopochiuEngineServices.e.am.set_bus_volume_db(bus_name, dflt_volumes[bus_name])


#endregion

#region Private ####################################################################################
func _on_audio_manager_ready() -> void:
	PopochiuEngineServices.e.am.load_sound_settings()
	
	# Build sound settings UI
	for bus_idx in range(AudioServer.get_bus_count()):
		var bus_name := AudioServer.get_bus_name(bus_idx)
		
		if show_master_only and bus_idx > 0:
			continue
		
		if show_labels:
			# Create the label for the slider
			var label := Label.new()
			label.text = bus_name
			$ChannelsContainer.add_child(label)
		
		# Create the node that will allow players to modify buses volumes
		var slider = HSlider.new()
		slider.min_value = MIN_VOLUME
		slider.max_value = 0
		slider.value = PopochiuEngineServices.e.am.volume_settings[bus_name]
		slider.texture_filter = (
			CanvasItem.TEXTURE_FILTER_NEAREST if PopochiuEngineServices.e.settings.is_pixel_art_game
			else CanvasItem.TEXTURE_FILTER_LINEAR
		)
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.size_flags_vertical = Control.SIZE_EXPAND_FILL
		slider.custom_minimum_size.x = 120.0
		slider.set_meta("bus_name", bus_name)
		slider.value_changed.connect(_on_volume_slider_changed.bind(bus_name))
		$SlidersContainer.add_child(slider)


# Called when a volume slider changes. It will update the volume of the [param bus_name_param] bus
# to [param value]. If the volume is set below or equal to the minimum volume, it will mute the bus.
func _on_volume_slider_changed(value: float, bus_name_param: String) -> void:
	if value > MIN_VOLUME:
		PopochiuEngineServices.e.am.set_bus_volume_db(bus_name_param, value)
	else:
		PopochiuEngineServices.e.am.set_bus_volume_db(bus_name_param, MUTE_VOLUME)


#endregion
