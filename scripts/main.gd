extends Node3D
## Private offline cave prototype. The market parchment exists only inside this scene.

const PLAYER_SCENE: PackedScene = preload("res://player/player.tscn")
const MOBILE_CONTROLS_SCRIPT: Script = preload("res://ui/mobile_controls.gd")
const GAME_UI_SCRIPT: Script = preload("res://ui/game_ui.gd")

var _player: CharacterBody3D
var _save_elapsed := 0.0

func _ready() -> void:
	_build_environment()
	_build_cave()
	_build_fixed_parchment()
	_player = PLAYER_SCENE.instantiate() as CharacterBody3D
	_player.name = "Player"
	_player.add_to_group("player")
	_player.position = SaveManager.get_position() if SaveManager.has_character() else Vector3(0.0, 0.15, 2.0)
	add_child(_player)
	var character_fill := OmniLight3D.new()
	character_fill.name = "CharacterFillLight"
	character_fill.position = Vector3(0.0, 2.0, 2.2)
	character_fill.light_color = Color(0.82, 0.90, 1.0)
	character_fill.light_energy = 1.8
	character_fill.omni_range = 7.0
	character_fill.shadow_enabled = false
	_player.add_child(character_fill)

	var mobile_layer := CanvasLayer.new()
	mobile_layer.name = "MobileHUD"
	add_child(mobile_layer)
	var controls := Control.new()
	controls.name = "MobileControls"
	controls.set_script(MOBILE_CONTROLS_SCRIPT)
	controls.set("player", _player)
	controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mobile_layer.add_child(controls)

	var ui_layer := CanvasLayer.new()
	ui_layer.name = "GameInterface"
	add_child(ui_layer)
	var game_ui := Control.new()
	game_ui.name = "GameUI"
	game_ui.set_script(GAME_UI_SCRIPT)
	game_ui.set("player", _player)
	game_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(game_ui)
	var parchment_zone := get_node("ParchmentInteractionZone") as Area3D
	parchment_zone.body_entered.connect(func(body: Node3D) -> void:
		if body.is_in_group("player"):
			game_ui.call("set_near_parchment", true)
	)
	parchment_zone.body_exited.connect(func(body: Node3D) -> void:
		if body.is_in_group("player"):
			game_ui.call("set_near_parchment", false)
	)
	_apply_character_appearance(game_ui)

func _process(delta: float) -> void:
	if SaveManager.has_character() and is_instance_valid(_player):
		_save_elapsed += delta
		if _save_elapsed >= 4.0:
			_save_elapsed = 0.0
			SaveManager.set_position(_player.global_position)
			SaveManager.save_game()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		if SaveManager.has_character() and is_instance_valid(_player):
			SaveManager.set_position(_player.global_position)
			SaveManager.save_game()

func _apply_character_appearance(game_ui: Control) -> void:
	if game_ui.has_method("_apply_character_appearance"):
		game_ui.call("_apply_character_appearance")

func _build_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.46, 0.43, 0.39)
	environment.ambient_light_energy = 1.15
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	add_child(world_environment)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	key_light.light_energy = 0.75
	key_light.shadow_enabled = true
	add_child(key_light)

func _build_cave() -> void:
	_add_box("CaveFloor", Vector3(0, -0.25, 0), Vector3(14, 0.5, 18), Color(0.28, 0.29, 0.33))
	_add_box("BackWall", Vector3(0, 2.0, -9), Vector3(14, 4.5, 0.5), Color(0.23, 0.24, 0.29))
	_add_box("LeftWall", Vector3(-7, 2.0, 0), Vector3(0.5, 4.5, 18), Color(0.25, 0.26, 0.31))
	_add_box("RightWall", Vector3(7, 2.0, 0), Vector3(0.5, 4.5, 18), Color(0.17, 0.18, 0.22))
	_add_box("Ceiling", Vector3(0, 4.35, 0), Vector3(14, 0.5, 18), Color(0.20, 0.21, 0.26))
	_add_box("ExitLeftPillar", Vector3(-5.8, 1.8, 8.7), Vector3(2.4, 3.8, 0.5), Color(0.27, 0.26, 0.30))
	_add_box("ExitRightPillar", Vector3(5.8, 1.8, 8.7), Vector3(2.4, 3.8, 0.5), Color(0.20, 0.19, 0.22))
	_add_box("ExitLintel", Vector3(0, 3.55, 8.7), Vector3(9.2, 0.6, 0.5), Color(0.20, 0.19, 0.22))
	_add_exit_barrier()
	_add_box("InnerRidge", Vector3(0, 4.0, 0), Vector3(10.5, 0.45, 14.0), Color(0.14, 0.15, 0.19))
	_add_rock(Vector3(-6.25, 0.45, -6.5), Vector3(1.3, 1.0, 1.7), Color(0.22, 0.23, 0.27))
	_add_rock(Vector3(-6.1, 1.35, -6.0), Vector3(1.0, 1.15, 1.1), Color(0.28, 0.27, 0.29))
	_add_rock(Vector3(6.15, 0.5, -6.4), Vector3(1.5, 1.1, 1.5), Color(0.19, 0.20, 0.24))
	_add_rock(Vector3(6.25, 1.45, -5.9), Vector3(0.95, 1.0, 1.1), Color(0.26, 0.25, 0.28))
	_add_rock(Vector3(-6.2, 0.55, 2.8), Vector3(1.25, 1.15, 1.7), Color(0.24, 0.24, 0.28))
	_add_rock(Vector3(6.2, 0.5, 3.5), Vector3(1.4, 1.0, 1.3), Color(0.20, 0.21, 0.25))
	_add_rock(Vector3(-5.8, 0.28, -2.8), Vector3(0.55, 0.38, 0.82), Color(0.29, 0.27, 0.25))
	_add_rock(Vector3(-6.0, 0.32, 0.2), Vector3(0.72, 0.42, 0.48), Color(0.23, 0.24, 0.28))
	_add_rock(Vector3(5.9, 0.30, -3.1), Vector3(0.58, 0.40, 0.78), Color(0.24, 0.23, 0.27))
	_add_rock(Vector3(6.0, 0.24, 1.2), Vector3(0.64, 0.34, 0.52), Color(0.27, 0.25, 0.24))
	_add_rock(Vector3(-5.9, 0.30, 6.0), Vector3(0.72, 0.38, 0.54), Color(0.22, 0.23, 0.27))
	_add_rock(Vector3(5.8, 0.34, 6.2), Vector3(0.65, 0.42, 0.72), Color(0.25, 0.23, 0.25))
	for side in [-1.0, 1.0]:
		for i in range(5):
			var z := -7.0 + float(i) * 3.1
			var y := 0.75 + float((i * 2) % 3) * 0.85
			_add_rock(Vector3(side * 6.62, y, z), Vector3(0.38, 0.72, 1.0), Color(0.20 + 0.025 * i, 0.21 + 0.018 * i, 0.25 + 0.02 * i))
		_add_rock(Vector3(side * 5.4, 3.95, -4.5), Vector3(1.0, 0.42, 1.4), Color(0.19, 0.20, 0.24))
		_add_rock(Vector3(side * 5.1, 3.92, 3.4), Vector3(1.2, 0.48, 1.0), Color(0.22, 0.22, 0.26))
	_add_stalagmite(Vector3(-4.7, 0.0, -7.1), 1.0)
	_add_stalagmite(Vector3(4.4, 0.0, -7.0), 0.82)
	_add_stalagmite(Vector3(-4.8, 0.0, 6.8), 0.75)
	_add_stalagmite(Vector3(4.8, 0.0, 6.9), 0.92)
	_add_stalactite(Vector3(-3.6, 3.75, -5.8), 0.75)
	_add_stalactite(Vector3(2.8, 3.8, -6.5), 0.95)
	_add_stalactite(Vector3(-5.3, 3.75, 2.0), 0.65)
	_add_stalactite(Vector3(5.0, 3.75, 4.5), 0.8)
	_add_stalactite(Vector3(-1.4, 3.8, -7.0), 0.55)
	_add_stalactite(Vector3(1.1, 3.8, -6.8), 0.72)
	_add_stalactite(Vector3(-6.0, 3.7, -2.5), 0.48)
	_add_stalactite(Vector3(6.0, 3.7, 1.0), 0.58)
	_add_stalagmite(Vector3(-2.0, 0.0, -7.4), 0.55)
	_add_stalagmite(Vector3(1.6, 0.0, -7.2), 0.62)
	_add_cave_crystal(Vector3(-5.2, 0.0, -5.4), Color(0.20, 0.72, 1.0))
	_add_cave_crystal(Vector3(5.0, 0.0, -5.0), Color(0.62, 0.30, 1.0))
	_add_cave_crystal(Vector3(-5.4, 0.0, 4.5), Color(0.20, 0.72, 1.0))
	_add_cave_crystal(Vector3(-4.75, 0.0, -5.55), Color(0.25, 0.78, 1.0))
	_add_cave_crystal(Vector3(5.55, 0.0, -4.85), Color(0.68, 0.34, 1.0))
	_add_cave_crystal(Vector3(-5.85, 0.0, 4.9), Color(0.18, 0.62, 0.92))
	_add_glow_mushroom(Vector3(-4.1, 0.0, -2.8), Color(0.28, 0.86, 0.72))
	_add_glow_mushroom(Vector3(4.2, 0.0, -2.0), Color(0.60, 0.45, 1.0))
	_add_glow_mushroom(Vector3(-4.2, 0.0, 5.2), Color(0.30, 0.76, 0.92))
	_add_glow_mushroom(Vector3(4.6, 0.0, 5.7), Color(0.52, 0.42, 0.90))
	_add_torch(Vector3(-5.7, 2.3, -1.0))
	_add_torch(Vector3(5.7, 2.3, -1.0))
	_add_torch(Vector3(-5.7, 2.3, 6.0))
	_add_torch(Vector3(5.7, 2.3, 6.0))

func _build_fixed_parchment() -> void:
	var stand := StaticBody3D.new()
	stand.name = "Parchment"
	stand.position = Vector3(3.0, 0.0, -2.5)
	var pedestal_mesh := MeshInstance3D.new()
	var pedestal := CylinderMesh.new()
	pedestal.top_radius = 0.42
	pedestal.bottom_radius = 0.55
	pedestal.height = 0.65
	pedestal_mesh.position.y = 0.325
	pedestal_mesh.mesh = pedestal
	var stone_material := StandardMaterial3D.new()
	stone_material.albedo_color = Color(0.27, 0.25, 0.22)
	pedestal.material = stone_material
	stand.add_child(pedestal_mesh)
	var pedestal_collision := CollisionShape3D.new()
	var pedestal_shape := CylinderShape3D.new()
	pedestal_shape.radius = 0.55
	pedestal_shape.height = 0.65
	pedestal_collision.shape = pedestal_shape
	pedestal_collision.position.y = 0.325
	stand.add_child(pedestal_collision)
	var scroll_material := StandardMaterial3D.new()
	scroll_material.albedo_color = Color(0.88, 0.75, 0.48)
	scroll_material.roughness = 0.92
	var scroll := MeshInstance3D.new()
	scroll.name = "AncientParchment"
	var scroll_mesh := BoxMesh.new()
	scroll_mesh.size = Vector3(0.64, 0.78, 0.035)
	scroll.position = Vector3(0, 1.12, -0.055)
	scroll.mesh = scroll_mesh
	scroll_mesh.material = scroll_material
	stand.add_child(scroll)
	for y_offset in [0.70, 1.54]:
		var roller := MeshInstance3D.new()
		var roller_mesh := CylinderMesh.new()
		roller_mesh.top_radius = 0.055
		roller_mesh.bottom_radius = 0.055
		roller_mesh.height = 0.82
		roller_mesh.radial_segments = 8
		roller.mesh = roller_mesh
		roller.rotation_degrees.z = 90.0
		roller.position = Vector3(0, y_offset, -0.08)
		var roller_material := StandardMaterial3D.new()
		roller_material.albedo_color = Color(0.27, 0.14, 0.065)
		roller_material.roughness = 0.55
		roller_mesh.material = roller_material
		stand.add_child(roller)
	var seal := MeshInstance3D.new()
	var seal_mesh := SphereMesh.new()
	seal_mesh.radius = 0.09
	seal_mesh.height = 0.12
	seal.position = Vector3(0, 1.10, -0.105)
	seal.mesh = seal_mesh
	var seal_material := StandardMaterial3D.new()
	seal_material.albedo_color = Color(0.64, 0.16, 0.11)
	seal_material.metallic = 0.35
	seal_mesh.material = seal_material
	stand.add_child(seal)
	add_child(stand)

	var zone := Area3D.new()
	zone.name = "InteractionZone"
	zone.position = Vector3(3.0, 0.0, -2.5)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 2.4
	collision.shape = shape
	zone.add_child(collision)
	zone.name = "ParchmentInteractionZone"
	add_child(zone)

func _add_box(node_name: String, box_position: Vector3, box_size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = box_position
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = box_size
	mesh_instance.mesh = mesh
	var material := _make_rock_material(color)
	mesh.material = material
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box_size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)


func _make_rock_material(base_color: Color) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
uniform vec4 base_color : source_color = vec4(0.28, 0.30, 0.34, 1.0);
float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}
float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += noise2(p) * a;
		p *= 2.03;
		a *= 0.5;
	}
	return v;
}
void fragment() {
	vec2 p = UV * 24.0;
	vec2 cell = floor(p);
	vec2 local = fract(p);
	float nearest = 10.0;
	float second = 10.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 id = cell + g;
			vec2 feature = vec2(hash21(id), hash21(id + 19.7)) * 0.72 + 0.14;
			float d = length(g + feature - local);
			if (d < nearest) {
				second = nearest;
				nearest = d;
			} else if (d < second) {
				second = d;
			}
		}
	}
	float seams = smoothstep(0.012, 0.032, second - nearest);
	float grain = fbm(p * 2.8);
	float fleck = noise2(p * 31.0) * 0.12;
	vec3 stone = base_color.rgb * mix(0.72, 1.16, grain + fleck);
	ALBEDO = stone * mix(0.78, 1.0, seams);
	ROUGHNESS = 0.96;
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("base_color", base_color)
	return material

func _add_stalagmite(stalagmite_position: Vector3, height: float) -> void:
	var stalagmite := MeshInstance3D.new()
	stalagmite.name = "CaveStalagmite"
	stalagmite.position = stalagmite_position + Vector3(0.0, height * 0.5, 0.0)
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = 0.32
	mesh.height = height
	mesh.radial_segments = 7
	stalagmite.mesh = mesh
	mesh.material = _make_rock_material(Color(0.24, 0.23, 0.25))
	add_child(stalagmite)

func _add_rock(rock_position: Vector3, rock_scale: Vector3, rock_color: Color) -> void:
	var rock := MeshInstance3D.new()
	rock.name = "CaveRock"
	rock.add_to_group("cave_rocks")
	rock.position = rock_position
	rock.scale = rock_scale
	rock.rotation_degrees = Vector3(rock_position.z * 7.0, rock_position.x * 11.0, rock_position.z * 4.0)
	var mesh := SphereMesh.new()
	mesh.radial_segments = 7
	mesh.rings = 4
	rock.mesh = mesh
	var material := _make_rock_material(rock_color)
	mesh.material = material
	add_child(rock)
	# Small grounded fragments make the larger wall formations feel embedded in the cave.
	if rock_scale.x > 0.85:
		for index in range(3):
			var fragment := MeshInstance3D.new()
			fragment.name = "RockDebris"
			fragment.add_to_group("cave_rock_debris")
			fragment.position = Vector3(rock_position.x + (float(index) - 1.0) * rock_scale.x * 0.42, 0.12, rock_position.z + rock_scale.z * 0.28)
			fragment.scale = Vector3(0.18 + index * 0.035, 0.12 + index * 0.025, 0.16)
			var fragment_mesh := SphereMesh.new()
			fragment_mesh.radial_segments = 6
			fragment_mesh.rings = 3
			fragment.mesh = fragment_mesh
			fragment.material_override = StandardMaterial3D.new()
			var fragment_material := fragment.material_override as StandardMaterial3D
			fragment_material.albedo_color = rock_color.darkened(0.12)
			fragment_material.roughness = 1.0
			add_child(fragment)

func _add_stalactite(stalactite_position: Vector3, length: float) -> void:
	var stalactite := MeshInstance3D.new()
	stalactite.name = "CaveStalactite"
	stalactite.position = stalactite_position
	stalactite.rotation_degrees.x = 180.0
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = 0.28
	mesh.height = length
	mesh.radial_segments = 6
	stalactite.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.20, 0.21, 0.25)
	material.roughness = 1.0
	mesh.material = material
	add_child(stalactite)

func _add_cave_crystal(crystal_position: Vector3, crystal_color: Color) -> void:
	# Three differently sized prisms create a natural spirit-crystal cluster.
	var heights := [1.48, 0.96, 0.72]
	var widths := [0.25, 0.17, 0.135]
	var offsets := [Vector3.ZERO, Vector3(-0.34, 0.0, 0.12), Vector3(0.31, 0.0, -0.10)]
	for index in range(3):
		var crystal := MeshInstance3D.new()
		crystal.name = "SpiritCrystal"
		crystal.add_to_group("cave_spirit_crystals")
		var height: float = heights[index]
		crystal.position = crystal_position + offsets[index] + Vector3(0.0, height * 0.5, 0.0)
		crystal.rotation_degrees = Vector3(float(index - 1) * 5.0, float(index) * 31.0, float(index - 1) * 9.0)
		var crystal_mesh := CylinderMesh.new()
		crystal_mesh.top_radius = 0.0
		crystal_mesh.bottom_radius = widths[index]
		crystal_mesh.height = height
		crystal_mesh.radial_segments = 5
		crystal.mesh = crystal_mesh
		var crystal_material := StandardMaterial3D.new()
		crystal_material.albedo_color = crystal_color.lightened(float(index) * 0.08)
		crystal_material.emission_enabled = true
		crystal_material.emission = crystal_color * (0.38 if index == 0 else 0.24)
		crystal_material.roughness = 0.22
		crystal_material.metallic = 0.12
		crystal_mesh.material = crystal_material
		add_child(crystal)
	var glow := OmniLight3D.new()
	glow.name = "SpiritCrystalGlow"
	glow.position = crystal_position + Vector3(0.0, 0.85, 0.0)
	glow.light_color = crystal_color
	glow.light_energy = 0.72
	glow.omni_range = 4.5
	add_child(glow)

func _add_glow_mushroom(mushroom_position: Vector3, glow_color: Color) -> void:
	for index in range(3):
		var stem := MeshInstance3D.new()
		stem.name = "SpiritMushroomStem"
		var stem_mesh := CylinderMesh.new()
		stem_mesh.top_radius = 0.045
		stem_mesh.bottom_radius = 0.07
		stem_mesh.height = 0.28 + float(index % 2) * 0.08
		stem.mesh = stem_mesh
		stem.position = mushroom_position + Vector3(float(index - 1) * 0.18, stem_mesh.height * 0.5, 0.0)
		var stem_material := StandardMaterial3D.new()
		stem_material.albedo_color = Color(0.32, 0.39, 0.36)
		stem_mesh.material = stem_material
		add_child(stem)
		var cap := MeshInstance3D.new()
		cap.name = "SpiritMushroomCap"
		var cap_mesh := SphereMesh.new()
		cap_mesh.radius = 0.15
		cap_mesh.height = 0.13
		cap_mesh.radial_segments = 8
		cap_mesh.rings = 4
		cap.mesh = cap_mesh
		cap.position = stem.position + Vector3(0.0, stem_mesh.height * 0.48, 0.0)
		cap.scale = Vector3(1.0, 0.58, 1.0)
		var cap_material := StandardMaterial3D.new()
		cap_material.albedo_color = glow_color
		cap_material.emission_enabled = true
		cap_material.emission = glow_color * 0.75
		cap_material.roughness = 0.35
		cap_mesh.material = cap_material
		add_child(cap)

func _add_torch(torch_position: Vector3) -> void:
	var mount := MeshInstance3D.new()
	mount.name = "LanternWallMount"
	mount.position = torch_position + Vector3(0.0, -0.18, 0.22)
	var mount_mesh := BoxMesh.new()
	mount_mesh.size = Vector3(0.24, 0.12, 0.42)
	mount.mesh = mount_mesh
	var mount_material := StandardMaterial3D.new()
	mount_material.albedo_color = Color(0.16, 0.12, 0.09)
	mount_mesh.material = mount_material
	add_child(mount)
	var torch := MeshInstance3D.new()
	torch.name = "SpiritLantern"
	torch.position = torch_position
	var lantern_mesh := CylinderMesh.new()
	lantern_mesh.top_radius = 0.12
	lantern_mesh.bottom_radius = 0.17
	lantern_mesh.height = 0.38
	lantern_mesh.radial_segments = 8
	torch.mesh = lantern_mesh
	var lantern_material := StandardMaterial3D.new()
	lantern_material.albedo_color = Color(0.18, 0.10, 0.045)
	lantern_material.metallic = 0.65
	lantern_material.roughness = 0.35
	lantern_mesh.material = lantern_material
	add_child(torch)
	var flame := MeshInstance3D.new()
	flame.name = "LanternFlame"
	flame.position = torch_position + Vector3(0.0, 0.25, 0.0)
	var flame_mesh := SphereMesh.new()
	flame_mesh.radius = 0.105
	flame_mesh.height = 0.34
	flame_mesh.radial_segments = 7
	flame_mesh.rings = 4
	flame.mesh = flame_mesh
	var flame_material := StandardMaterial3D.new()
	flame_material.albedo_color = Color(1.0, 0.54, 0.16)
	flame_material.emission_enabled = true
	flame_material.emission = Color(1.0, 0.32, 0.06) * 2.2
	flame_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame_mesh.material = flame_material
	add_child(flame)
	var light := OmniLight3D.new()
	light.position = torch_position
	light.light_color = Color(1.0, 0.58, 0.30)
	light.light_energy = 1.25
	light.omni_range = 7.0
	add_child(light)

func _add_exit_barrier() -> void:
	var barrier := StaticBody3D.new()
	barrier.name = "SealedExit"
	barrier.position = Vector3(0.0, 1.7, 8.45)
	var barrier_mesh := MeshInstance3D.new()
	var plane := BoxMesh.new()
	plane.size = Vector3(8.9, 3.25, 0.18)
	barrier_mesh.mesh = plane
	barrier_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var barrier_material := StandardMaterial3D.new()
	barrier_material.albedo_color = Color(0.10, 0.38, 0.68, 0.22)
	barrier_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	barrier_material.emission_enabled = true
	barrier_material.emission = Color(0.06, 0.28, 0.65) * 0.65
	barrier_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	plane.material = barrier_material
	barrier_mesh.material_override = barrier_material
	barrier.add_child(barrier_mesh)
	var portal_ring := MeshInstance3D.new()
	portal_ring.name = "SpiritGateRing"
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 1.12
	ring_mesh.outer_radius = 1.20
	portal_ring.mesh = ring_mesh
	portal_ring.position = Vector3(0.0, 1.7, -0.12)
	portal_ring.rotation_degrees.x = 90.0
	var ring_material := StandardMaterial3D.new()
	ring_material.albedo_color = Color(0.16, 0.72, 0.94)
	ring_material.emission_enabled = true
	ring_material.emission = Color(0.05, 0.52, 0.92) * 1.4
	ring_material.metallic = 0.45
	ring_mesh.material = ring_material
	barrier.add_child(portal_ring)
	for side in [-1.0, 1.0]:
		for y in [0.85, 1.7, 2.55]:
			var rune := MeshInstance3D.new()
			var rune_mesh := SphereMesh.new()
			rune_mesh.radius = 0.075
			rune_mesh.height = 0.12
			rune.position = Vector3(side * 1.48, y, -0.13)
			rune.mesh = rune_mesh
			var rune_material := StandardMaterial3D.new()
			rune_material.albedo_color = Color(0.44, 0.82, 1.0)
			rune_material.emission_enabled = true
			rune_material.emission = Color(0.12, 0.65, 1.0)
			rune_mesh.material = rune_material
			barrier.add_child(rune)
	var barrier_collision := CollisionShape3D.new()
	var barrier_shape := BoxShape3D.new()
	barrier_shape.size = plane.size
	barrier_collision.shape = barrier_shape
	barrier.add_child(barrier_collision)
	add_child(barrier)
