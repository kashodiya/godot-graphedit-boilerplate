

# Node Editor Documentation

## Overview

This is a simple node-based editor built with Godot Engine 4.4. It allows users to create, connect, and manipulate nodes in a graph-based interface. The editor is designed to be easily extensible and can be used as a foundation for various node-based tools like material editors, visual scripting systems, or data flow editors.

## Inspiration and References

This project is inspired by:
- [Material Maker](https://github.com/RodZill4/material-maker) - An open-source procedural material authoring tool built with Godot Engine. Material Maker demonstrates the power and flexibility of node-based interfaces for creative applications.

The implementation is based on Godot's GraphEdit and GraphNode classes:
- [GraphEdit Documentation](https://docs.godotengine.org/en/4.4/classes/class_graphedit.html)
- [GraphNode Documentation](https://docs.godotengine.org/en/4.4/classes/class_graphnode.html)

## Project Structure

```
node_editor/
├── project.godot         # Godot project configuration
├── icon.png              # Project icon
├── README.md             # Basic usage instructions
├── DOCUMENTATION.md      # This detailed documentation
├── web_interface.html    # HTML interface for web API
├── src/
│   ├── main.gd           # Main script for the editor
│   ├── main.tscn         # Main scene
│   ├── custom_graph_node.gd  # Custom node implementation
│   ├── export_dialog.gd  # Export dialog script
│   ├── export_dialog.tscn # Export dialog scene
│   ├── demo.gd           # Demo script
│   ├── web_server.gd     # Web API server
│   └── node_editor_theme.tres # UI theme
```

## Features

1. **Node Management**
   - Create different types of nodes (Input, Process, Output)
   - Position and resize nodes
   - Delete nodes

2. **Connection Management**
   - Connect node outputs to inputs
   - Disconnect existing connections
   - Visual representation of connections

3. **Property Editing**
   - Each node type has specific properties
   - Properties can be edited through the UI
   - Property changes are tracked and can trigger events

4. **Save/Load System**
   - Save node graphs to JSON files
   - Load node graphs from JSON files

5. **Export System**
   - Export node graphs to different formats:
     - JSON
     - XML
     - Python script
     - GDScript

6. **Web API**
   - Control the editor remotely via HTTP
   - List nodes
   - Add nodes
   - Connect nodes
   - Export graphs

7. **Demo**
   - Includes a demonstration script that shows how to use the editor programmatically

## Node Types

### Input Node
- **Color**: Blue
- **Slots**: One output slot
- **Properties**:
  - `value`: The output value (float)
  - `min`: Minimum value (float)
  - `max`: Maximum value (float)

### Process Node
- **Color**: Orange
- **Slots**: Two input slots and two output slots
- **Properties**:
  - `operation`: The operation to perform (string)
  - `factor`: A multiplier for the operation (float)
  - `enabled`: Whether the node is active (boolean)

### Output Node
- **Color**: Green
- **Slots**: One input slot
- **Properties**:
  - `output_name`: Name of the output (string)
  - `preview`: Whether to show a preview (boolean)

## How to Run

### Using Godot Editor
1. Open the project in Godot Engine 4.4 or later
2. Run the project (F5 or Play button)

### Using the Run Script (Linux)
1. Navigate to the project directory
2. Run `./run_node_editor.sh`

### Mac Installation and Running

#### Installation
1. Download the macOS Universal build from the official Godot website:
   - [Godot_v4.4-stable_macos.universal.zip](https://github.com/godotengine/godot-builds/releases/download/4.4-stable/Godot_v4.4-stable_macos.universal.zip)
2. Extract the zip file
3. Move the extracted Godot application to your Applications folder (or any location you prefer)

#### Running the Node Editor
**Method 1: Using Godot Editor**
1. Open the Godot application
2. In the Project Manager, click "Import"
3. Navigate to the `node_editor` directory and select the `project.godot` file
4. Once imported, click on the project and press "Run" to start the node editor

**Method 2: Command Line**
1. Open Terminal
2. Run the following command (adjust paths as needed):
   ```
   /Applications/Godot.app/Contents/MacOS/Godot --path /path/to/node_editor
   ```

**Method 3: Using the Provided Mac Run Script**
1. We've included a `run_node_editor_mac.sh` script that automatically finds your Godot installation
2. Make sure the script is executable: `chmod +x run_node_editor_mac.sh`
3. Run the script: `./run_node_editor_mac.sh`

The script will:
- Look for Godot in common locations (project parent directory, Applications folder)
- If not found, prompt you to enter the path to your Godot application
- Launch the node editor using the found Godot executable

## Web API

The editor includes a web server that exposes an API for remote control. The server runs on port 8080 by default.

### API Endpoints

#### GET /nodes
Lists all nodes in the graph.

**Response**:
```json
{
  "nodes": [
    {
      "name": "GraphNode_1",
      "title": "Input 0",
      "position": {
        "x": 100,
        "y": 200
      }
    },
    ...
  ]
}
```

#### POST /nodes/add?type=<type>&x=<x>&y=<y>
Adds a new node of the specified type at the given position.

**Parameters**:
- `type`: Node type (Input, Process, Output)
- `x`: X position (optional, default: 100)
- `y`: Y position (optional, default: 100)

**Response**:
```json
{
  "success": true,
  "node": "GraphNode_3"
}
```

#### POST /connect?from=<node>&from_port=<port>&to=<node>&to_port=<port>
Connects two nodes.

**Parameters**:
- `from`: Source node name
- `from_port`: Source port index
- `to`: Target node name
- `to_port`: Target port index

**Response**:
```json
{
  "success": true
}
```

#### GET /export?format=<format>&path=<path>
Exports the graph to the specified format and path.

**Parameters**:
- `format`: Export format (json, xml, python, gdscript)
- `path`: Export file path

**Response**:
```json
{
  "success": true,
  "path": "/tmp/exported_graph.json"
}
```

## Web Interface

The project includes a simple HTML interface (`web_interface.html`) that can be used to interact with the editor via the web API. Open this file in a web browser while the editor is running to use the interface.

## Extending the Editor

### Adding New Node Types

To add new node types, modify the `node_types` dictionary in `main.gd`:

```gdscript
var node_types = {
    "YourNodeType": {
        "color": Color(r, g, b),
        "slots": [
            {"left": true/false, "right": true/false, "left_type": 0, "right_type": 0}
        ],
        "properties": {
            "property_name": default_value
        }
    }
}
```

### Adding Export Formats

To add new export formats:

1. Add the format to the `export_formats` dictionary in `export_dialog.gd`
2. Add a case in the `_on_export_confirmed` function in `main.gd`
3. Implement a new export function (e.g., `_export_as_your_format`)

### Customizing the UI

The editor uses a theme file (`node_editor_theme.tres`) that can be modified to change the appearance of the UI.

## Programmatic Usage

The editor can be controlled programmatically as shown in the demo script (`demo.gd`). Here's an example:

```gdscript
# Get reference to the main scene
var main = get_tree().get_root().get_node("Main")

# Create nodes
var input_node = main.call("_add_node", "Input", Vector2(100, 200))
var process_node = main.call("_add_node", "Process", Vector2(400, 200))
var output_node = main.call("_add_node", "Output", Vector2(700, 200))

# Connect nodes
main.graph_edit.connect_node(input_node.name, 0, process_node.name, 0)
main.graph_edit.connect_node(process_node.name, 0, output_node.name, 0)

# Set node properties
input_node.set_property("value", 0.75)
process_node.set_property("operation", "multiply")
output_node.set_property("output_name", "result")
```

## License

This project is open source and available for any use.

