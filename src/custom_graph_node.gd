
extends GraphNode

# Signal emitted when a property value changes
signal property_changed(node_name, property_name, value)

# Node properties
var node_properties = {}

# Initialize the node with properties
func init_properties(properties: Dictionary):
	node_properties = properties
	_create_property_controls()

# Create UI controls for each property
func _create_property_controls():
	for prop_name in node_properties:
		var prop_value = node_properties[prop_name]
		var prop_container = HBoxContainer.new()
		prop_container.custom_minimum_size = Vector2(0, 36)
		prop_container.theme_override_constants/separation = 10
		
		# Add property label
		var label = Label.new()
		label.text = prop_name.capitalize()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.theme_override_font_sizes/font_size = 16
		prop_container.add_child(label)
		
		# Add appropriate control based on property type
		var control
		
		match typeof(prop_value):
			TYPE_BOOL:
				control = CheckBox.new()
				control.button_pressed = prop_value
				control.scale = Vector2(1.2, 1.2)
				control.toggled.connect(_on_bool_changed.bind(prop_name))
			
			TYPE_INT:
				control = SpinBox.new()
				control.min_value = -1000
				control.max_value = 1000
				control.value = prop_value
				control.custom_minimum_size = Vector2(120, 32)
				control.theme_override_font_sizes/font_size = 16
				control.value_changed.connect(_on_int_changed.bind(prop_name))
			
			TYPE_FLOAT:
				control = SpinBox.new()
				control.min_value = -1000.0
				control.max_value = 1000.0
				control.step = 0.1
				control.value = prop_value
				control.custom_minimum_size = Vector2(120, 32)
				control.theme_override_font_sizes/font_size = 16
				control.value_changed.connect(_on_float_changed.bind(prop_name))
			
			TYPE_STRING:
				control = LineEdit.new()
				control.text = prop_value
				control.custom_minimum_size = Vector2(120, 32)
				control.theme_override_font_sizes/font_size = 16
				control.text_changed.connect(_on_string_changed.bind(prop_name))
			
			TYPE_COLOR:
				control = ColorPickerButton.new()
				control.color = prop_value
				control.custom_minimum_size = Vector2(120, 32)
				control.color_changed.connect(_on_color_changed.bind(prop_name))
			
			_:
				control = Label.new()
				control.text = str(prop_value)
				control.theme_override_font_sizes/font_size = 16
		
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		prop_container.add_child(control)
		
		# Add the property container to the graph node
		add_child(prop_container)

# Property change handlers
func _on_bool_changed(value, prop_name):
	node_properties[prop_name] = value
	property_changed.emit(name, prop_name, value)

func _on_int_changed(value, prop_name):
	node_properties[prop_name] = value
	property_changed.emit(name, prop_name, value)

func _on_float_changed(value, prop_name):
	node_properties[prop_name] = value
	property_changed.emit(name, prop_name, value)

func _on_string_changed(value, prop_name):
	node_properties[prop_name] = value
	property_changed.emit(name, prop_name, value)

func _on_color_changed(value, prop_name):
	node_properties[prop_name] = value
	property_changed.emit(name, prop_name, value)

# Get all node properties
func get_properties() -> Dictionary:
	return node_properties

# Set a specific property value
func set_property(prop_name: String, value):
	if node_properties.has(prop_name):
		node_properties[prop_name] = value
		# Update the UI control
		for child in get_children():
			if child is HBoxContainer and child.get_child_count() >= 2:
				var label = child.get_child(0)
				if label is Label and label.text == prop_name:
					var control = child.get_child(1)
					match typeof(value):
						TYPE_BOOL:
							if control is CheckBox:
								control.button_pressed = value
						TYPE_INT, TYPE_FLOAT:
							if control is SpinBox:
								control.value = value
						TYPE_STRING:
							if control is LineEdit:
								control.text = value
						TYPE_COLOR:
							if control is ColorPickerButton:
								control.color = value
