extends Node

### Plant type, indicating what we are planting
# 1 = carrot
# 2 = lettuce
var plantSelected = 1

# True while the workbench is reading the whole keyboard for preparation
# gestures, so other keyboard shortcuts (like the inventory) stay quiet.
var keyboard_captured: bool = false
