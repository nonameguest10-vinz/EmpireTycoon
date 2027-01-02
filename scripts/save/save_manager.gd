extends RefCounted
class_name SaveManager

const SAVE_PATH := "user://empire_tycoon_save.json"
const BACKUP_PATH := "user://empire_tycoon_save.backup.json"


static func save_data(data: Dictionary, save_path: String = SAVE_PATH, backup_path: String = BACKUP_PATH) -> bool:
	# Only replace the backup with a readable dictionary save.
	if FileAccess.file_exists(save_path):
		var previous_content := FileAccess.get_file_as_string(save_path)
		if not previous_content.is_empty():
			var previous_parser := JSON.new()
			if previous_parser.parse(previous_content) == OK and previous_parser.data is Dictionary:
				var backup_file := FileAccess.open(backup_path, FileAccess.WRITE)
				if backup_file != null:
					backup_file.store_string(previous_content)
					backup_file.flush()
					backup_file.close()

	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		push_error("Unable to open save file %s: %s" % [save_path, FileAccess.get_open_error()])
		return false

	file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	var write_succeeded := file.get_error() == OK
	file.close()
	return write_succeeded


static func load_data(
	save_path: String = SAVE_PATH,
	backup_path: String = BACKUP_PATH,
	validator: Callable = Callable()
) -> Dictionary:
	var primary := _read_dictionary(save_path)
	if not primary.is_empty():
		if validator.is_null() or bool(validator.call(primary)):
			return primary
		push_warning("Primary save failed semantic validation. Attempting backup recovery.")

	var backup := _read_dictionary(backup_path)
	if not backup.is_empty():
		if validator.is_null() or bool(validator.call(backup)):
			push_warning("Primary save is invalid. Recovered the previous backup.")
			_restore_primary_from_backup(backup, save_path)
			return backup
		push_warning("Backup save also failed semantic validation.")

	return {}


static func _restore_primary_from_backup(data: Dictionary, save_path: String) -> bool:
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		push_warning("Recovered backup is available in memory, but the primary save could not be repaired.")
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	var restore_succeeded := file.get_error() == OK
	file.close()
	if not restore_succeeded:
		push_warning("Unable to fully restore the primary save from backup.")
	return restore_succeeded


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
