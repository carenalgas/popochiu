# @popochiu-docs-category engine
class_name PopochiuSaveLoad
extends Resource
## Class that allows to save and load game data.
##
## Object state comes from [PopochiuGameState]. This class only reads and writes the save file and
## keeps the legacy flat save keys used by older Popochiu versions.
## 
## Thanks GDQuest for this! ↴↴↴
## https://github.com/GDQuest/godot-demos-2022/tree/main/save-game

# TODO: This could be in PopochiuGameSettings for devs to change the path
const SAVE_GAME_PATH := "user://save_%d.json"
# Legacy flat save key. Inventory now lives inside each character snapshot; this key is kept for
# save-file compatibility and will be removed in Popochiu 2.4.
const LEGACY_CHARACTER_INVENTORIES_KEY := "character_inventories"


#region Public #####################################################################################
func count_saves() -> int:
	var saves := 0
	
	for i in range(1, 5):
		if FileAccess.file_exists(SAVE_GAME_PATH % i):
			saves += 1
	
	return saves


func get_saves_descriptions() -> Dictionary:
	var saves := {}
	
	for i in range(1, 5):
		if FileAccess.file_exists(SAVE_GAME_PATH % i):
			var opened := FileAccess.open(SAVE_GAME_PATH % i, FileAccess.READ)
			if not opened:
				PopochiuLogHelper.print_error(
					"Could not open the file %s. Error code: %s" % [
						SAVE_GAME_PATH % i, opened.get_open_error()
					]
				)
				return {}

			var content := opened.get_as_text()
			opened.close()
			
			var json := JSON.new()
			json.parse(content)
			
			var parsed: Variant = json.data
			if not parsed is Dictionary:
				continue
			
			saves[i] = parsed.get("description", "")
	
	return saves


## Saves the current game state in [param slot] with [param description].
## Returns [code]true[/code] when the file is written.
func save_game(slot := 1, description := "") -> bool:
	var opened := FileAccess.open(SAVE_GAME_PATH % slot, FileAccess.WRITE)
	if not opened:
		PopochiuLogHelper.print_error(
			"Could not open the file %s. Error code: %s" % [
				SAVE_GAME_PATH % slot, opened.get_open_error()
			]
		)
		return false
	
	var game_state_snapshot := PopochiuEngineServices.e.game_state.get_snapshot()
	var character_inventories := _extract_character_inventories(game_state_snapshot)
	var player_name := ""
	if PopochiuEngineServices.c.player:
		player_name = PopochiuEngineServices.c.player.script_name

	var data := {
		description = description,
		player = {
			room = PopochiuEngineServices.r.current.script_name,
			# Legacy inventory format — kept for backward compatibility with older Popochiu versions.
			# New saves store inventory inside each character snapshot.
			inventory = character_inventories.get(player_name, []),
		},
	}
	data.merge(game_state_snapshot)
	
	if PopochiuEngineServices.c.player:
		data.player.id = player_name
		data.player.position = {
			x = PopochiuEngineServices.c.player.global_position.x,
			y = PopochiuEngineServices.c.player.global_position.y
		}
	
	# The flat key is kept only for save-file compatibility. Character snapshots carry the
	# authoritative inventory map.
	data[LEGACY_CHARACTER_INVENTORIES_KEY] = character_inventories
	
	# Write the JSON -------------------------------------------------------------------------------
	var json_string := JSON.stringify(data)
	opened.store_string(json_string)
	opened.close()
	
	return true


## Loads the game in [param slot] and returns its data, or an empty [Dictionary] when the file is
## missing or invalid. State restoration delegates to [PopochiuGameState.load_snapshot]; await this
## method to wait for the full restore.
func load_game(slot := 1) -> Dictionary:
	var loaded_data := _read_save_data(slot)
	if loaded_data.is_empty():
		return {}

	_merge_character_inventories(loaded_data)
	await PopochiuEngineServices.e.game_state.load_snapshot(loaded_data)

	return loaded_data


#endregion

#region Private ####################################################################################
func _read_save_data(slot: int) -> Dictionary:
	var opened := FileAccess.open(SAVE_GAME_PATH % slot, FileAccess.READ)
	if not opened:
		PopochiuLogHelper.print_error(
			"Could not open the file %s. Error code: %s" % [
				SAVE_GAME_PATH % slot, opened.get_open_error()
			]
		)
		return {}

	var content := opened.get_as_text()
	opened.close()

	var data := _parse_save_json(content, slot)
	if data.is_empty() or not _is_valid_save_data(data):
		return {}

	return data


func _parse_save_json(content: String, slot: int) -> Dictionary:
	var json := JSON.new()
	var error := json.parse(content)
	if error != OK:
		PopochiuLogHelper.print_error(
			"Could not parse save file %s: %s (line %d)." % [
				SAVE_GAME_PATH % slot,
				json.get_error_message(),
				json.get_error_line()
			]
		)
		return {}

	if not json.data is Dictionary:
		PopochiuLogHelper.print_error(
			"Save file %s is not a valid game snapshot." % (SAVE_GAME_PATH % slot)
		)
		return {}

	return json.data


func _is_valid_save_data(data: Dictionary) -> bool:
	var player: Variant = data.get("player", {})
	if not player is Dictionary:
		PopochiuLogHelper.print_error("Save file is missing player data.")
		return false

	var room: Variant = player.get("room", "")
	if not room is String or room.is_empty():
		PopochiuLogHelper.print_error("Save file is missing the player room.")
		return false

	return true


# Removes the character inventory map from the state snapshot and returns it for the legacy flat
# save key. The state snapshot keeps inventory per character; the file keeps the old key until the
# format can change.
func _extract_character_inventories(snapshot: Dictionary) -> Dictionary:
	var inventories := {}
	var characters: Variant = snapshot.get(PopochiuGameState.SNAPSHOT_CHARACTERS, {})
	if not characters is Dictionary:
		return inventories

	for character_name: String in characters:
		var character_snapshot: Variant = characters[character_name]
		if not character_snapshot is Dictionary:
			continue
		if not character_snapshot.has(PopochiuGameState.SNAPSHOT_CHARACTER_INVENTORY):
			continue

		inventories[character_name] = character_snapshot[
			PopochiuGameState.SNAPSHOT_CHARACTER_INVENTORY
		]
		character_snapshot.erase(PopochiuGameState.SNAPSHOT_CHARACTER_INVENTORY)

	return inventories


# Moves the legacy flat save key back into the character snapshots. Older saves also stored the
# player inventory under player.inventory; that shape is mapped too.
func _merge_character_inventories(data: Dictionary) -> void:
	var inventories: Variant = data.get(LEGACY_CHARACTER_INVENTORIES_KEY, {})
	var character_inventories := inventories if inventories is Dictionary else {}

	if character_inventories.is_empty():
		character_inventories = _build_legacy_player_inventories(data)

	if character_inventories.is_empty():
		return

	var characters: Variant = data.get(PopochiuGameState.SNAPSHOT_CHARACTERS, {})
	if not characters is Dictionary:
		characters = {}
		data[PopochiuGameState.SNAPSHOT_CHARACTERS] = characters

	for character_name: String in character_inventories:
		var character_snapshot: Variant = characters.get(character_name, {})
		if not character_snapshot is Dictionary:
			character_snapshot = {}

		character_snapshot[PopochiuGameState.SNAPSHOT_CHARACTER_INVENTORY] = (
			character_inventories[character_name]
		)
		characters[character_name] = character_snapshot

	data.erase(LEGACY_CHARACTER_INVENTORIES_KEY)


func _build_legacy_player_inventories(data: Dictionary) -> Dictionary:
	var player_data: Variant = data.get("player", {})
	if not player_data is Dictionary:
		return {}

	var entries: Variant = player_data.get("inventory", [])
	if not entries is Array or entries.is_empty():
		return {}

	var player_name := ""
	var saved_id: Variant = player_data.get("id", "")
	if saved_id is String:
		player_name = saved_id
	if player_name.is_empty() and is_instance_valid(PopochiuEngineServices.c.player):
		player_name = PopochiuEngineServices.c.player.script_name
	if player_name.is_empty():
		return {}

	return {player_name: entries}


#endregion
