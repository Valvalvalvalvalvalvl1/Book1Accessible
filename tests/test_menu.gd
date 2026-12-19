extends SceneTree # HOW: Inherits from SceneTree so Godot can run this script directly with --script. | WHY: Enables standalone headless automated testing without opening the visual editor. | TEST: Run with --headless --script res://tests/test_menu.gd and confirm exit code 0 or 1.

func _init() -> void: # HOW: Runs automatically when SceneTree starts. | WHY: Entry point for the headless test runner. | TEST: Confirm the test prints either PASS or FAIL instead of exiting silently.
	var scene := load("res://main.tscn") as PackedScene # HOW: Loads main.tscn as a PackedScene resource. | WHY: Verifies the main scene file parses and loads cleanly. | TEST: Confirm the script does not trigger the null check on the next line.
	if scene == null: # HOW: Checks whether loading main.tscn failed. | WHY: Fails fast with a clear error message if the scene path or syntax is broken. | TEST: Temporarily rename main.tscn to confirm this error prints.
		printerr("FAIL: Could not load res://main.tscn") # HOW: Writes an error message to standard error. | WHY: Makes failures easy for screen readers and logs to detect. | TEST: Check PowerShell output when scene loading fails.
		quit(1) # HOW: Stops Godot with exit code 1. | WHY: Signals failure to scripts or CI tools. | TEST: Run $LASTEXITCODE afterward and confirm it prints 1.
		return # HOW: Exits _init() immediately after calling quit(). | WHY: Prevents remaining lines from running on a null scene. | TEST: Confirm no extra errors appear after the FAIL line.

	var menu := scene.instantiate() # HOW: Creates a live instance of main.tscn. | WHY: Provides real nodes to test button signals and state updates. | TEST: Confirm menu is created without script errors.
	root.add_child(menu) # HOW: Adds the menu instance to the SceneTree root. | WHY: Prepares the node to enter the scene tree and run _ready(). | TEST: Confirm child nodes can be queried after this line.

	await process_frame # HOW: Waits one frame for Godot to finish adding menu and running menu._ready(). | WHY: Ensures @onready references and button signal connections exist before simulating button presses. | TEST: Confirm the Start button press test now passes instead of failing.

	var status_label := menu.get_node_or_null("%StatusLabel") as Label # HOW: Finds the StatusLabel node using its unique name (%StatusLabel). | WHY: Needed to verify the text updates when buttons are pressed. | TEST: Confirm status_label is not null.
	var start_button := menu.get_node_or_null("%StartButton") as Button # HOW: Finds the StartButton node using its unique name. | WHY: Needed to emit its pressed signal. | TEST: Confirm start_button is not null.
	var help_button := menu.get_node_or_null("%HelpButton") as Button # HOW: Finds the HelpButton node using its unique name. | WHY: Needed to emit its pressed signal. | TEST: Confirm help_button is not null.

	if status_label == null or start_button == null or help_button == null: # HOW: Checks that all three required UI nodes exist. | WHY: Prevents null-reference crashes and gives a clear error if a node was renamed. | TEST: Confirm this block does not trigger on the default main.tscn.
		printerr("FAIL: Required menu nodes are missing.") # HOW: Prints a specific failure message to stderr. | WHY: Explains which assumption broke. | TEST: Verify message appears if a required node is removed.
		quit(1) # HOW: Exits with failure code 1. | WHY: Signals a broken scene contract. | TEST: Confirm $LASTEXITCODE is 1.
		return # HOW: Stops executing the rest of the test. | WHY: Avoids cascading errors. | TEST: Confirm no lines run past this point.

	start_button.pressed.emit() # HOW: Simulates pressing the Start Story button. | WHY: Triggers _on_start_pressed() connected in main.gd. | TEST: Confirm current_state changes to "story" and StatusLabel updates.
	if menu.current_state != "story" or not status_label.text.begins_with("Story started."): # HOW: Verifies both state variable and visible/accessible text updated. | WHY: Confirms the button callback worked end-to-end. | TEST: Confirm this check passes after saving and re-running.
		printerr("FAIL: Start button did not update state or status text.") # HOW: Reports failure if Start Story did nothing. | WHY: Pinpoints which button failed. | TEST: Observe this message if _on_start_pressed is disconnected.
		quit(1) # HOW: Exits with code 1. | WHY: Marks the test run as failed. | TEST: Confirm $LASTEXITCODE is 1.
		return # HOW: Exits _init() early. | WHY: Avoids running later assertions after failure. | TEST: Confirm execution stops here on failure.

	help_button.pressed.emit() # HOW: Simulates pressing the Help button. | WHY: Triggers _on_help_pressed() connected in main.gd. | TEST: Confirm current_state changes to "help" and StatusLabel updates.
	if menu.current_state != "help" or not status_label.text.begins_with("Help:"): # HOW: Verifies both state variable and Help instructions text updated. | WHY: Confirms the Help button callback works properly. | TEST: Confirm this check passes on re-run.
		printerr("FAIL: Help button did not update state or status text.") # HOW: Reports failure if Help did nothing. | WHY: Pinpoints which button failed. | TEST: Observe this message if _on_help_pressed is disconnected.
		quit(1) # HOW: Exits with code 1. | WHY: Marks the test run as failed. | TEST: Confirm $LASTEXITCODE is 1.
		return # HOW: Exits _init() early. | WHY: Keeps failure output clean. | TEST: Confirm execution stops here on failure.

	print("PASS: All Book 1 accessible menu tests passed.") # HOW: Prints a success line to stdout. | WHY: Gives clear confirmation to both terminal users and screen readers. | TEST: Confirm this exact line appears in PowerShell.
	quit(0) # HOW: Stops Godot with exit code 0. | WHY: Signals all tests passed cleanly. | TEST: Check $LASTEXITCODE afterward and confirm it prints 0.