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
var _inventory_panel: PanelContainer
var _breakthrough_button: Button
var _market_balance: Label
var _meditate_button: Button
var _market_button: Button

func _style_panel(panel: PanelContainer) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.045, 0.065, 0.98)
	style.border_color = Color(0.30, 0.42, 0.55, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_hud()
	if not SaveManager.has_character():
		if is_instance_valid(player):
			player.set_physics_process(false)
		_show_creation()
	_update_hud()

func _process(delta: float) -> void:
	if is_meditating and is_instance_valid(player):
		var horizontal_speed := Vector2(player.velocity.x, player.velocity.z).length()
		if horizontal_speed > 0.2 or not player.is_on_floor():
			is_meditating = false
			_meditate_button.text = "Meditar"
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
	var inventory_button := Button.new()
	inventory_button.text = "Inventario"
	inventory_button.custom_minimum_size = Vector2(130, 52)
	inventory_button.pressed.connect(_toggle_inventory)
	actions.add_child(inventory_button)
	_breakthrough_button = Button.new()
	_breakthrough_button.text = "Avance de reino"
	_breakthrough_button.custom_minimum_size = Vector2(160, 52)
	_breakthrough_button.visible = false
	_breakthrough_button.pressed.connect(_attempt_breakthrough)
	actions.add_child(_breakthrough_button)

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
		if is_instance_valid(player):
			player.set_physics_process(true)
		_update_hud()
	)
	layout.add_child(create_button)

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
	_close_inventory()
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
	_market_panel.custom_minimum_size = Vector2(620, 440)
	_style_panel(_market_panel)
	add_child(_market_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	_market_panel.add_child(layout)
	var title := Label.new()
	title.text = "MERCADO ESPIRITUAL"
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
		row.add_theme_constant_override("separation", 14)
		var description := Label.new()
		description.text = "%s — %s" % [item[0], item[3]]
		description.custom_minimum_size.x = 360
		description.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(description)
		var buy := Button.new()
		buy.text = "Comprar %d piedras" % item[2]
		buy.custom_minimum_size = Vector2(180, 48)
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


func _toggle_inventory() -> void:
	is_meditating = false
	_meditate_button.text = "Meditar"
	if is_instance_valid(_inventory_panel):
		_close_inventory()
	else:
		_close_market()
		_show_inventory()

func _show_inventory() -> void:
	_inventory_panel = PanelContainer.new()
	_inventory_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_inventory_panel.position = Vector2(-230, -190)
	_inventory_panel.custom_minimum_size = Vector2(520, 400)
	_style_panel(_inventory_panel)
	add_child(_inventory_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	_inventory_panel.add_child(layout)
	var title := Label.new()
	title.text = "INVENTARIO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title)
	var inventory: Dictionary = SaveManager.data.get("inventory", {})
	for item_id in inventory.keys():
		var row := HBoxContainer.new()
		var item_label := Label.new()
		var display_name: String = str(item_id)
		if item_id == "Qi Pill":
			display_name = "Píldora de Qi"
		elif item_id == "Spirit Herb":
			display_name = "Hierba espiritual"
		elif item_id == "Jade Charm":
			display_name = "Amuleto de jade"
		item_label.text = "%s x %d" % [display_name, int(inventory[item_id])]
		item_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(item_label)
		if item_id == "Qi Pill" and int(inventory[item_id]) > 0:
			var use_button := Button.new()
			use_button.text = "Usar (+35 Qi)"
			use_button.pressed.connect(func() -> void:
				SaveManager.consume_item("Qi Pill")
				_close_inventory()
				_update_hud()
				_show_inventory()
			)
			row.add_child(use_button)
		layout.add_child(row)
	var close := Button.new()
	close.text = "Cerrar"
	close.pressed.connect(_close_inventory)
	layout.add_child(close)

func _close_inventory() -> void:
	if is_instance_valid(_inventory_panel):
		_inventory_panel.queue_free()
	_inventory_panel = null

func _attempt_breakthrough() -> void:
	if SaveManager.attempt_breakthrough():
		_update_hud()

func _update_hud() -> void:
	if not is_instance_valid(_hud):
		return
	if not SaveManager.has_character():
		_hud.text = "Cultivation 3D"
		return
	var path_name := "Luz" if SaveManager.data.get("cultivation_path") == "light" else "Oscuridad"
	var qi_now := float(SaveManager.data.get("qi", 0.0))
	var qi_limit := float(SaveManager.data.get("qi_max", 100.0))
	_hud.text = "%s | %s | %s | Qi: %d / %d | Piedras: %d" % [SaveManager.data.get("character_name", "Cultivador"), path_name, SaveManager.data.get("realm", "Mortal"), int(qi_now), int(qi_limit), int(SaveManager.data.get("spirit_stones", 0))]
	if is_instance_valid(_breakthrough_button):
		_breakthrough_button.visible = qi_now >= qi_limit and int(SaveManager.data.get("realm_index", 0)) < 7
