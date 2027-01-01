extends RefCounted
class_name SaveManager

const SAVE_PATH := "user://empire_tycoon_save.json"
const BACKUP_PATH := "user://empire_tycoon_save.backup.json"


static func save_data(data: Dictionary) -> bool:
	# Only replace the backup with a readable dictionary save.
	if FileAccess.file_exists(SAVE_PATH):
		var previous_content := FileAccess.get_file_as_string(SAVE_PATH)
		if not previous_content.is_empty():
			var previous_parser := JSON.new()
			if previous_parser.parse(previous_content) == OK and previous_parser.data is Dictionary:
				var backup_file := FileAccess.open(BACKUP_PATH, FileAccess.WRITE)
				if backup_file != null:
					backup_file.store_string(previous_content)
					backup_file.flush()
					backup_file.close()

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Unable to open save file: %s" % FileAccess.get_open_error())
		return false

	file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	var write_succeeded := file.get_error() == OK
	file.close()
	return write_succeeded


static func load_data() -> Dictionary:
	var primary := _read_dictionary(SAVE_PATH)
	if not primary.is_empty():
		return primary

	var backup := _read_dictionary(BACKUP_PATH)
	if not backup.is_empty():
		push_warning("Primary save is invalid. Recovered the previous backup.")
		return backup

	return {}


static func _read_dictionary(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}

	var content := FileAccess.get_file_as_string(path)
	if content.is_empty():
		return {}

	var parser := JSON.new()
	var error := parser.parse(content)
	if error != OK:
		push_warning("Unable to parse save file '%s': %s" % [path, parser.get_error_message()])
		return {}

	if parser.data is Dictionary:
		return parser.data

	push_warning("Save file '%s' does not contain a dictionary." % path)
	return {}
