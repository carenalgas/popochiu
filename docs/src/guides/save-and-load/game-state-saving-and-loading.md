---
weight: 3051
title: "Saving and Loading the Game State"
---

# Saving and loading the game state

Popochiu can write the player's progress to a JSON file and restore it later. You do not need to collect the state of rooms, objects, characters, or dialogs yourself: `E.save_game()` takes one snapshot of the whole game, and `E.load_game()` puts it back.

## Saving your game

```gdscript
# Save in slot 1 with a description shown in load menus.
E.save_game(1, "Before the final puzzle")

# Load slot 1.
E.load_game(1)
```

Use `E.has_save()` to check whether any save exists, `E.saves_count()` to count them, and `E.get_saves_descriptions()` to get a `{slot_number: description}` dictionary for a load menu.

Saves are written to `user://save_1.json` through `user://save_4.json`. The `game_saved` and `game_loaded` signals are emitted after the operation.

## What Popochiu saves for you

Popochiu saves the persistent state of the game objects:

- rooms, including props, hotspots, regions, and walkable areas;
- characters, including their custom properties, transform, facing, and room membership;
- inventory items and each character's inventory;
- dialogs, including option flags and custom data;
- `Globals` public properties;
- the player's current room and position.

While a room is loaded, its scene is the source of truth. When the game is saved, Popochiu merges live rooms with the snapshots of rooms that are not loaded. When the game is loaded, the stored snapshot is applied to the scene as it comes back.

## Saving custom state

Add the properties you want to persist to the object script. Popochiu saves `bool`, `int`, `float`, and `String` values automatically, along with `Array` and `Dictionary` values that contain only those types. Other types, such as `Vector2`, `Color`, or `Resource`, are not saved automatically and need custom logic.

```gdscript
# room_living_room.gd
extends PopochiuRoom

var door_unlocked := false
var times_knocked := 0
```

For complex types, add `on_save()` and `on_load()` to the object script:

```gdscript
# room_living_room.gd
extends PopochiuRoom

var secret_door_position := Vector2.ZERO

func on_save() -> Dictionary:
	return {
		"secret_door_position": {
			"x": secret_door_position.x,
			"y": secret_door_position.y,
		},
	}

func on_load(data: Dictionary) -> void:
	var position: Dictionary = data.get("secret_door_position", {})
	secret_door_position = Vector2(
		position.get("x", 0.0),
		position.get("y", 0.0)
	)
```

### Type your persistent variables

Only typed variables are saved. An untyped variable is a `Variant`, and Popochiu cannot tell which type it should restore.

**Good**:

```{.gdscript .code-example-good}
# Explicitly typed: saved and restored.
var door_unlocked: bool = false
```

**Also good**:

```{.gdscript .code-example-good}
# Type inferred from the value: saved and restored.
var door_unlocked := false
```

**Bad**:

```{.gdscript .code-example-bad}
# Untyped Variant: not persisted.
var door_unlocked = false
```

!!! warning "Watch the Output panel"
    When you save a script that declares untyped persistent variables, the editor reports them in the **Output** panel. Fix the warning with `:=` or an explicit type.

## What about dialogs?

A dialog is a `.tres` resource, not a scene, that defines its options. Popochiu does not save the resource file itself; it saves the dialog's runtime state, such as which options were used, how many times, and custom data. Use `_on_save()` and `_on_load()` in the dialog script for custom dialog data:

```gdscript
# dialog_bartender.gd
extends PopochiuDialog

var trust := 0

func _on_save() -> Dictionary:
	return {"trust": trust}

func _on_load(data: Dictionary) -> void:
	trust = int(data.get("trust", 0))
```

## What about Globals?

Safe-type properties on `Globals` are saved automatically. For complex data, add the public `on_save()` and `on_load()` methods to `res://game/popochiu_globals.gd`. They are part of the same `E.game_state` snapshot as rooms, characters, items, and dialogs.

## Compatibility with older saves

!!! warning "Since Popochiu 2.3"
    Older Popochiu versions stored object state in separate `*_state` resources and exposed it through `R.rooms_states`, `C.characters_states`, and `I.items_states`. Those containers are gone. Saves created with older versions still load: Popochiu maps their room, character, inventory item, dialog, and `Globals` sections into the current state snapshot.

A few limits are worth knowing:

- properties removed from a script are ignored when loading;
- untyped custom variables are not restored;
- rooms, characters, items, or dialogs that no longer exist in the project are skipped with a warning;
- a malformed save file fails entirely with an explicit error instead of loading partially.

!!! info "A note on the internals"
    Popochiu 2.2.0 moved inventory ownership into the `PopochiuCharacter` class to harden support for per-character inventories. The save file still stores inventories in a separate key for compatibility with previous releases, and the older `player.inventory` array is still accepted when loading. The save format will change in Popochiu 2.4.

## Under the hood

!!! info "For the curious"
    `E.game_state.get_snapshot()` builds the full save snapshot from live and stored objects. `PopochiuSaveLoad` only reads and writes the JSON file and keeps the legacy save keys for compatibility. Public methods `get_snapshot()` or `load_snapshot()` are not documented as game scripting API, and they are not supposed to be called directly unless you are extending the engine.

For the complete state model, see [Working with game state](../scripting/working-with-game-state.md).
