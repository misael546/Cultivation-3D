extends Control
## First-run character creation, local Qi HUD, meditation and cave-only parchment market.

var player: CharacterBody3D
var is_meditating := false
var market_open := false
var _save_timer := 0.0
var _near_parchment := false

var _hud: Label
var _creation_panel: PanelContainer
var _market_panel: PanelContainer
var _market_balance: Label
var _meditate_button: Button
var _market_button: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_hud()
	if not SaveManager.has_character():
		_show_creation()
	else:
		_apply_character_appearance()
	_update_hud()

func _process(delta: float) -> void:
	if is_meditating and SaveManager.has_character():
		SaveManager.data["qi"] = minf(float(SaveManager.data.get("qi", 0.0)) + delta * 1.5, float(SaveManager.data.get("qi_max", 100.0)))
		_save_timer += delta
		if _save_timer >= 5.0:
			_save_timer = 0.0
			SaveManager.save_game()
	_update_hud()

func _build_hud() -> void:
	var top := VBoxContainer.new()
	top.position = Vector2(18, 14)
	top.add_theme_constant_override("separation", 5)
	add_child(top)
	_hud = Label.new()
	_hud.add_theme_font_size_override("font_size", 18)
	top.add_child(_hud)

	var actions := HBoxContainer.new()
	actions.position = Vector2(18, 76)
	actions.add_theme_constant_override("separation", 10)
	add_child(actions)
	_meditate_button = Button.new()
	_meditate_button.text = "Meditar"
	_meditate_button.custom_minimum_size = Vector2(130, 52)
	_meditate_button.pressed.connect(_toggle_meditation)
	actions.add_child(_meditate_button)
	_market_button = Button.new()
	_market_button.text = "Pergamino"
	_market_button.custom_minimum_size = Vector2(140, 52)
	_market_button.visible = false
	_market_button.pressed.connect(_toggle_market)
	actions.add_child(_market_button)

func _show_creation() -> void:
	_creation_panel = PanelContainer.new()
	_creation_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_creation_panel.position = Vector2(-210, -190)
	_creation_panel.custom_minimum_size = Vector2(420, 380)
	add_child(_creation_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	_creation_panel.add_child(layout)
	var title := Label.new()
	title.text = "DESPIERTA, CULTIVADOR"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	layout.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Crea tu personaje y elige tu primer camino."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(subtitle)
	var name_input := LineEdit.new()
	name_input.placeholder_text = "Nombre del cultivador"
	name_input.max_length = 20
	layout.add_child(name_input)
	var path_choice := OptionButton.new()
	path_choice.add_item("Cultivación de Luz", 0)
	path_choice.add_item("Cultivación Oscura", 1)
	layout.add_child(path_choice)
	var create_button := Button.new()
	create_button.text = "Entrar en mi cueva"
	create_button.custom_minimum_size.y = 54
	create_button.pressed.connect(func() -> void:
		var chosen_name := name_input.text.strip_edges()
		if chosen_name.is_empty():
			name_input.placeholder_text = "Escribe un nombre primero"
			return
		var path := "light" if path_choice.selected == 0 else "dark"
		SaveManager.create_character(chosen_name, path)
		_creation_panel.queue_free()
		_creation_panel = null
		_apply_character_appearance()
		_update_hud()
	)
	layout.add_child(create_button)

func _apply_character_appearance() -> void:
	if not is_instance_valid(player):
		return
	var visual := player.get_node_or_null("BodyVisual") as MeshInstance3D
	if visual == null:
		return
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.55, 0.78, 1.0) if SaveManager.data.get("cultivation_path", "light") == "light" else Color(0.48, 0.30, 0.62)
	material.metallic = 0.12
	material.roughness = 0.5
	visual.material_override = material

func _toggle_meditation() -> void:
	if not SaveManager.has_character() or market_open:
		return
	is_meditating = not is_meditating
	_meditate_button.text = "Dejar de meditar" if is_meditating else "Meditar"

func set_near_parchment(is_near: bool) -> void:
	_near_parchment = is_near
	_market_button.visible = is_near and SaveManager.has_character()
	if not is_near:
		_close_market()

func _toggle_market() -> void:
	if not _near_parchment:
		return
	market_open = not market_open
	if market_open:
		is_meditating = false
		_meditate_button.text = "Meditar"
		_show_market()
	else:
		_close_market()

func _show_market() -> void:
	if is_instance_valid(_market_panel):
		_market_panel.queue_free()
	_market_panel = PanelContainer.new()
	_market_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_market_panel.position = Vector2(-260, -230)
	_market_panel.custom_minimum_size = Vector2(520, 460)
	add_child(_market_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	_market_panel.add_child(layout)
	var title := Label.new()
	title.text = "📜 MERCADO ESPIRITUAL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	layout.add_child(title)
	_market_balance = Label.new()
	layout.add_child(_market_balance)
	for item in [
		["Píldora de Qi", "Qi Pill", 100, "Recupera una pequeña cantidad de Qi."],
		["Hierba espiritual", "Spirit Herb", 50, "Ingrediente para futuras recetas de alquimia."],
		["Amuleto sencillo", "Jade Charm", 300, "Un tesoro básico para el cultivador."]
	]:
		var row := HBoxContainer.new()
		var description := Label.new()
		description.text = "%s — %s" % [item[0], item[3]]
		description.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(description)
		var buy := Button.new()
		buy.text = "Comprar %d 💎" % item[2]
		buy.pressed.connect(_buy_item.bind(item[1], int(item[2])))
		row.add_child(buy)
		layout.add_child(row)
	var close := Button.new()
	close.text = "Cerrar mercado"
	close.pressed.connect(_close_market)
	layout.add_child(close)
	_update_market_balance()

func _buy_item(item_id: String, price: int) -> void:
	if SaveManager.purchase(item_id, price):
		_update_market_balance()
		_update_hud()
	else:
		_market_balance.text = "Piedras insuficientes."

func _update_market_balance() -> void:
	if is_instance_valid(_market_balance):
		_market_balance.text = "Piedras espirituales: %d" % int(SaveManager.data.get("spirit_stones", 0))

func _close_market() -> void:
	market_open = false
	if is_instance_valid(_market_panel):
		_market_panel.queue_free()
	_market_panel = null

func _update_hud() -> void:
	if not is_instance_valid(_hud):
		return
	if not SaveManager.has_character():
		_hud.text = "Cultivation 3D"
		return
	var path_name := "Luz" if SaveManager.data.get("cultivation_path") == "light" else "Oscuridad"
	_hud.text = "%s  |  %s  |  Qi: %d / %d  |  💎 %d" % [
		SaveManager.data.get("character_name", "Cultivador"),
		path_name,
		int(SaveManager.data.get("qi", 0.0)),
		int(SaveManager.data.get("qi_max", 100.0)),
		int(SaveManager.data.get("spirit_stones", 0))
	]
