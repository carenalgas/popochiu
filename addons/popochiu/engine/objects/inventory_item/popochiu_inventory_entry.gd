# @popochiu-docs-category game-objects
class_name PopochiuInventoryEntry
extends RefCounted
## Holds one inventory item and how many units of it a character owns.
##
## [member PopochiuCharacter.inventory] maps an item's [member PopochiuInventoryItem.script_name]
## to one entry per character, so the same item can have a different quantity in each inventory.

## The item held in the inventory.
var item: PopochiuInventoryItem
## The number of units of [member item] the owning character has.
var quantity := 0
