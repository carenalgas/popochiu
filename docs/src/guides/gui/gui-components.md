---
weight: 3046
---

# GUI components

Popochiu's GUI templates are built from reusable components stored in
`res://addons/popochiu/engine/objects/gui/components/`. Each template includes a different selection
of them. When you apply a template, its scenes and scripts are copied into `res://game/gui/`, where
you can customize your game's copy. See [Game UI](guis.md) for how GUI templates work and
[Customize the Game UI](../../your-first-adventure/customize-the-game-ui.md) for the customization
workflow.

## Display and dialogue

### HoverText {#hover-text}

![HoverText in game](../../../assets/images/guides/gui/gui_component-hover_text.png "HoverText in game")

Shows the description of the clickable object under the cursor. Its `hide_during_dialogs` property
controls whether it disappears while a dialogue line is shown.

### SystemText {#system-text}

![SystemText in game](../../../assets/images/guides/gui/gui_component-system_text.png "SystemText in game")

Shows centered game or narrator messages. A left-click or the skip input dismisses the message.

### DialogText {#dialog-text}

Displays the dialogue lines spoken by characters (e.g. after calling `C.player.say("Hi!")`). This
component can reveal characters one at a time (think of a sort of typewriter effect). The way dialogue
is presented may vary depending on one of the following components (which inherit from **DialogText**).

#### DialogOverhead {#dialog-overhead}

![DialogText (Overhead) in game](../../../assets/images/guides/gui/gui_component-dialog_text-overhead.png "DialogText (Overhead) in game")

Positions dialogue text near the speaking character.

!!! info "Overhead dialog position"
    It uses the **PopochiuCharacter**'s `dialog_pos` to determine where to display the text.

#### DialogPortrait {#dialog-portrait}

![DialogText (Portrait) in game](../../../assets/images/guides/gui/gui_component-dialog_text-portrait.png "DialogText (Portrait) in game")

Pairs dialogue text with the speaking character's portrait.

#### DialogCaption {#dialog-caption}

![DialogText (Caption) in game](../../../assets/images/guides/gui/gui_component-dialog_text-caption.png "DialogText (Caption) in game")

Centers dialogue text near the bottom of the screen (like in a movie's subtitles).

### DialogMenu {#dialog-menu}

![DialogMenu in game](../../../assets/images/guides/gui/gui_component-dialog_menu.png "DialogMenu in game")

Displays the available options for a `PopochiuDialog` (the lines the player can select). See
[GUI commands and fallbacks](gui-commands-and-fallbacks.md) for how dialogue options and commands fit
into GUI interactions.

#### DialogMenuOption {#dialog-menu-option}

The individual selectable option in a **DialogMenu**.

## Inventory

### InventoryBar {#inventory-bar}

![InventoryBar in game](../../../assets/images/guides/gui/gui_component-inventory_bar.png "InventoryBar in game")

Displays inventory items in a bar, which can be configured to stay visible or reveal itself when the
pointer reaches its input zone.

### InventoryGrid {#inventory-grid}

![InventoryGrid in game](../../../assets/images/guides/gui/gui_component-inventory_grid.png "InventoryGrid in game")

Displays items in configurable slots, columns, and visible rows. It can scroll when needed and
optionally show scroll buttons.

---

## Popups

Popups are GUI elements that appear on top of the game and block interaction with it. In Popochiu,
they're mostly used to display settings menus, but you could also use them to create a puzzle, for example.

!!! info
    All popups extend **PopochiuPopup**.

### PopochiuPopup {#popochiu-popup}

The base component handles opening and closing, blocks GUI interaction while a popup is open, and
supports closing by clicking outside. Its `closes_by_clicking_out` property controls the latter
behavior. When a popup opens another popup, closing the top one returns to the previous one.

### ConfirmationPopup {#confirmation-popup}

A general confirmation dialog with "OK" and "Cancel" buttons.

### HistoryPopup {#history-popup}

![HistoryPopup in game](../../../assets/images/guides/gui/gui_popup-history.png "HistoryPopup in game")

Displays a history of dialogue lines spoken by characters, as well as a log of the interactions
performed by players, in a player-friendly way.

### QuitPopup {#quit-popup}

![QuitPopup in game](../../../assets/images/guides/gui/gui_popup-quit.png "QuitPopup in game")

Asks the player to confirm quitting the game. It inherits from **ConfirmationPopup**.

### SaveAndLoadPopup {#save-and-load-popup}

![SaveLoadPopup in game](../../../assets/images/guides/gui/gui_popup-save_and_load-save.png "SaveLoadPopup in game")

![SaveLoadPopup in game](../../../assets/images/guides/gui/gui_popup-save_and_load-load.png "SaveLoadPopup in game")

Lets the player select a save slot to save or load. See
[Game state saving and loading](../save-and-load/game-state-saving-and-loading.md).

### SoundSettingsPopup {#sound-settings-popup}

![SoundSettingsPopup in game](../../../assets/images/guides/gui/gui_popup-sound_settings.png "SoundSettingsPopup in game")

Contains a **SoundVolume** for each channel. Volumes are updated live, but selecting "Cancel" restores the previous volumes.

### TextSettingsPopup {#text-settings-popup}

![TextSettingsPopup in game](../../../assets/images/guides/gui/gui_popup-text_settings.png "TextSettingsPopup in game")

Provides text speed and dialogue advancement settings.

---

## Controls

![GUI Controls in game](../../../assets/images/guides/gui/gui_component-controls.png "GUI Controls in game")

### SoundVolumes {#sound-volumes}

Builds volume sliders for the audio buses. It can show bus labels or display only the Master bus.

### DialogueAdvancement {#dialogue-advancement}

Provides an interface control for switching between manual and automatic dialogue advancement.

---

## High-resolution scenes

Some components include separate scenes for high-resolution layouts. These include **HoverText**,
**SystemText**, **DialogueAdvancement**, **DialogMenu** and its options, **SoundVolumes**, the three
**DialogText** presentation variants, and the base, history, quit, save/load, and text-settings
popups. The available variants depend on the component; not every component has a separate
high-resolution scene.
