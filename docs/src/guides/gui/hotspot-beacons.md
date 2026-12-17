---
weight: 3044
---

# Hotspot Beacons

Many point-and-click games let players reveal every interactable object in a room with a single
button or gesture. Popochiu calls those visual hints **hotspot beacons**.

A hotspot beacon is shown over every enabled `PopochiuClickable` in the current room: props,
hotspots, and characters. Each object stores the position of its beacon in
`hotspot_beacon_pos` (relative to the object) and can override the beacon variant with
`hotspot_beacon_variant`.

## Built-in animations

Popochiu ships two built-in hotspot beacon styles:

- A **retro** pixel-art one, used by the low-resolution GUI templates.
- A **high-res** one, used by the `*_high_res` GUI templates.

Each style provides two variants:

- `default`: a pulsing marker.
- `exit`: a door frame with an arrow pointing into it.

The animations are `SpriteFrames` resources with a `default` animation, under
`addons/popochiu/engine/objects/gui/resources/hotspot_beacons/`. Applying a template copies them
and their frames into `res://game/gui/resources/hotspot_beacons/` so you can replace them without
touching the addon.

When a GUI has no **HotspotBeacons** catalog or a variant cannot be found, the engine falls back
to the built-in variant of the same name, or to the built-in `default` animation when the name is
unknown. The Project Setting **Popochiu > GUI > Hotspot Beacons > Default Style** controls which
style is used: `Auto` picks high-res for high-resolution GUI templates and retro otherwise.

## The GUI catalog

A GUI scene holds the hotspot beacon catalog in a hidden **HotspotBeacons** child node. Each child
of that node is a variant named after its id (for example `default`, `exit`), and must be an
`AnimatedSprite2D` with a `SpriteFrames` resource.

Stock templates ship with `default` and `exit` variants. To add more variants, open
`res://game/gui/gui.tscn` and add more `AnimatedSprite2D` children under **HotspotBeacons**. To
replace an animation, change the `sprite_frames` of the corresponding child.

Custom GUIs can override `PopochiuGraphicInterface.get_hotspot_beacon_catalog()` to build the
catalog in code instead of using scene children.

## Marking an exit

The built-in `exit` variant shows the door frame with an arrow. To mark one hotspot as an exit:

1. Open the room scene and select the hotspot.
2. Set **Hotspot Beacon Variant** to `exit`.

If the Inspector shows a text field instead of a dropdown, type `exit`. The same value can be set
from code:

```gdscript
R.get_hotspot("ExitDoor").hotspot_beacon_variant = "exit"
```

Only that object uses the exit beacon. Other objects keep their default or per-type variants.

## Variant resolution

The engine picks the first variant that exists in the catalog:

1. The object's `hotspot_beacon_variant`, when not empty.
2. The per-type Project Setting (`variant_prop`, `variant_hotspot`, `variant_character`), when
   not empty.
3. The `default_variant` Project Setting (default: `default`).
4. The built-in variant with the same name (`default` or `exit`), if any.
5. The built-in default animation for the active GUI style.

## Project settings

The **Popochiu > GUI > Hotspot Beacons** section exposes:

| Setting | Project setting key | Type | Default | Purpose |
|---|---|---|---|---|
| **Enabled** | `popochiu/gui/hotspot_beacons/enabled` | `bool` | `true` | Master switch. When off, the default trigger and `G.show_hotspot_beacons()` do nothing. |
| **Default Variant** | `popochiu/gui/hotspot_beacons/default_variant` | `String` | `"default"` | Catalog variant used when an object has no per-object or per-type variant. |
| **Variant Prop** | `popochiu/gui/hotspot_beacons/variant_prop` | `String` | `""` | Default variant for `PopochiuProp` objects. Empty uses **Default Variant**. |
| **Variant Hotspot** | `popochiu/gui/hotspot_beacons/variant_hotspot` | `String` | `""` | Default variant for `PopochiuHotspot` objects. Empty uses **Default Variant**. |
| **Variant Character** | `popochiu/gui/hotspot_beacons/variant_character` | `String` | `""` | Default variant for `PopochiuCharacter` objects. Empty uses **Default Variant**. |
| **Overlay Color** | `popochiu/gui/hotspot_beacons/overlay_color` | `Color` | `Color(0, 0, 0, 0.4)` | Full-screen tint drawn behind the beacons and above the room while beacons are visible. Set alpha to `0` to hide it. |
| **Default Style** | `popochiu/gui/hotspot_beacons/default_style` | `int` | `Auto` (`0`) | Built-in fallback animation style: `Auto`, `Retro`, or `High Res`. `Auto` uses high-res for `*_high_res` GUI templates, retro otherwise. |

**Default Style** affects only built-in animations used when the GUI catalog cannot satisfy the
requested variant. If the GUI has matching `HotspotBeacons` nodes, their `SpriteFrames` are used
directly.

## Showing and hiding beacons

The stock GUI templates include a default trigger: hold `Space` (the
`popochiu-show-hotspot-beacons` input action) or touch the screen with two fingers. You can
rebind the action in **Project Settings > Input Map**.

The GUI base class exposes two virtual hooks you can override to customize the trigger:

```gdscript
func _on_hotspot_beacons_trigger_pressed() -> void:
	G.show_hotspot_beacons()


func _on_hotspot_beacons_trigger_released() -> void:
	G.hide_hotspot_beacons()
```

Game scripts can control beacons directly through `G`:

```gdscript
G.show_hotspot_beacons() # Reveal all beacons in the current room
G.hide_hotspot_beacons() # Hide them
G.toggle_hotspot_beacons() # Toggle their visibility
G.hotspot_beacons_visible # Current state
```

Signals `G.hotspot_beacons_shown` and `G.hotspot_beacons_hidden` are emitted when the state
changes.

## Disabled objects

Hotspot beacons only show over objects for which `PopochiuClickable.is_enabled()` returns `true`.
Objects disabled with `disable()`, `disable_clickable()`, hidden props, or characters outside the
room are skipped. Visibility is refreshed while beacons are revealed, so disabling an object mid
reveal hides its beacon too.

## Limitations

- Hotspot beacons are visual only and are never stored in save games.
- Shader-based beacons (outlines or glow) are not part of this version.
