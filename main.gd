# HOW: Inherits from Godot's Control base class | WHY: Matches the root Main node type in main.tscn for UI focus and layout | TEST: Confirm Godot loads main.gd without a base-class mismatch error.
extends Control

# HOW: Binds %StatusLabel when the node is ready | WHY: Stores a typed reference to update status messages | TEST: Check status_label is non-null when _ready() runs.
@onready var status_label: Label = %StatusLabel
# HOW: Binds %StartButton when the node is ready | WHY: Lets _ready() connect its signal and grab initial focus | TEST: Check start_button is non-null in _ready().
@onready var start_button: Button = %StartButton
# HOW: Binds %HelpButton when the node is ready | WHY: Lets _ready() connect its pressed signal | TEST: Check help_button is non-null in _ready().
@onready var help_button: Button = %HelpButton
# HOW: Binds %QuitButton when the node is ready | WHY: Lets _ready() connect its pressed signal | TEST: Check quit_button is non-null in _ready().
@onready var quit_button: Button = %QuitButton

# HOW: Declares a String variable initialized to "menu" | WHY: Tracks logical UI state for both code clarity and headless tests | TEST: Confirm test_menu.gd verifies transitions to "story" and "help".
var current_state: String = "menu"

# HOW: Defines Godot's lifecycle callback executed after children enter the tree | WHY: Safe place to wire signals and set keyboard focus | TEST: Confirm start_button receives focus automatically on launch.
func _ready() -> void:
	# HOW: Connects StartButton's pressed signal to _on_start_pressed | WHY: Triggers story state update on click, Enter, or Space | TEST: Press Enter on Start Story and verify StatusLabel updates.
	start_button.pressed.connect(_on_start_pressed)
	# HOW: Connects HelpButton's pressed signal to _on_help_pressed | WHY: Triggers help message update on click, Enter, or Space | TEST: Press Space on Help and verify StatusLabel updates.
	help_button.pressed.connect(_on_help_pressed)
	# HOW: Connects QuitButton's pressed signal to _on_quit_pressed | WHY: Triggers clean exit on click, Enter, or Space | TEST: Activate Quit and confirm the window closes without errors.
	quit_button.pressed.connect(_on_quit_pressed)
	# HOW: Calls grab_focus() on start_button | WHY: Gives keyboard and screen-reader users an immediate starting focus | TEST: Launch with NVDA Speech Viewer open and verify "Start Story" announces first.
	start_button.grab_focus()

# HOW: Declares the StartButton signal handler returning void | WHY: Transitions state from menu to story | TEST: Emitting start_button.pressed in test_menu.gd passes the story assertion.
func _on_start_pressed() -> void:
	# HOW: Reassigns current_state to "story" | WHY: Records that the story screen state is active | TEST: Assert menu.current_state == "story" in test_menu.gd.
	current_state = "story"
	# HOW: Assigns new text to status_label.text | WHY: Displays story feedback (Chapter 2 adds an explicit live-announcement trigger here) | TEST: Assert status_label.text.begins_with("Story started.").
	status_label.text = "Story started. You stand at the castle gate."

# HOW: Declares the HelpButton signal handler returning void | WHY: Transitions state from menu to help | TEST: Emitting help_button.pressed in test_menu.gd passes the help assertion.
func _on_help_pressed() -> void:
	# HOW: Reassigns current_state to "help" | WHY: Records that the help text state is active | TEST: Assert menu.current_state == "help" in test_menu.gd.
	current_state = "help"
	# HOW: Assigns keyboard instructions to status_label.text | WHY: Guides keyboard and screen-reader navigation | TEST: Assert status_label.text.begins_with("Help:").
	status_label.text = "Help: Press Tab or Arrow keys to move, Enter or Space to activate."

# HOW: Declares the QuitButton signal handler returning void | WHY: Exits the running game cleanly | TEST: Activate Quit in the running window and verify exit code 0.
func _on_quit_pressed() -> void:
	# HOW: Reassigns current_state to "quit" | WHY: Records the closing state before termination | TEST: Inspect current_state inside a quit test hook if added later.
	current_state = "quit"
	# HOW: Updates status_label.text to "Exiting game." | WHY: Provides clear visual/status feedback during shutdown | TEST: Verify the string reads cleanly before exit.
	status_label.text = "Exiting game."
	# HOW: Calls quit() on the owning SceneTree | WHY: Closes the game window and terminates the main loop cleanly | TEST: Confirm process terminates with no leaked-object error.
	get_tree().quit()
