extends Control
# Touch controls for phone players: left joystick to move, right FIRE button
# to shoot, small pause button top-right. The controls only appear when a
# touchscreen is available, so on PC the game looks and plays as before.
# Add this script to a Control node named "TouchControls" inside scenes/ui.tscn
# (child of the UI CanvasLayer). It builds its own buttons in code.

var move_vector := Vector2.ZERO
var firing := false

var _joy_base: Panel
var _joy_knob: Panel
var _fire_panel: Panel
var _fire_style: StyleBoxFlat
var _pause_panel: Panel
var _joy_touch := -1
var _fire_touch := -1

const JOY_RADIUS := 80.0


func _ready() -> void:
	add_to_group("touch_controls")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = DisplayServer.is_touchscreen_available() or ProjectSettings.get_setting("input_devices/pointing/emulate_touch_from_mouse", false)
	_build_controls()
	

func _build_controls() -> void:
	# Joystick base: bottom-left circle.
	_joy_base = _make_circle(240.0, Color(1, 1, 1, 0.10))
	_joy_base.anchor_top = 1.0
	_joy_base.anchor_bottom = 1.0
	_joy_base.offset_left = 30.0
	_joy_base.offset_top = -270.0
	_joy_base.offset_right = 270.0
	_joy_base.offset_bottom = -30.0
	add_child(_joy_base)
	# Joystick knob: smaller circle in the middle of the base.
	_joy_knob = _make_circle(100.0, Color(1, 1, 1, 0.35))
	_joy_knob.position = Vector2(70, 70)
	_joy_base.add_child(_joy_knob)
	# FIRE button: bottom-right circle with a label.
	_fire_panel = _make_circle(160.0, Color(1, 0.3, 0.2, 0.35))
	_fire_style = _fire_panel.get_theme_stylebox("panel") as StyleBoxFlat
	_fire_panel.anchor_left = 1.0
	_fire_panel.anchor_top = 1.0
	_fire_panel.anchor_right = 1.0
	_fire_panel.anchor_bottom = 1.0
	_fire_panel.offset_left = -200.0
	_fire_panel.offset_top = -200.0
	_fire_panel.offset_right = -40.0
	_fire_panel.offset_bottom = -40.0
	add_child(_fire_panel)
	_fire_panel.add_child(_make_label("FIRE", 30))
	# Pause button: small circle top-right (phones have no Esc key).
	_pause_panel = _make_circle(64.0, Color(1, 1, 1, 0.20))
	_pause_panel.anchor_left = 1.0
	_pause_panel.anchor_right = 1.0
	_pause_panel.offset_left = -84.0
	_pause_panel.offset_top = 20.0
	_pause_panel.offset_right = -20.0
	_pause_panel.offset_bottom = 84.0
	add_child(_pause_panel)
	_pause_panel.add_child(_make_label("II", 24))


func _make_circle(diameter: float, color: Color) -> Panel:
	var panel := Panel.new()
	panel.custom_minimum_size = Vector2(diameter, diameter)
	panel.size = Vector2(diameter, diameter)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(int(diameter / 2.0))
	style.set_border_width_all(2)
	style.border_color = Color(1, 1, 1, 0.45)
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _make_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			if _joy_touch == -1 and _joy_base.get_global_rect().grow(30.0).has_point(touch.position):
				_joy_touch = touch.index
				_update_joystick(touch.position)
			elif _fire_touch == -1 and _fire_panel.get_global_rect().grow(20.0).has_point(touch.position):
				_fire_touch = touch.index
				firing = true
				_fire_style.bg_color = Color(1, 0.3, 0.2, 0.65)
			elif _pause_panel.get_global_rect().grow(10.0).has_point(touch.position):
				var ui = get_parent()
				if ui != null and ui.has_method("toggle_pause") and ui.get("is_game_over") == false:
					ui.toggle_pause()
		else:
			if touch.index == _joy_touch:
				_joy_touch = -1
				move_vector = Vector2.ZERO
				_joy_knob.position = Vector2(70, 70)
			if touch.index == _fire_touch:
				_fire_touch = -1
				firing = false
				_fire_style.bg_color = Color(1, 0.3, 0.2, 0.35)
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _joy_touch:
			_update_joystick(drag.position)


func _update_joystick(touch_position: Vector2) -> void:
	var centre := _joy_base.get_global_rect().get_center()
	var offset := touch_position - centre
	if offset.length() > JOY_RADIUS:
		offset = offset.normalized() * JOY_RADIUS
	_joy_knob.position = Vector2(70, 70) + offset
	move_vector = offset / JOY_RADIUS
	if move_vector.length() < 0.15:
		move_vector = Vector2.ZERO
