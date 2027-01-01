extends RefCounted
class_name SaveManager

const SAVE_PATH := "user://empire_tycoon_save.json"


static func save_data(data: Dictionary) -> bool:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Unable to open save file: %s" % FileAccess.get_open_error())
		return false

	file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	return true


static func load_data() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}

	var content := FileAccess.get_file_as_string(SAVE_PATH)
	var parsed: Variant = JSON.parse_string(content)
	if parsed is Dictionary:
		return parsed

	push_warning("Save file is invalid. Starting a new game.")
	return {}
