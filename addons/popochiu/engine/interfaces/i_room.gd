# @popochiu-docs-category game-scripts-interfaces
class_name PopochiuIRoom
extends Node
## Provides access to [PopochiuRoom] instances through the singleton [b]R[/b]
## (for example: [code]R.House.get_prop("Drawer")[/code]).
##
## Use this interface to access props, hotspots, regions and walkable areas in the current room,
## or to query data from other rooms. Room lookups are scoped to the queried room instance;
## accessing [code]R.<Room>[/code] queries that room even if it is not the current one.
##
## Capabilities include:
##
## - Access objects inside the current room.[br]
## - Read or store the state of any room.[br]
## - Change the current room.
##
## [b]Use examples:[/b]
## [codeblock]
## R.get_prop("Scissors").enabled = true # Get Scissors prop and make it visible
## R.Outside.is_raining # Access the is_raining property in the [i]Outside[/i] room
## [/codeblock]

## Provides access to the current [PopochiuRoom].
var current: PopochiuRoom = null : set = set_current

var _detached_room_instances := {}
var _use_transition_on_room_change := true
# Stores characters that should be transferred to the target room when following across rooms.
# Each entry is a dictionary: { character: PopochiuCharacter, followed_script_name: String, offset: Vector2 }
var _pending_cross_room_followers := []


#region Godot ######################################################################################
func _init() -> void:
	if not Engine.has_singleton(&"R"):
		Engine.register_singleton(&"R", self)


#endregion

#region Public #####################################################################################
## Retrieves the [PopochiuProp] with a [member PopochiuClickable.script_name] matching
## [param prop_name].
func get_prop(prop_name: String) -> PopochiuProp:
	return current.get_prop(prop_name)


## Retrieves the [PopochiuHotspot] with a [member PopochiuClickable.script_name] matching
## [param hotspot_name].
func get_hotspot(hotspot_name: String) -> PopochiuHotspot:
	return current.get_hotspot(hotspot_name)


## Retrieves the [PopochiuRegion] with a [member PopochiuRegion.script_name] matching
## [param region_name].
func get_region(region_name: String) -> PopochiuRegion:
	return current.get_region(region_name)


## Retrieves the [PopochiuWalkableArea] with a [member PopochiuWalkableArea.script_name] matching
## [param walkable_area_name].
func get_walkable_area(walkable_area_name: String) -> PopochiuWalkableArea:
	return current.get_walkable_area(walkable_area_name)


## Retrieves the [Marker2D] with a [member Node.name] matching [param marker_name].
func get_marker(marker_name: String) -> Marker2D:
	return current.get_marker(marker_name)


## Retrieves the [b]global position[/b] of the [Marker2D] with a [member Node.name] matching
## [param marker_name].
func get_marker_position(marker_name: String) -> Vector2:
	return current.get_marker_position(marker_name)


## Returns all the [PopochiuProp]s in the room.
func get_props() -> Array:
	return current.get_props()


## Returns all the [PopochiuHotspot]s in the room.
func get_hotspots() -> Array:
	return current.get_hotspots()


## Returns all the [PopochiuRegion]s in the room.
func get_regions() -> Array:
	return current.get_regions()


## Returns all the [PopochiuWalkableArea]s in the room.
func get_walkable_areas() -> Array:
	return current.get_walkable_areas()


## Returns all the [Marker2D]s in the room.
func get_markers() -> Array:
	return current.get_markers()


## Returns an [Array] with all the [PopochiuCharacter]s in the current room.
func get_characters() -> Array[PopochiuCharacter]:
	var characters: Array[PopochiuCharacter] = []
	characters.assign(current.get_characters())
	return characters


## Returns the number of [PopochiuCharacter]s in the current room.
func get_characters_count() -> int:
	return current.get_characters_count()


## Returns the runtime instance of the [PopochiuRoom] identified by [param script_name], or
## [code]null[/code] if it cannot be found.[br]
## Rooms instantiated this way restore their room-level custom properties and
## [member PopochiuRoom.visited_times] from the stored snapshot.
##
## Used by [b]res://game/autoloads/r.gd[/b] to instantiate room variables at runtime for
## autocompletion.
func get_runtime_room(script_name: String) -> PopochiuRoom:
	var room: PopochiuRoom = null

	if _detached_room_instances.has(script_name):
		room = _detached_room_instances[script_name]
	else:
		room = get_instance(script_name)

		if room:
			if room == current:
				return room

			_detached_room_instances[room.script_name] = room
			_game_state().track_detached_room(room)

	return room


## Instantiates and returns the [PopochiuRoom] scene referenced by [param script_name] from
## project data. Logs an error and returns [code]null[/code] if not found.
func get_instance(script_name: String) -> PopochiuRoom:
	# Fix #328 by returning the instance of the current room if it matches the instance that the
	# plugin is looking for
	if is_instance_valid(current) and current.script_name == script_name:
		return current

	var scene_path: String = PopochiuData.get_object_scene_path("rooms", script_name)

	if scene_path.is_empty():
		PopochiuLogHelper.print_error("Room [b]%s[/b] doesn't exist in the project" % script_name)
		return null

	var room: PopochiuRoom = (load(scene_path) as PackedScene).instantiate()

	return room


## Clears all the [PopochiuRoom] instances to free memory and orphan children.[br]
## Detached room-level state is merged into its snapshot before the instances are freed.
func clear_instances() -> void:
	_game_state().capture_detached_rooms()

	for room_name: String in _detached_room_instances:
		var room: PopochiuRoom = _detached_room_instances[room_name]
		room.free()

	_detached_room_instances.clear()


## Loads the room identified by [param script_name].
## [param use_transition] triggers a fade out before loading and a fade in after the room is ready.
## The actual transition may be different from fading and is defined in project settings.
## If [param store_state] is [code]true[/code], the current room state will be stored in memory.
## [param ignore_change] is used internally to skip the scene change (e.g. when initializing in the
## editor). Don't use it unless you know what you are doing.
func goto_room(
	script_name := "",
	use_transition := true,
	store_state := true,
	ignore_change := false
) -> void:
	if not PopochiuEngineServices.e.in_room: return

	PopochiuEngineServices.e.in_room = false
	PopochiuEngineServices.g.block()

	_use_transition_on_room_change = use_transition
	# Never fade the TL in, if we are entering the first room at game start
	if use_transition and Engine.get_process_frames() > 0:
		await PopochiuEngineServices.t.play_transition(
			PopochiuProjectSettings.get_tl_default_room_transition(),
			PopochiuProjectSettings.get_tl_room_transition_duration(),
			PopochiuProjectSettings.get_tl_room_transition_mode_leave()
		)
	elif Engine.get_process_frames() > 0:
		PopochiuEngineServices.t.show_curtain()

	# Prevent the GUI from showing info coming from the previous room
	PopochiuEngineServices.g.show_hover_text()
	PopochiuEngineServices.cursor.show_cursor()

	if is_instance_valid(PopochiuEngineServices.c.player) and Engine.get_process_frames() > 0:
		PopochiuEngineServices.c.player.last_room = current.script_name

	# Collect characters that should follow across rooms before saving state.
	# This must happen before save_children_states() so followers are excluded from source room.
	if Engine.get_process_frames() > 0:
		_collect_cross_room_followers()

	# Store the room state
	if store_state:
		_game_state().capture_room(current)
	else:
		_game_state().mark_room_unloaded(current.script_name)

	# Remove PopochiuCharacter nodes from the room so they are not deleted
	if Engine.get_process_frames() > 0:
		current.exit_room()

	# Reset camera config
	PopochiuEngineServices.e.camera.restore_default_limits()

	if ignore_change:
		return

	var rp: String = PopochiuData.get_object_scene_path("rooms", script_name)
	if rp.is_empty():
		PopochiuLogHelper.print_error(
			"Can't go to room [b]%s[/b] because it doesn't exist" % script_name
		)
		return

	if Engine.get_process_frames() == 0:
		await get_tree().process_frame

	clear_instances()

	PopochiuEngineServices.e.clear_hovered()
	PopochiuEngineServices.e.get_tree().change_scene_to_file(rp)


## Called when the loaded [param room] is ready ([method Node._ready]).
func room_readied(room: PopochiuRoom) -> void:
	if not is_instance_valid(current):
		current = room

	# When running from the Editor the first time, use goto_room
	if Engine.get_process_frames() == 0:
		await get_tree().process_frame
		PopochiuEngineServices.e.in_room = true

		# Calling this will make the camera be set to its default values and will store the state of
		# the main room (the last parameter will prevent Popochiu from changing the scene to the
		# same that is already loaded).
		# Also, use the transition layer to fade in the room, if the setting is enabled.
		await goto_room(room.script_name, PopochiuEngineServices.e.settings.show_tl_in_first_room, true, true)

	# Make the camera be ready for the room
	current.setup_camera()

	var game_state := _game_state()
	if not game_state.has_room_snapshot(room.script_name):
		game_state.apply_partial_room_snapshot(current)
		game_state.capture_room(current)

	# Update the core state
	if PopochiuEngineServices.e.loaded_game:
		PopochiuEngineServices.c.player = PopochiuEngineServices.c.get_character(PopochiuEngineServices.e.loaded_game.player.id)

	current.clean_characters()
	game_state.apply_room_snapshot(current)

	if not PopochiuEngineServices.e.loaded_game:
		current.visited_times += 1

	# If the room must have the player character but it is not part of its $Characters node, then
	# add the PopochiuCharacter to the room
	if (
		current.has_player
		and is_instance_valid(PopochiuEngineServices.c.player)
		and not current.has_character(PopochiuEngineServices.c.player.script_name)
	):
		current.add_character(PopochiuEngineServices.c.player)
		# Place the PC in the middle of the room
		PopochiuEngineServices.c.player.position = Vector2(PopochiuEngineServices.e.width, PopochiuEngineServices.e.height) / 2.0
		await PopochiuEngineServices.c.player.idle()

	await current._on_room_entered()

	# Add characters that followed across rooms AFTER _on_room_entered() so the followed
	# character (e.g., player) is already at their final position set by the room script.
	_add_cross_room_followers()

	if PopochiuEngineServices.e.loaded_game:
		PopochiuEngineServices.c.player.global_position = Vector2(
			PopochiuEngineServices.e.loaded_game.player.position.x,
			PopochiuEngineServices.e.loaded_game.player.position.y
		)

	if _use_transition_on_room_change:
		await PopochiuEngineServices.t.play_transition(
			PopochiuProjectSettings.get_tl_default_room_transition(),
			PopochiuProjectSettings.get_tl_room_transition_duration(),
			PopochiuProjectSettings.get_tl_room_transition_mode_enter()
		)

		await PopochiuEngineServices.e.wait(0.3)
	else:
		PopochiuEngineServices.t.hide_curtain()
		await get_tree().process_frame

	if not current.hide_gui:
		PopochiuEngineServices.g.unblock()

	if PopochiuEngineServices.e.hovered:
		PopochiuEngineServices.g.mouse_entered_clickable.emit(PopochiuEngineServices.e.hovered)

	PopochiuEngineServices.e.in_room = true

	var was_loaded := not PopochiuEngineServices.e.loaded_game.is_empty()

	if PopochiuEngineServices.e.loaded_game:
		PopochiuEngineServices.e.game_loaded.emit(PopochiuEngineServices.e.loaded_game)
		await PopochiuEngineServices.g.load_feedback_finished

		PopochiuEngineServices.e.loaded_game = {}

	# This enables the room to listen input events
	current.is_current = true

	if was_loaded:
		await current._on_restore_from_savegame()
	else:
		await current._on_room_transition_finished()


#endregion

#region SetGet #####################################################################################
func set_current(value: PopochiuRoom) -> void:
	# Set the current room. If the room is not in the scene tree, load it via [method goto_room].
	if not value.is_inside_tree():
		goto_room(value.script_name)
	else:
		current = value


#endregion


#region Private ####################################################################################
func _game_state() -> PopochiuGameState:
	return PopochiuEngineServices.e.game_state


# Collects characters that should follow across rooms.
# Iterates through characters in the current room and identifies those with follow_character_outside_room
# enabled and a valid _current_followed_character. Builds chain recursively and orders result
# so followed characters come before their followers.
func _collect_cross_room_followers() -> void:
	_pending_cross_room_followers.clear()

	if not is_instance_valid(current):
		return

	# Get all characters currently in the room
	var characters_in_room := current.get_characters()
	if characters_in_room.is_empty():
		return

	# Build a map of who follows whom for chain detection
	var follower_map := {}  # followed_script_name -> Array of followers
	for chr: PopochiuCharacter in characters_in_room:
		if (
			chr.follow_character_outside_room
			and is_instance_valid(chr._current_followed_character)
			and chr != PopochiuEngineServices.c.player  # Player character doesn't auto-follow
		):
			var followed_name: String = chr._current_followed_character.script_name
			if not follower_map.has(followed_name):
				follower_map[followed_name] = []
			follower_map[followed_name].append(chr)

	if follower_map.is_empty():
		return

	# Find the root of the follow chain (the character being followed who isn't following anyone
	# with follow_character_outside_room, or is the player)
	var roots: Array[String] = []
	for followed_name: String in follower_map:
		var followed_chr: PopochiuCharacter = PopochiuEngineServices.c.get_character(followed_name)
		if not is_instance_valid(followed_chr):
			continue
		# A root is a character who is followed but either:
		# - Is the player
		# - Doesn't have follow_character_outside_room enabled
		# - Isn't following anyone in the room
		var is_root: bool = (
			followed_chr == PopochiuEngineServices.c.player
			or not followed_chr.follow_character_outside_room
			or not is_instance_valid(followed_chr._current_followed_character)
		)
		if is_root:
			roots.append(followed_name)

	# Process chains starting from roots, adding followers in order (followed first, then followers)
	var processed := {}
	for root_name in roots:
		_collect_followers_recursive(root_name, follower_map, processed)

	# Remove collected followers from the current room so they won't be saved in source room state
	for entry in _pending_cross_room_followers:
		var follower: PopochiuCharacter = entry.character
		if current.has_character(follower.script_name):
			current.remove_character(follower)


# Recursively collects followers in the correct order (followed characters before their followers).
func _collect_followers_recursive(
	followed_name: String,
	follower_map: Dictionary,
	processed: Dictionary
) -> void:
	if not follower_map.has(followed_name):
		return

	for follower: PopochiuCharacter in follower_map[followed_name]:
		if processed.has(follower.script_name):
			continue

		processed[follower.script_name] = true

		# Store the follower info
		_pending_cross_room_followers.append({
			"character": follower,
			"followed_script_name": followed_name,
			"offset": follower.follow_character_offset
		})

		# Recursively process anyone following this follower
		_collect_followers_recursive(follower.script_name, follower_map, processed)


# Adds characters that followed across rooms to the current room.
# Positions them relative to their followed character and re-establishes the follow link.
func _add_cross_room_followers() -> void:
	if _pending_cross_room_followers.is_empty():
		return

	for entry: Dictionary in _pending_cross_room_followers:
		var follower: PopochiuCharacter = entry.character
		var followed_name: String = entry.followed_script_name
		var offset: Vector2 = entry.offset

		# Get the followed character (should already be in the room)
		var followed := PopochiuEngineServices.c.get_character(followed_name)
		if not is_instance_valid(followed):
			PopochiuLogHelper.print_warning(
				"Cross-room follower '%s' could not find followed character '%s'" %
				[follower.script_name, followed_name]
			)
			continue

		# Add the follower to the room first
		if not current.has_character(follower.script_name):
			current.add_character(follower)

		# Stop any ongoing movement before repositioning
		follower.stop_walking()

		# Position the follower relative to the followed character AFTER add_character(),
		# because add_character() calls update_position() which would overwrite with the
		# stale _buffered_position from the previous room.
		var target_position: Vector2 = followed.position + offset
		follower.position = target_position
		# Sync the buffered position so it doesn't jump back when movement starts
		follower.sync_buffered_position()

		# Re-establish the follow link
		follower.start_following_character(followed)

	_pending_cross_room_followers.clear()

#endregion
