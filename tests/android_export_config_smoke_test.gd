extends SceneTree


func _init() -> void:
	var checks_passed := true
	var config := ConfigFile.new()
	var error := config.load("res://export_presets.cfg")
	if error != OK:
		push_error("Android export preset could not be loaded.")
		quit(1)
		return

	if config.get_value("preset.0", "name", "") != "Android":
		checks_passed = false
	if config.get_value("preset.0", "platform", "") != "Android":
		checks_passed = false
	if config.get_value("preset.0", "export_filter", "") != "all_resources":
		checks_passed = false
	if config.get_value("preset.0.options", "package/unique_name", "") != "com.vinz.empiretycoon":
		checks_passed = false
	if config.get_value("preset.0.options", "package/name", "") != "Empire Tycoon":
		checks_passed = false
	if not bool(config.get_value("preset.0.options", "architectures/arm64-v8a", false)):
		checks_passed = false
	for unsupported_arch in ["architectures/armeabi-v7a", "architectures/x86", "architectures/x86_64"]:
		if bool(config.get_value("preset.0.options", unsupported_arch, false)):
			checks_passed = false
	if config.get_value("preset.0.options", "custom_template/release", "") != "":
		checks_passed = false
	if int(ProjectSettings.get_setting("display/window/handheld/orientation", -1)) != 0:
		checks_passed = false
	if not bool(ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc", false)):
		checks_passed = false
	if bool(config.get_value("preset.0.options", "user_data_backup/allow", true)):
		checks_passed = false

	if not checks_passed:
		push_error("Empire Tycoon Android export configuration smoke test failed.")
		quit(1)
		return

	print("Empire Tycoon Android export configuration passed: landscape, ARM64, package identity, debug template defaults, and no release keystore secrets.")
	quit(0)
