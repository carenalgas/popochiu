---
weight: 5042
---

# Editor Plugin

Here is a visual representation of the plugin architecture. Read on to learn about each individual block.

!["Plugin Architecture"](../../assets/images/contributing-to-popochiu/project_overview-5-plugin_architecture.svg "Popochiu Plugin subsystems")

---

## Popochiu Plugin

This is the plugin activated when the Popochiu addon is enabled in the _Project Settings_.

It can be found in the `editor/popochiu_plugin.gd` file.

---

## Main Dock

The Main Dock is Popochiu's primary interface. It allows developers to create, edit, and manage the main elements of the game without manual intervention and (ideally) without accessing the _Scene Tree Editor_.

![Popochiu Main Dock](../../assets/images/contributing-to-popochiu/project_overview-1-main_dock.png "The many elements of the Main Dock")

Located in the `editor/main_dock` folder, it contains:

- `popochiu_dock.tscn`: The scene defining the dock's UI using Control nodes (_1_).
- `popochiu_dock.gd`: The script handling the dock's logic.
- `popochiu_tree_dock.gd`: A base class for tabs that display grouped items using a native [Tree] control. It handles the Tree setup, the filter LineEdit, the right-click context menu, and common helpers to create groups and items.

The folder also contains the Main Dock's building blocks: tabs (_2_) dedicated to specific elements and their components: groups (_4_) and rows (_5_) and (_6_). Specifically:

- `main_tab`: Interface and logic for listing game elements such as characters, rooms, dialogues, inventory items, etc. It extends `popochiu_tree_dock` and builds its groups and items directly on a Tree control.
- `room_tab`: Interface and logic for listing room-specific elements like props, hotspots, markers, walkable areas, etc. It also extends `popochiu_tree_dock`.
- `audio_tab`: Interface and logic for listing audio resources like music and sound effects. It also extends `popochiu_tree_dock`.

The Main, Room, and Audio tabs use a native Tree control. In the Main tab, each object type (Rooms, Characters, Inventory items, Dialog trees) is a collapsible group item, and each game object is a child item with icon, status tags (main scene, player character, start-with-it), and quick-action buttons (open, script, play). Right-clicking an item (or using its three-dots button) opens a context menu with less frequent actions such as setting the main scene, setting the player character, adding the object back to Popochiu, or removing it. The Room tab lists the objects of the currently open room (Props, Hotspots, Walkable areas, Regions, Markers, Characters in room), with quick-action buttons and a context menu to remove objects, plus an "Add character to room" button on the Characters group. The Audio tab lists audio cues grouped by type (Music, Sound effects, Voices, Graphic interface) plus an Unassigned group for audio files without a cue; each row has Play/Stop buttons and a context menu to assign unassigned files to a group or to delete audio.

---

## Scene Toolbar

In the `editor/canvas_editor_menu` folder, you'll find the `canvas_editor_menu.gd` script, which adds buttons defined in the `canvas_editor_menu.tscn` scene to the Scene Preview toolbar.

![Canvas Editor Menu](../../assets/images/contributing-to-popochiu/project_overview-2-canvas_menu.png "The Popochiu Scene Toolbar")

The script also handles the button logic, which primarily activates [Viewport Gizmos](#gizmos), discussed later.

---

## Objects Inspector

The `editor/inspector` folder contains scripts that modify specific game objects' inspector panels. For example, the `popochiu_character_inspector_plugin.gd` script hides certain properties of _Character_ scenes when selected inside a _Room_, to prevent local modifications of properties that should always be edited in the main scene.

![Inspector](../../assets/images/contributing-to-popochiu/project_overview-4-character_inspector.png "A Character Inspector")

---

## Popups

The `editor/popups` folder contains subfolders, each with a `.tscn` scene and a `.gd` script implementing a pop-up window required by the plugin. Examples include the setup window for a new game, the window for creating new game objects, and the window for migrating to a new Popochiu version. Speaking of which...

---

## Migrations

The `editor/migration` folder includes a basic framework (`migration/popochiu_migration.gd`) for implementing automated updates from older to newer Popochiu versions.

!!! danger "Know what you're doing"
    Writing migrations is a complex and delicate process requiring extensive testing, but it’s essential for ensuring that ongoing projects can be updated to newer versions of Popochiu.

To create a new migration, copy the `popochiu_migration_template.gd` script into the `editor/migration/migrations/` folder (note the `s` at the end!) or duplicate an existing migration script from the same folder, updating its content as needed.

!!! tip
    Writing migrations often involves updating resources, scripts, and files in the `game` folder. This is a delicate process that requires precision.
    Thankfully, the [Editor Helpers](#helpers-editor) and `editor/helpers/popochiu_migration_helper.gd` will be incredibly helpful!

<!-- TODO: Write a guide on how to implement a migration -->

---

## Gizmos

Godot doesn't provide built-in functions for drawing interactive elements in the _Scene Preview_, so we had to create our own. These can be found in the `editor/gizmos` folder, along with a base class and the plugin (`gizmo_clickable_plugin.gd`) that registers and initializes them.

![Gizmos](../../assets/images/contributing-to-popochiu/project_overview-3-gizmos.png "A prop's gizmos")

Gizmos allow us to display handlers that game developers can easily manipulate with the mouse to populate properties like _Walk-To Point_, _Look-At Point_, and _Baseline_. In the future, these could be extended to expose more complex features, but generally, all interactive elements for the _Scene Preview_ are located in this folder.

---

## Importers

The `editor/importers` folder contains docks and their corresponding logic for importing game assets.

Currently, [the only available importers](../../reference/editor-reference/importers.md) configure character animations and create rooms (with graphics and animations) from properly prepared Aseprite files.

We hope to add more importers in the future to support other elements and source formats.

---

## Helpers (Editor)

The `editor/helpers` folder contains classes and functions commonly used by many other Editor Plugin components.

!!! note
    Understanding this folder’s content is crucial to avoid writing complex and redundant code. Take the time to review it before contributing advanced plugin features!

Key scripts include:

- `popochiu_editor_ui_helper.gd`: Static functions for opening Popochiu dialogs, running setup, selecting nodes, showing progress and the migrations panel, and other editor UI utilities.
- `popochiu_editor_paths_helper.gd`: Static functions for filesystem scans and cleanup, path validation and function-name validation.
- `popochiu_editor_types_helper.gd`: Static functions for classifying Popochiu nodes and editor contexts, loading project rooms, and validating saved custom-state scripts.
- `popochiu_gui_templates_service.gd`: Service in `editor/services/` that creates GUIs within the `game` folder from templates provided by the Engine. These methods are used by other Popochiu components like the Setup pop-up.
- `popochiu_migration_helper.gd`: Static helpers for migration version checks and file/text updates.
- The editor event bus lives in `editor/services/popochiu_signal_bus.gd` and implements the [Publisher-Subscriber pattern](https://en.wikipedia.org/wiki/Publish%E2%80%93subscribe_pattern) to decouple UI components in the Editor Plugin and streamline event-driven interactions.

    !!! tip "Detailed Example"
        Imagine two components (a button in the Main Dock and one in the toolbar) and a third element (e.g., a label in an inspector) that must update when either button is pressed.
        Using signals, the label would need to listen to two separate signals—one from each button.
        With the Signal Bus, the label listens to a single signal emitted by this class, triggered explicitly by both buttons.
        While this example is simple, some interactions in Popochiu notify many recipients. The Signal Bus keeps things organized and makes the code more explicit and readable.

---

## Factories and Config

Last two structural elements are less glamorous but equally important:

- The `editor/factories` folder contains classes used to build game and room objects (like Characters, Rooms, Props, etc.) from the Engine’s templates. Factories are used by creation pop-ups triggered from the Main Dock and by importers that create rooms from Aseprite files. All classes inherit from `factory_base_popochiu_obj.gd`, which provides shared functions.
- The `editor/config` folder exposes Popochiu’s _Editor Settings_; _Project Settings_ live in `shared/config/popochiu_project_settings.gd`.

    !!! warning
        Always use the getter methods in `popochiu_project_settings.gd` and `popochiu_editor_settings.gd` to access configuration values, ensuring that at least the default value is returned.
