extends Control

var hud
var panel
var modal
var world_viewport: SubViewport
var office_world
var world_container: SubViewportContainer
var toast_layer: CanvasLayer

func _ready() -> void:
    _build_ui()
    GameState.project_started.connect(_on_project_started)
    GameState.phase_advanced.connect(_on_phase_advanced)
    GameState.project_released.connect(_on_project_released)
    GameState.toast_requested.connect(show_toast)
    GameState.state_changed.connect(_on_state_changed)
    _show_start_screen()

func _build_ui() -> void:
    var vbox = VBoxContainer.new()
    vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    vbox.add_theme_constant_override("separation", 8)
    add_child(vbox)

    hud = load("res://scripts/ui/hud.gd").new()
    hud.custom_minimum_size = Vector2(0, 68)
    vbox.add_child(hud)

    var aspect = AspectRatioContainer.new()
    aspect.ratio = 320.0 / 200.0
    aspect.stretch_mode = AspectRatioContainer.STRETCH_FIT
    aspect.size_flags_vertical = Control.SIZE_EXPAND_FILL

    world_container = SubViewportContainer.new()
    world_container.stretch = true
    world_container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    world_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    world_container.size_flags_vertical = Control.SIZE_EXPAND_FILL

    world_viewport = SubViewport.new()
    world_viewport.size = Vector2i(320, 200)
    world_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    world_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST

    office_world = load("res://scripts/world/office_world.gd").new()
    world_viewport.add_child(office_world)
    world_container.add_child(world_viewport)
    aspect.add_child(world_container)
    vbox.add_child(aspect)

    panel = load("res://scripts/ui/panel.gd").new()
    panel.custom_minimum_size = Vector2(0, 220)
    panel.main_action.connect(_on_panel_action)
    vbox.add_child(panel)

    modal = load("res://scripts/ui/modal.gd").new()
    add_child(modal)

    toast_layer = CanvasLayer.new()
    toast_layer.layer = 200
    add_child(toast_layer)

func _on_state_changed() -> void:
    hud.refresh()
    panel.refresh()

func _on_project_started() -> void:
    office_world.notify_project_started()
    panel.refresh()

func _on_phase_advanced() -> void:
    office_world.notify_phase_advanced()
    panel.refresh()

func _on_project_released(_score: float, _revenue: int) -> void:
    office_world.notify_project_released()

func _on_panel_action(action: String) -> void:
    match action:
        "new_project": open_new_project_modal()
        "research": open_research_modal()
        "staff": open_staff_modal()
        "history": open_history_modal()
        "next_phase": GameState.next_phase()

func _show_start_screen() -> void:
    modal.build_start_screen(func(studio_name):
        GameState.new_game(studio_name)
        show_toast("Selamat datang di %s! 🎉" % GameState.studio)
    )

func open_new_project_modal() -> void:
    modal.build_new_project()

func open_research_modal() -> void:
    modal.build_research()

func open_staff_modal() -> void:
    modal.build_staff()

func open_history_modal() -> void:
    modal.build_history()

func show_result_modal(result: Dictionary) -> void:
    modal.build_result(result)

func show_toast(msg: String) -> void:
    var lbl = Label.new()
    lbl.text = msg
    lbl.add_theme_font_size_override("font_size", 13)
    lbl.add_theme_color_override("font_color", Color("#4a3018"))
    var sb = StyleBoxFlat.new()
    sb.bg_color = Color("#f0b020")
    sb.border_color = Color("#7a5028")
    sb.border_width_bottom = 4
    sb.border_width_top = 2
    sb.border_width_left = 2
    sb.border_width_right = 2
    sb.corner_radius_top_left = 22
    sb.corner_radius_top_right = 22
    sb.corner_radius_bottom_left = 22
    sb.corner_radius_bottom_right = 22
    sb.content_margin_left = 20
    sb.content_margin_right = 20
    sb.content_margin_top = 10
    sb.content_margin_bottom = 12
    lbl.add_theme_stylebox_override("normal", sb)
    lbl.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
    lbl.offset_top = -60
    lbl.offset_bottom = -20
    lbl.offset_left = -100
    lbl.offset_right = 100
    toast_layer.add_child(lbl)
    var tw = create_tween()
    tw.tween_interval(1.6)
    tw.tween_property(lbl, "modulate:a", 0.0, 0.3)
    tw.tween_callback(lbl.queue_free)