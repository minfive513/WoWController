# WoWController

This is a fork of ShaguController (https://github.com/shagu/ShaguController) edited to be usable with Dualshock or Xbox Controller.

The on-screen keyboard opens automatically whenever any text field gains focus, including the auction house search bar, the mailbox recipient/subject/body fields, and popups such as "Add Friend". Because the 1.12 client does not expose the text cursor position, typing is append-only and Backspace removes the last character.

> WARNING: This addon changes in-game keybinds to align with the Controllers's 'Keyboard (WASD) and Mouse' layout. If you run this addon on your PC, you might need to restore your old keybinds manually after.

![Overview](screenshots/overview.jpg)
*Actionbar buttons are arranged in a controller like form, chatframe is moved*

## Installation (Vanilla, 1.12)
1. Download **[Latest Version](<repository-url>/archive/master.zip)**
2. Unpack the Zip file
3. Rename the folder to "WoWController"
4. Copy "WoWController" into Wow-Directory\Interface\AddOns
5. Restart Wow

## Keybinding

The addon sets in-game keybinds based on the button mappings provided by Controller "Keyboard (WASD) and Mouse"-Layout:
The bindings of the Arrow-keys and Space, Backspace, Enter is predefined because this binding is needed for the on screen keyboard control.

![Mapping](screenshots/mapping.jpeg)

* The X (Enter) button is bound to jump
* The Square (Space), Rectangle (Backspace) and Circle (3) buttons are bound to the 3 action buttons on the right side
* The D-Pad (Arrow Up/Down/Left/Right) is bound to the 4 action buttons on the left side
* The R1 (Mouswheelup) buttons ist used for next-target selection
* The L1 (i) Button is used to switch actionbar Pages.
* The R2 trigger is bound to left mouse click.
* The L2 trigger is bound to right mouse click.
* The R3 (6) button is bound to actionbutton 6.
* The L3 (4) button is bound to actionbutton 4.
* Left Touchpad (M): Toggle Worldmap
* Right Touchpad (B): Toggle bags
* Share (l): Toggle quest log
* Start: (ESC) Toggle Esc Menu/Cancel

## UI Changes

* The action bar size is reduced and got all action buttons removed, to have only the
bag buttons and the micro panel left.
* The normal action buttons are moved to the left and the right side
to match the gamepad layout.
* Action buttons got their keybinds replaced by gamepad button icons.
* Out-of-Range actions will be displayed as a gray-scaled texture.
* The loot window is automatically positioned to have the most relevant part of it under your cursor.
* The chat window sits in the top right corner, 5 cm away from the right edge, and got buttons removed.
* The mouseover tooltip is raised 5 cm from its default bottom-right position.
* Clicking on the chat window will zoom it and raise it above the rest of the UI to make space for the onscreen keyboard.
* Added Onscreen keyboard when chatframe is in fullscreen mode.
* The onscreen keyboard also opens for any other edit box (mail, auction, friends/who, macros, popups). It keeps the focused field visible by nudging its window up just enough to clear the keyboard, without moving or restacking other windows.
* The keyboard gains Clear and Tab keys; Enter is forwarded to the field (multiline fields get a newline instead), and numeric fields only accept digits.

![Keyboard](screenshots/chatframeFullscreen.png)
*Chat is moved, to make space for screen keyboard*

## Troubleshooting

* Enable Lua error output in-game with `/console scriptErrors 1`, then `/reload`. Errors are then shown in the chat/error frame.
* Type `/wcdbg` to print how many edit boxes were scanned/hooked and which box currently owns the on-screen keyboard. If the command is unknown, `ui.lua` failed to load.
* The 1.12 client does not write Lua errors to a log file; the `Logs` directory only contains combat/chat logs. For persistent error reports use a vanilla-compatible error catcher (for example an old `!BugGrabber`/`BugSack` or `Swatter` build).




![MovedToolTip](screenshots/movedToolTip.jpg)
*Moved tool tip message so it cannot overlap with the action bar buttons*

# Install

Navigate to your World of Warcraft directory and install the add-on as usual:

    cd Interface/AddOns
    git clone <repository-url>
    cd -
