

extends Window

signal export_confirmed(format, path)

@onready var format_option = $VBoxContainer/FormatOption
@onready var path_edit = $VBoxContainer/PathEdit
@onready var browse_button = $VBoxContainer/HBoxContainer/BrowseButton
@onready var export_button = $VBoxContainer/HBoxContainer2/ExportButton
@onready var cancel_button = $VBoxContainer/HBoxContainer2/CancelButton

var export_formats = {
	"JSON": ".json",
	"XML": ".xml",
	"Python Script": ".py",
	"GDScript": ".gd"
}

func _ready():
	# Connect signals
	browse_button.pressed.connect(_on_browse_button_pressed)
	export_button.pressed.connect(_on_export_button_pressed)
	cancel_button.pressed.connect(_on_cancel_button_pressed)
	
	# Populate format dropdown
	for format in export_formats:
		format_option.add_item(format)
	
	# Set default path
	path_edit.text = "res://exported_graph" + export_formats[format_option.get_item_text(format_option.selected)]
	
	# Connect format change signal
	format_option.item_selected.connect(_on_format_changed)

func _on_browse_button_pressed():
	var file_dialog = FileDialog.new()
	file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	
	# Set filters based on selected format
	var selected_format = format_option.get_item_text(format_option.selected)
	var extension = export_formats[selected_format]
	file_dialog.filters = ["*" + extension + " ; " + selected_format + " Files"]
	
	file_dialog.title = "Export Graph As " + selected_format
	file_dialog.current_path = path_edit.text
	file_dialog.file_selected.connect(_on_file_selected)
	add_child(file_dialog)
	file_dialog.popup_centered(Vector2(800, 600))

func _on_file_selected(path):
	path_edit.text = path

func _on_format_changed(index):
	# Update file extension in path
	var format = format_option.get_item_text(index)
	var extension = export_formats[format]
	
	# Replace extension in current path
	var path = path_edit.text
	var base_path = path
	
	# Remove existing extension if present
	for ext in export_formats.values():
		if path.ends_with(ext):
			base_path = path.substr(0, path.length() - ext.length())
			break
	
	# Add new extension
	path_edit.text = base_path + extension

func _on_export_button_pressed():
	var format = format_option.get_item_text(format_option.selected)
	var path = path_edit.text
	
	# Ensure path has correct extension
	var extension = export_formats[format]
	if not path.ends_with(extension):
		path += extension
	
	# Emit signal with selected format and path
	emit_signal("export_confirmed", format, path)
	queue_free()

func _on_cancel_button_pressed():
	queue_free()

