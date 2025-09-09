
extends Control

# Preload the custom graph node script
const CustomGraphNode = preload("res://src/custom_graph_node.gd")

# Preload the export dialog scene
const ExportDialog = preload("res://src/export_dialog.tscn")

# References to UI elements
@onready var graph_edit = $GraphEdit
@onready var add_node_button = $UI/AddNodeButton
@onready var save_button = $UI/SaveButton
@onready var load_button = $UI/LoadButton
@onready var export_button = $UI/ExportButton
@onready var clear_button = $UI/ClearButton
@onready var node_type_option = $UI/NodeTypeOption

# Node counter for unique naming
var node_counter = 0

# Dictionary to store node types and their configurations
var node_types = {
	"Input": {
		"color": Color(0.3, 0.6, 0.9),
		"slots": [
			{"left": false, "right": true, "left_type": 0, "right_type": 0}
		],
		"properties": {
			"value": 0.0,
			"min": 0.0,
			"max": 1.0
		}
	},
	"Process": {
		"color": Color(0.9, 0.6, 0.3),
		"slots": [
			{"left": true, "right": true, "left_type": 0, "right_type": 0},
			{"left": true, "right": true, "left_type": 0, "right_type": 0}
		],
		"properties": {
			"operation": "multiply",
			"factor": 1.0,
			"enabled": true
		}
	},
	"Output": {
		"color": Color(0.3, 0.9, 0.6),
		"slots": [
			{"left": true, "right": false, "left_type": 0, "right_type": 0}
		],
		"properties": {
			"output_name": "result",
			"preview": true
		}
	}
}

func _ready():
	# Connect signals
	add_node_button.pressed.connect(_on_add_node_button_pressed)
	save_button.pressed.connect(_on_save_button_pressed)
	load_button.pressed.connect(_on_load_button_pressed)
	export_button.pressed.connect(_on_export_button_pressed)
	clear_button.pressed.connect(_on_clear_button_pressed)
	graph_edit.connection_request.connect(_on_graph_edit_connection_request)
	graph_edit.disconnection_request.connect(_on_graph_edit_disconnection_request)
	graph_edit.delete_nodes_request.connect(_on_graph_edit_delete_nodes_request)
	
	# Populate node type dropdown
	for type in node_types.keys():
		node_type_option.add_item(type)

# Add a new node to the graph
func _on_add_node_button_pressed():
	var node_type = node_type_option.get_item_text(node_type_option.selected)
	_add_node(node_type)

# Create and configure a new node
func _add_node(type: String, position: Vector2 = Vector2(100, 100)):
	# Create a new CustomGraphNode
	var graph_node = GraphNode.new()
	graph_node.set_script(CustomGraphNode)
	graph_node.title = type + " " + str(node_counter)
	graph_node.position_offset = position
	graph_node.size = Vector2(300, 200)  # Larger default size
	graph_node.resizable = true
	graph_node.selectable = true
	graph_node.draggable = true
	graph_node.show_close = true
	graph_node.close_request.connect(_on_node_close_request.bind(graph_node))
	graph_node.property_changed.connect(_on_node_property_changed)
	
	# Add some padding inside the node
	graph_node.theme_override_constants/margin_left = 12
	graph_node.theme_override_constants/margin_right = 12
	graph_node.theme_override_constants/margin_top = 30
	graph_node.theme_override_constants/margin_bottom = 12
	graph_node.theme_override_constants/separation = 12
	
	# Set node color based on type
	if node_types.has(type):
		var style = StyleBoxFlat.new()
		style.bg_color = node_types[type]["color"]
		style.corner_radius_top_left = 8
		style.corner_radius_top_right = 8
		style.corner_radius_bottom_left = 8
		style.corner_radius_bottom_right = 8
		graph_node.add_theme_stylebox_override("frame", style)
		graph_node.add_theme_stylebox_override("selected_frame", style)
	
	# Add node name label
	var name_label = Label.new()
	name_label.text = graph_node.title
	graph_node.add_child(name_label)
	
	# Configure slots based on node type
	if node_types.has(type):
		for slot in node_types[type]["slots"]:
			var slot_container = HBoxContainer.new()
			
			# Add left label if there's a left slot
			if slot["left"]:
				var left_label = Label.new()
				left_label.text = "In"
				left_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				slot_container.add_child(left_label)
			else:
				# Add spacer if no left slot
				var spacer = Control.new()
				spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				slot_container.add_child(spacer)
			
			# Add right label if there's a right slot
			if slot["right"]:
				var right_label = Label.new()
				right_label.text = "Out"
				right_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				right_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				slot_container.add_child(right_label)
			
			# Add the slot container to the graph node
			graph_node.add_child(slot_container)
			
			# Set up the slot
			var slot_index = graph_node.get_child_count() - 1
			graph_node.set_slot_enabled_left(slot_index, slot["left"])
			graph_node.set_slot_enabled_right(slot_index, slot["right"])
			graph_node.set_slot_type_left(slot_index, slot["left_type"])
			graph_node.set_slot_type_right(slot_index, slot["right_type"])
			
			# Set slot colors with more vibrant colors and larger size
			if slot["left"]:
				graph_node.set_slot_color_left(slot_index, Color(0.2, 0.6, 1.0))
				graph_node.set_slot_draw_stylebox_left(slot_index, true)
			if slot["right"]:
				graph_node.set_slot_color_right(slot_index, Color(1.0, 0.6, 0.2))
				graph_node.set_slot_draw_stylebox_right(slot_index, true)
	
	# Initialize node properties
	if node_types.has(type) and node_types[type].has("properties"):
		graph_node.init_properties(node_types[type]["properties"].duplicate())
	
	# Add the node to the graph
	graph_edit.add_child(graph_node)
	node_counter += 1
	return graph_node

# Handle node connection requests
func _on_graph_edit_connection_request(from_node, from_port, to_node, to_port):
	graph_edit.connect_node(from_node, from_port, to_node, to_port)

# Handle node disconnection requests
func _on_graph_edit_disconnection_request(from_node, from_port, to_node, to_port):
	graph_edit.disconnect_node(from_node, from_port, to_node, to_port)

# Handle node deletion requests
func _on_graph_edit_delete_nodes_request(nodes):
	for node_name in nodes:
		var node = graph_edit.get_node(node_name)
		if node:
			node.queue_free()

# Handle close button on nodes
func _on_node_close_request(node):
	node.queue_free()
	
# Handle property changes in nodes
func _on_node_property_changed(node_name, property_name, value):
	print("Property changed: " + node_name + "." + property_name + " = " + str(value))
	# Here you can implement logic to process the property change
	# For example, update connected nodes, recalculate values, etc.

# Show export dialog
func _on_export_button_pressed():
	var dialog = ExportDialog.instantiate()
	add_child(dialog)
	dialog.export_confirmed.connect(_on_export_confirmed)
	dialog.popup_centered()

# Handle export confirmation
func _on_export_confirmed(format, path):
	print("Exporting graph as " + format + " to " + path)
	
	match format:
		"JSON":
			_export_as_json(path)
		"XML":
			_export_as_xml(path)
		"Python Script":
			_export_as_python(path)
		"GDScript":
			_export_as_gdscript(path)
		_:
			print("Unsupported export format: " + format)

# Export graph as JSON
func _export_as_json(path):
	# Reuse the save function
	_save_graph(path)

# Export graph as XML
func _export_as_xml(path):
	var data = {
		"nodes": [],
		"connections": []
	}
	
	# Collect node data
	for child in graph_edit.get_children():
		if child is GraphNode:
			var node_data = {
				"name": child.name,
				"title": child.title,
				"position": {"x": child.position_offset.x, "y": child.position_offset.y},
				"size": {"width": child.size.x, "height": child.size.y}
			}
			
			# Save node properties if it's a CustomGraphNode
			if child.get_script() == CustomGraphNode:
				node_data["properties"] = child.get_properties()
			
			data["nodes"].append(node_data)
	
	# Collect connection data
	var connections = graph_edit.get_connection_list()
	for connection in connections:
		data["connections"].append({
			"from_node": connection["from"],
			"from_port": connection["from_port"],
			"to_node": connection["to"],
			"to_port": connection["to_port"]
		})
	
	# Generate XML
	var xml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
	xml += "<NodeGraph>\n"
	
	# Add nodes
	xml += "  <Nodes>\n"
	for node in data["nodes"]:
		xml += "    <Node name=\"" + node["name"] + "\" title=\"" + node["title"] + "\">\n"
		xml += "      <Position x=\"" + str(node["position"]["x"]) + "\" y=\"" + str(node["position"]["y"]) + "\" />\n"
		xml += "      <Size width=\"" + str(node["size"]["width"]) + "\" height=\"" + str(node["size"]["height"]) + "\" />\n"
		
		# Add properties if available
		if node.has("properties"):
			xml += "      <Properties>\n"
			for prop_name in node["properties"]:
				var prop_value = node["properties"][prop_name]
				xml += "        <Property name=\"" + prop_name + "\" value=\"" + str(prop_value) + "\" />\n"
			xml += "      </Properties>\n"
		
		xml += "    </Node>\n"
	xml += "  </Nodes>\n"
	
	# Add connections
	xml += "  <Connections>\n"
	for connection in data["connections"]:
		xml += "    <Connection from_node=\"" + connection["from_node"] + "\" from_port=\"" + str(connection["from_port"]) + "\" "
		xml += "to_node=\"" + connection["to_node"] + "\" to_port=\"" + str(connection["to_port"]) + "\" />\n"
	xml += "  </Connections>\n"
	
	xml += "</NodeGraph>"
	
	# Write to file
	var file = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(xml)
	file.close()
	
	print("Graph exported as XML to: " + path)

# Export graph as Python script
func _export_as_python(path):
	var data = {
		"nodes": [],
		"connections": []
	}
	
	# Collect node data
	for child in graph_edit.get_children():
		if child is GraphNode:
			var node_data = {
				"name": child.name,
				"title": child.title,
				"position": {"x": child.position_offset.x, "y": child.position_offset.y},
				"type": child.title.split(" ")[0]
			}
			
			# Save node properties if it's a CustomGraphNode
			if child.get_script() == CustomGraphNode:
				node_data["properties"] = child.get_properties()
			
			data["nodes"].append(node_data)
	
	# Collect connection data
	var connections = graph_edit.get_connection_list()
	for connection in connections:
		data["connections"].append({
			"from_node": connection["from"],
			"from_port": connection["from_port"],
			"to_node": connection["to"],
			"to_port": connection["to_port"]
		})
	
	# Generate Python script
	var script = "#!/usr/bin/env python3\n"
	script += "# Generated by Node Editor\n\n"
	script += "class NodeGraph:\n"
	script += "    def __init__(self):\n"
	script += "        self.nodes = {}\n"
	script += "        self.setup_nodes()\n"
	script += "        self.connect_nodes()\n\n"
	
	script += "    def setup_nodes(self):\n"
	for node in data["nodes"]:
		script += "        # " + node["title"] + "\n"
		script += "        self.nodes['" + node["name"] + "'] = {\n"
		script += "            'type': '" + node["type"] + "',\n"
		script += "            'position': (" + str(node["position"]["x"]) + ", " + str(node["position"]["y"]) + "),\n"
		
		# Add properties if available
		if node.has("properties"):
			script += "            'properties': {\n"
			for prop_name in node["properties"]:
				var prop_value = node["properties"][prop_name]
				if typeof(prop_value) == TYPE_STRING:
					script += "                '" + prop_name + "': '" + str(prop_value) + "',\n"
				else:
					script += "                '" + prop_name + "': " + str(prop_value) + ",\n"
			script += "            },\n"
		
		script += "        }\n\n"
	
	script += "    def connect_nodes(self):\n"
	for connection in data["connections"]:
		script += "        # Connect " + connection["from_node"] + " to " + connection["to_node"] + "\n"
		script += "        self.connect('" + connection["from_node"] + "', " + str(connection["from_port"]) 
		script += ", '" + connection["to_node"] + "', " + str(connection["to_port"]) + ")\n"
	script += "\n"
	
	script += "    def connect(self, from_node, from_port, to_node, to_port):\n"
	script += "        # Implement connection logic here\n"
	script += "        pass\n\n"
	
	script += "    def process(self):\n"
	script += "        # Implement processing logic here\n"
	script += "        pass\n\n"
	
	script += "if __name__ == '__main__':\n"
	script += "    graph = NodeGraph()\n"
	script += "    graph.process()\n"
	
	# Write to file
	var file = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(script)
	file.close()
	
	print("Graph exported as Python script to: " + path)

# Export graph as GDScript
func _export_as_gdscript(path):
	var data = {
		"nodes": [],
		"connections": []
	}
	
	# Collect node data
	for child in graph_edit.get_children():
		if child is GraphNode:
			var node_data = {
				"name": child.name,
				"title": child.title,
				"position": {"x": child.position_offset.x, "y": child.position_offset.y},
				"type": child.title.split(" ")[0]
			}
			
			# Save node properties if it's a CustomGraphNode
			if child.get_script() == CustomGraphNode:
				node_data["properties"] = child.get_properties()
			
			data["nodes"].append(node_data)
	
	# Collect connection data
	var connections = graph_edit.get_connection_list()
	for connection in connections:
		data["connections"].append({
			"from_node": connection["from"],
			"from_port": connection["from_port"],
			"to_node": connection["to"],
			"to_port": connection["to_port"]
		})
	
	# Generate GDScript
	var script = "# Generated by Node Editor\n\n"
	script += "extends Node\n\n"
	script += "class_name NodeGraph\n\n"
	script += "var nodes = {}\n\n"
	
	script += "func _ready():\n"
	script += "\tsetup_nodes()\n"
	script += "\tconnect_nodes()\n\n"
	
	script += "func setup_nodes():\n"
	for node in data["nodes"]:
		script += "\t# " + node["title"] + "\n"
		script += "\tnodes[\"" + node["name"] + "\"] = {\n"
		script += "\t\t\"type\": \"" + node["type"] + "\",\n"
		script += "\t\t\"position\": Vector2(" + str(node["position"]["x"]) + ", " + str(node["position"]["y"]) + "),\n"
		
		# Add properties if available
		if node.has("properties"):
			script += "\t\t\"properties\": {\n"
			for prop_name in node["properties"]:
				var prop_value = node["properties"][prop_name]
				if typeof(prop_value) == TYPE_STRING:
					script += "\t\t\t\"" + prop_name + "\": \"" + str(prop_value) + "\",\n"
				elif typeof(prop_value) == TYPE_COLOR:
					script += "\t\t\t\"" + prop_name + "\": Color(" + str(prop_value.r) + ", " + str(prop_value.g) + ", " + str(prop_value.b) + ", " + str(prop_value.a) + "),\n"
				else:
					script += "\t\t\t\"" + prop_name + "\": " + str(prop_value) + ",\n"
			script += "\t\t},\n"
		
		script += "\t}\n\n"
	
	script += "func connect_nodes():\n"
	for connection in data["connections"]:
		script += "\t# Connect " + connection["from_node"] + " to " + connection["to_node"] + "\n"
		script += "\tconnect_node(\"" + connection["from_node"] + "\", " + str(connection["from_port"]) 
		script += ", \"" + connection["to_node"] + "\", " + str(connection["to_port"]) + ")\n"
	script += "\n"
	
	script += "func connect_node(from_node, from_port, to_node, to_port):\n"
	script += "\t# Implement connection logic here\n"
	script += "\tpass\n\n"
	
	script += "func process():\n"
	script += "\t# Implement processing logic here\n"
	script += "\tpass\n"
	
	# Write to file
	var file = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(script)
	file.close()
	
	print("Graph exported as GDScript to: " + path)

# Save the current graph to a file
func _on_save_button_pressed():
	var save_dialog = FileDialog.new()
	save_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	save_dialog.access = FileDialog.ACCESS_FILESYSTEM
	save_dialog.filters = ["*.json ; JSON Files"]
	save_dialog.title = "Save Node Graph"
	save_dialog.current_path = "res://node_graph.json"
	save_dialog.file_selected.connect(_save_graph)
	add_child(save_dialog)
	save_dialog.popup_centered(Vector2(800, 600))

# Load a graph from a file
func _on_load_button_pressed():
	var load_dialog = FileDialog.new()
	load_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	load_dialog.access = FileDialog.ACCESS_FILESYSTEM
	load_dialog.filters = ["*.json ; JSON Files"]
	load_dialog.title = "Load Node Graph"
	load_dialog.file_selected.connect(_load_graph)
	add_child(load_dialog)
	load_dialog.popup_centered(Vector2(800, 600))

# Clear all nodes from the graph
func _on_clear_button_pressed():
	for child in graph_edit.get_children():
		if child is GraphNode:
			child.queue_free()
	node_counter = 0

# Save graph data to a JSON file
func _save_graph(path):
	var data = {
		"nodes": [],
		"connections": []
	}
	
	# Save nodes
	for child in graph_edit.get_children():
		if child is GraphNode:
			var node_data = {
				"name": child.name,
				"title": child.title,
				"position": {"x": child.position_offset.x, "y": child.position_offset.y},
				"size": {"width": child.size.x, "height": child.size.y}
			}
			
			# Save node properties if it's a CustomGraphNode
			if child.get_script() == CustomGraphNode:
				node_data["properties"] = child.get_properties()
			
			data["nodes"].append(node_data)
	
	# Save connections
	var connections = graph_edit.get_connection_list()
	for connection in connections:
		data["connections"].append({
			"from_node": connection["from"],
			"from_port": connection["from_port"],
			"to_node": connection["to"],
			"to_port": connection["to_port"]
		})
	
	# Write to file
	var file = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "  "))
	file.close()
	
	print("Graph saved to: " + path)

# Load graph data from a JSON file
func _load_graph(path):
	# Clear existing graph
	_on_clear_button_pressed()
	
	# Read file
	var file = FileAccess.open(path, FileAccess.READ)
	var json_text = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(json_text)
	if error == OK:
		var data = json.data
		
		# Create nodes
		for node_data in data["nodes"]:
			var node_type = node_data["title"].split(" ")[0]
			var position = Vector2(node_data["position"]["x"], node_data["position"]["y"])
			var node = _add_node(node_type, position)
			node.title = node_data["title"]
			node.size = Vector2(node_data["size"]["width"], node_data["size"]["height"])
			
			# Load node properties if available
			if node_data.has("properties") and node.get_script() == CustomGraphNode:
				for prop_name in node_data["properties"]:
					node.set_property(prop_name, node_data["properties"][prop_name])
		
		# Create connections
		for connection in data["connections"]:
			graph_edit.connect_node(
				connection["from_node"],
				connection["from_port"],
				connection["to_node"],
				connection["to_port"]
			)
		
		print("Graph loaded from: " + path)
	else:
		print("Error parsing JSON: " + json.get_error_message())
