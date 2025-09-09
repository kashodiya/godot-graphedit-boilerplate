


extends Node

# This script sets up a simple HTTP server to allow remote control of the node editor
# It's useful for integrating with other applications

var server = TCPServer.new()
var port = 8080
var clients = []

func _ready():
	# Start the server
	if server.listen(port) == OK:
		print("Web server started on port " + str(port))
	else:
		print("Failed to start web server")
		return
	
	# Get reference to the main scene
	var main = get_tree().get_root().get_node("Main")
	
	# Print instructions
	print("Node Editor Web API:")
	print("- GET /nodes - List all nodes")
	print("- POST /nodes/add?type=<type>&x=<x>&y=<y> - Add a new node")
	print("- POST /connect?from=<node>&from_port=<port>&to=<node>&to_port=<port> - Connect nodes")
	print("- GET /export?format=<format>&path=<path> - Export the graph")

func _process(_delta):
	# Check for new connections
	if server.is_connection_available():
		var client = server.take_connection()
		clients.append(client)
	
	# Process existing connections
	for i in range(clients.size() - 1, -1, -1):
		var client = clients[i]
		
		if client.get_status() == StreamPeerTCP.STATUS_CONNECTED:
			if client.get_available_bytes() > 0:
				_handle_client_request(client)
		else:
			clients.remove_at(i)

func _handle_client_request(client):
	# Read the HTTP request
	var request = client.get_utf8_string(client.get_available_bytes())
	
	# Parse the request
	var lines = request.split("\n")
	if lines.size() == 0:
		_send_response(client, "400 Bad Request", "text/plain", "Invalid request")
		return
	
	var request_parts = lines[0].split(" ")
	if request_parts.size() < 2:
		_send_response(client, "400 Bad Request", "text/plain", "Invalid request format")
		return
	
	var method = request_parts[0]
	var path = request_parts[1]
	
	# Get reference to the main scene
	var main = get_tree().get_root().get_node("Main")
	
	# Handle different API endpoints
	if path.begins_with("/nodes") and method == "GET":
		# List all nodes
		var nodes = []
		for child in main.graph_edit.get_children():
			if child is GraphNode:
				var node_info = {
					"name": child.name,
					"title": child.title,
					"position": {
						"x": child.position_offset.x,
						"y": child.position_offset.y
					}
				}
				nodes.append(node_info)
		
		_send_response(client, "200 OK", "application/json", JSON.stringify({"nodes": nodes}))
	
	elif path.begins_with("/nodes/add") and method == "POST":
		# Add a new node
		var query = _parse_query_string(path.split("?")[1] if path.contains("?") else "")
		
		if not query.has("type"):
			_send_response(client, "400 Bad Request", "text/plain", "Missing 'type' parameter")
			return
		
		var type = query["type"]
		var x = float(query["x"]) if query.has("x") else 100
		var y = float(query["y"]) if query.has("y") else 100
		
		var node = main.call("_add_node", type, Vector2(x, y))
		
		_send_response(client, "200 OK", "application/json", JSON.stringify({
			"success": true,
			"node": node.name
		}))
	
	elif path.begins_with("/connect") and method == "POST":
		# Connect nodes
		var query = _parse_query_string(path.split("?")[1] if path.contains("?") else "")
		
		if not query.has("from") or not query.has("to") or not query.has("from_port") or not query.has("to_port"):
			_send_response(client, "400 Bad Request", "text/plain", "Missing connection parameters")
			return
		
		var from_node = query["from"]
		var from_port = int(query["from_port"])
		var to_node = query["to"]
		var to_port = int(query["to_port"])
		
		main.graph_edit.connect_node(from_node, from_port, to_node, to_port)
		
		_send_response(client, "200 OK", "application/json", JSON.stringify({
			"success": true
		}))
	
	elif path.begins_with("/export") and method == "GET":
		# Export the graph
		var query = _parse_query_string(path.split("?")[1] if path.contains("?") else "")
		
		if not query.has("format") or not query.has("path"):
			_send_response(client, "400 Bad Request", "text/plain", "Missing export parameters")
			return
		
		var format = query["format"]
		var export_path = query["path"]
		
		match format:
			"json":
				main.call("_export_as_json", export_path)
			"xml":
				main.call("_export_as_xml", export_path)
			"python":
				main.call("_export_as_python", export_path)
			"gdscript":
				main.call("_export_as_gdscript", export_path)
			_:
				_send_response(client, "400 Bad Request", "text/plain", "Unsupported format")
				return
		
		_send_response(client, "200 OK", "application/json", JSON.stringify({
			"success": true,
			"path": export_path
		}))
	
	else:
		# Return 404 for unknown endpoints
		_send_response(client, "404 Not Found", "text/plain", "Endpoint not found")

func _send_response(client, status, content_type, body):
	var response = "HTTP/1.1 " + status + "\r\n"
	response += "Content-Type: " + content_type + "\r\n"
	response += "Content-Length: " + str(body.length()) + "\r\n"
	response += "Access-Control-Allow-Origin: *\r\n"
	response += "\r\n"
	response += body
	
	client.put_data(response.to_utf8_buffer())

func _parse_query_string(query_string):
	var result = {}
	
	if query_string.is_empty():
		return result
	
	var pairs = query_string.split("&")
	for pair in pairs:
		var parts = pair.split("=")
		if parts.size() == 2:
			result[parts[0]] = parts[1]
	
	return result

func _exit_tree():
	# Close the server when the scene exits
	server.stop()
	
	# Close all client connections
	for client in clients:
		client.disconnect_from_host()
	
	print("Web server stopped")


