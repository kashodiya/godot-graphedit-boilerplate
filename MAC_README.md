

# Node Editor - Mac Quick Start Guide

This is a simple node-based editor built with Godot Engine 4.4. Follow these steps to get started on your Mac.

This project is inspired by [Material Maker](https://github.com/RodZill4/material-maker) and uses Godot's [GraphEdit](https://docs.godotengine.org/en/4.4/classes/class_graphedit.html) and [GraphNode](https://docs.godotengine.org/en/4.4/classes/class_graphnode.html) classes.

## Quick Setup

1. **Download Godot Engine**
   - Download the macOS Universal build from [Godot's website](https://github.com/godotengine/godot-builds/releases/download/4.4-stable/Godot_v4.4-stable_macos.universal.zip)
   - Extract the zip file
   - Move `Godot.app` to one of these locations:
     - The same directory as this node editor
     - Your Applications folder
     - Any location of your choice (you'll be prompted for the path)

2. **Run the Node Editor**
   - Open Terminal
   - Navigate to this directory: `cd /path/to/node_editor`
   - Make the run script executable: `chmod +x run_node_editor_mac.sh`
   - Run the script: `./run_node_editor_mac.sh`

## Features

- Create different types of nodes (Input, Process, Output)
- Connect nodes with visual links
- Edit node properties
- Save and load node graphs
- Export to different formats (JSON, XML, Python, GDScript)
- Web API for remote control

## Need More Help?

See the full documentation in `DOCUMENTATION.md` for detailed instructions and information about extending the editor.

