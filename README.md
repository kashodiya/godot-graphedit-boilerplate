
# Simple Node Editor

A minimal node-based editor built with Godot Engine 4.4, using the GraphEdit and GraphNode classes.

## Features

- Create, connect, and manipulate nodes in a graph-based interface
- Three node types: Input, Process, and Output
- Customizable node properties
- Save and load node graphs
- Export graphs to different formats (JSON, XML, Python, GDScript)

## How to Use

### Running the Editor

1. Open the project in Godot Engine 4.4 or later
2. Run the project (F5 or Play button)
3. The node editor interface will appear

### Creating Nodes

1. Select a node type from the dropdown menu (Input, Process, Output)
2. Click the "Add Node" button
3. The node will appear in the graph editor

### Connecting Nodes

1. Click and drag from an output port (right side) of one node
2. Connect it to an input port (left side) of another node
3. Connections will be visualized as lines between nodes

### Editing Node Properties

Each node type has specific properties that can be edited:

- **Input Nodes**: Value, Min, Max
- **Process Nodes**: Operation, Factor, Enabled
- **Output Nodes**: Output Name, Preview

Simply adjust the values in the node's property fields.

### Managing the Graph

- **Save**: Save the current graph to a JSON file
- **Load**: Load a previously saved graph
- **Export**: Export the graph to different formats (JSON, XML, Python, GDScript)
- **Clear**: Remove all nodes from the graph

### Node Types

1. **Input Node**: Source nodes with no inputs and one output
2. **Process Node**: Processing nodes with inputs and outputs
3. **Output Node**: Sink nodes with one input and no outputs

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

To add new export formats, modify:

1. The `export_formats` dictionary in `export_dialog.gd`
2. Add a new case in the `_on_export_confirmed` function in `main.gd`
3. Implement a new export function (e.g., `_export_as_your_format`)

## License

This project is open source and available for any use.
