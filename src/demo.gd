

extends Node

# This script demonstrates how to create and manipulate nodes programmatically

func _ready():
	# Wait a moment before starting the demo
	await get_tree().create_timer(1.0).timeout
	
	# Get reference to the main scene
	var main = get_tree().get_root().get_node("Main")
	
	# Clear any existing nodes
	main.call("_on_clear_button_pressed")
	
	# Create nodes programmatically
	print("Creating demo nodes...")
	
	# Create an Input node
	var input_node = main.call("_add_node", "Input", Vector2(100, 200))
	
	# Create two Process nodes
	var process_node1 = main.call("_add_node", "Process", Vector2(400, 150))
	var process_node2 = main.call("_add_node", "Process", Vector2(400, 300))
	
	# Create an Output node
	var output_node = main.call("_add_node", "Output", Vector2(700, 200))
	
	# Wait a moment before making connections
	await get_tree().create_timer(0.5).timeout
	
	# Connect nodes
	print("Connecting nodes...")
	main.graph_edit.connect_node(input_node.name, 0, process_node1.name, 0)
	main.graph_edit.connect_node(input_node.name, 0, process_node2.name, 0)
	main.graph_edit.connect_node(process_node1.name, 0, output_node.name, 0)
	main.graph_edit.connect_node(process_node2.name, 0, output_node.name, 0)
	
	# Wait a moment before modifying properties
	await get_tree().create_timer(0.5).timeout
	
	# Modify node properties
	print("Setting node properties...")
	if input_node.get_script() == main.CustomGraphNode:
		input_node.set_property("value", 0.75)
		input_node.set_property("max", 2.0)
	
	if process_node1.get_script() == main.CustomGraphNode:
		process_node1.set_property("operation", "add")
		process_node1.set_property("factor", 1.5)
	
	if process_node2.get_script() == main.CustomGraphNode:
		process_node2.set_property("operation", "multiply")
		process_node2.set_property("factor", 2.0)
	
	if output_node.get_script() == main.CustomGraphNode:
		output_node.set_property("output_name", "final_result")
	
	print("Demo completed!")

