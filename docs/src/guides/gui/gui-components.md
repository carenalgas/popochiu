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

| Component | Purpose |
| :--- | :--- |
| **HoverText** | Shows the description of the clickable object under the cursor. Its `hide_during_dialogs` property controls whether it disappears while a dialogue line is shown. |
| **SystemText** | Shows centered game or narrator messages. A left-click or the skip input dismisses the message. |
| **DialogText** | Displays dialogue one character at a time and handles manual or automatic advancement. The template can use one of its presentation variants: **DialogOverhead** positions text near the speaking character, **DialogPortrait** pairs it with the character's portrait, and **DialogCaption** centers it near the bottom of the screen. |
| **DialogMenu** | Displays the available options for a `PopochiuDialog`; **DialogMenuOption** is the individual selectable option. See [GUI commands and fallbacks](gui-commands-and-fallbacks.md) for how dialogue options and commands fit into GUI interactions. |
| **DialogueAdvancement** | Provides an interface control for switching between manual and automatic dialogue advancement. |

## Inventory and controls

| Component | Purpose |
| :--- | :--- |
| **InventoryBar** | Displays inventory items in a bar, which can be configured to stay visible or reveal itself when the pointer reaches its input zone. |
| **InventoryGrid** | Displays items in configurable slots, columns, and visible rows. It can scroll through additional rows and optionally show scroll buttons. |
| **SettingsBar** | A button bar that can reveal itself when the pointer reaches its input zone. Its visibility and behavior can be configured in the scene. |
| **SoundVolumes** | Builds volume sliders for the audio buses. It can show bus labels or display only the Master bus. |

## Popups

All popups extend **PopochiuPopup**. The base component handles opening and closing, blocks GUI
interaction while a popup is open, and supports closing by clicking outside. Its `closes_by_clicking_out`
property controls the latter behavior. When a popup opens another popup, closing the top one returns
to the previous one.

| Popup | Purpose |
| :--- | :--- |
| **ConfirmationPopup** | A general confirmation dialog with OK and Cancel actions. |
| **HistoryPopup** | Shows the recorded dialogue and interaction history. |
| **QuitPopup** | Asks the player to confirm quitting the game. |
| **SaveAndLoadPopup** | Lets the player select a save slot to save or load. See [Game state saving and loading](../save-and-load/game-state-saving-and-loading.md). |
| **SoundSettingsPopup** | Contains **SoundVolumes** and restores the previous volumes when canceled. |
| **TextSettingsPopup** | Provides text speed and dialogue advancement settings. |

## High-resolution scenes

Some components include separate scenes for high-resolution layouts. These include **HoverText**,
**SystemText**, **DialogueAdvancement**, **DialogMenu** and its options, **SoundVolumes**, the three
**DialogText** presentation variants, and the base, history, quit, save/load, and text-settings
popups. The available variants depend on the component; not every component has a separate
high-resolution scene.
