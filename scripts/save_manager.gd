extends Node
## Local-only save data for the private cave. Online synchronization is intentionally not implemented yet.

const SAVE_PATH := "user://cultivation_save.json"
var data: Dictionary = {}

func _ready() -> void:
	load_game()

func has_character() -> bool:
	return bool(data.get("created", false))

func create_character(character_name: String, cultivation_path: String) -> void:
	data = {
		"created": true,
		"character_name": character_name.strip_edges(),
		"cultivation_path": cultivation_path,
		"qi": 0.0,
		"qi_max": 100.0,
		"spirit_stones": 500,
		"realm": "Mortal",
		"realm_index": 0,
		"position": [0.0, 0.15, 2.0],
		"inventory": {"Qi Pill": 2, "Spirit Herb": 3},
		"cave_level": 1
	}
	save_game()

func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not open local save file: %s" % FileAccess.get_open_error())
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		data = {}
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("Could not read local save file.")
		data = {}
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		data = parsed
	else:
		push_warning("Save data was invalid; starting a new character.")
		data = {}

func add_qi(amount: float) -> void:
	data["qi"] = minf(float(data.get("qi", 0.0)) + amount, float(data.get("qi_max", 100.0)))
	save_game()

func purchase(item_id: String, price: int, quantity: int = 1) -> bool:
	var total := price * quantity
	if quantity <= 0 or int(data.get("spirit_stones", 0)) < total:
		return false
	var inventory: Dictionary = data.get("inventory", {})
	inventory[item_id] = int(inventory.get(item_id, 0)) + quantity
	data["inventory"] = inventory
	data["spirit_stones"] = int(data.get("spirit_stones", 0)) - total
	save_game()
	return true

func get_position() -> Vector3:
	var saved: Array = data.get("position", [0.0, 0.15, 2.0])
	if saved.size() != 3:
		return Vector3(0.0, 0.15, 2.0)
	return Vector3(float(saved[0]), float(saved[1]), float(saved[2]))

func set_position(value: Vector3) -> void:
	data["position"] = [value.x, value.y, value.z]

func consume_item(item_id: String, quantity: int = 1) -> bool:
	var inventory: Dictionary = data.get("inventory", {})
	if quantity <= 0 or int(inventory.get(item_id, 0)) < quantity:
		return false
	if item_id == "Qi Pill" and float(data.get("qi", 0.0)) >= float(data.get("qi_max", 100.0)):
		return false
	inventory[item_id] = int(inventory.get(item_id, 0)) - quantity
	data["inventory"] = inventory
	if item_id == "Qi Pill":
		data["qi"] = minf(float(data.get("qi", 0.0)) + 35.0, float(data.get("qi_max", 100.0)))
	save_game()
	return true

func attempt_breakthrough() -> bool:
	var current_qi := float(data.get("qi", 0.0))
	var required_qi := float(data.get("qi_max", 100.0))
	if current_qi < required_qi:
		return false
	var realms := ["Mortal", "Refinamiento del cuerpo", "Recolección de Qi", "Fundación de cimientos", "Núcleo espiritual", "Alma naciente", "Transformación divina", "Ascensión celestial"]
	var next_index := int(data.get("realm_index", 0)) + 1
	if next_index >= realms.size():
		return false
	data["realm_index"] = next_index
	data["realm"] = realms[next_index]
	data["qi"] = 0.0
	data["qi_max"] = required_qi * 1.6
	save_game()
	return true
