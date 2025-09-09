
#!/bin/bash

# Get the directory of this script
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Look for Godot in common locations
if [ -f "$DIR/../Godot.app/Contents/MacOS/Godot" ]; then
    # Godot is in the parent directory
    GODOT_PATH="$DIR/../Godot.app/Contents/MacOS/Godot"
elif [ -f "$DIR/../../Godot.app/Contents/MacOS/Godot" ]; then
    # Godot is two directories up
    GODOT_PATH="$DIR/../../Godot.app/Contents/MacOS/Godot"
elif [ -f "/Applications/Godot.app/Contents/MacOS/Godot" ]; then
    # Godot is in Applications folder
    GODOT_PATH="/Applications/Godot.app/Contents/MacOS/Godot"
else
    # Ask user for Godot location
    echo "Godot not found in common locations."
    echo "Please enter the path to your Godot application (e.g., /path/to/Godot.app):"
    read GODOT_APP_PATH
    
    if [ -f "$GODOT_APP_PATH/Contents/MacOS/Godot" ]; then
        GODOT_PATH="$GODOT_APP_PATH/Contents/MacOS/Godot"
    else
        echo "Error: Godot executable not found at $GODOT_APP_PATH/Contents/MacOS/Godot"
        echo "Please make sure you've downloaded and extracted the Godot macOS application."
        exit 1
    fi
fi

# Run Godot with the node editor project
echo "Starting Node Editor using Godot at: $GODOT_PATH"
"$GODOT_PATH" --path "$DIR"
