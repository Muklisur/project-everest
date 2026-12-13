extends SceneTree

func _initialize() -> void:
	call_deferred("_check")

func _point(game: Node, kind: String) -> Dictionary:
	for item in game.points:
		if item.kind == kind:
			return item
	return {}

func _move_to_point(game: Node, point: Dictionary) -> void:
	game.player.position = point.node.position + Vector3.UP * 0.87

func _check() -> void:
	var game = (load("res://world.tscn") as PackedScene).instantiate()
	game.save_path = "res://fossil_release_check.cfg"
	root.add_child(game)
	await physics_frame
	await physics_frame
	game.set_physics_process(false)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("C:/Users/test/.codex/visualizations/2026/12/07/01a25246-b9c6-7182-932f-237a06551f55/everest-title-preview.png")
	assert(game.title_menu.visible and game.title_menu.save_button.disabled)
	assert(game.title_menu.load_button.disabled)
	assert(game.alpine_material.get_shader_parameter("snow_albedo") is Texture2D)
	game.title_menu.start_button.pressed.emit()
	assert(game.expedition_started and not game.title_menu.visible and int(game.checkpoint) == 5)
	assert(game.view_axes[0].get_child_count() >= 12 and game.ski_models[0].mesh is ArrayMesh)
	assert(game.cave_fliers.size() == 5 and game.grappler.anchors.size() == 13)
	assert(game.journey_map.ski_jumps.size() == 9 and game.journey_map.ski_route.size() > 200)
	var chests := 0
	for point in game.points:
		if point.kind == "cache":
			chests += 1
	assert(chests == 15)
	var chest := _point(game, "cache")
	var bandages: int = game.bandages
	game.player.position = chest.node.position
	game._interact(false)
	print("Chest test state: ", [chest.active, game.bandages, bandages, chest.loot_lid.rotation.x])
	assert(not chest.active and game.bandages == bandages + 1 and chest.loot_lid.rotation.x < -1.0)
	print("Title, new game, equipment, and assigned snow texture passed.")

	var ring: Vector3 = game.grappler.anchors[6]
	game.player.position = game._ground(game.PITCHES.keys()[0] - 5.0) + Vector3.UP
	game.camera.position = game.player.position + Vector3.UP * 0.65
	game.camera.look_at(ring)
	assert(game.grappler.find_target(game.camera, game.player) == 6, "Wall grapple ring blocked.")
	var lip := 87.0
	game.player.position = game._ground(lip, game._ski_offset(lip)) + Vector3.UP * 1.10
	game.player.velocity = Vector3.ZERO
	for tick in range(25):
		await physics_frame
		game._walk_step(1.0 / 60.0, Vector3.ZERO, 0.0, 0.0)
	assert(game.player.is_on_floor())
	game._set_skis(true)
	game.ski_velocity = Vector3.BACK * 8.0
	game.jump_buffer = 0.16
	game._ski_step(1.0 / 60.0, Vector3.BACK, false, 0.0)
	assert(game.jumping and game.player.velocity.y > 5.0 and not game.player.is_on_floor())
	game._set_skis(false)
	print("All regional cache points, chest rewards, fliers, cliff grapple aiming, and ski jump passed.")

	var at: Vector3 = game.vault_wall.position
	var outside := at + Vector3.BACK * 2.3
	var inside := at - Vector3.BACK * 1.9
	var wall: Dictionary = game._wall_ray(outside, inside)
	assert(not wall.is_empty() and wall.collider.get_parent() == game.vault_wall)
	var artifact: Dictionary
	for point in game.points:
		if point.save_id == game.FOSSIL_ARTIFACT:
			artifact = point
	assert(not artifact.is_empty() and not artifact.node.visible)
	var cache := _point(game, "vault_charge")
	_move_to_point(game, cache)
	game._interact(false)
	assert(game.cave_charges == 0 and not cache.node.visible)
	_move_to_point(game, _point(game, "vault_note"))
	game._interact(false)
	assert(game.vault_clue and cache.node.visible)
	_move_to_point(game, cache)
	game._interact(false)
	assert(game.cave_charges == 1 and not cache.active)
	_move_to_point(game, _point(game, "vault_wall"))
	game._interact(false)
	await physics_frame
	await physics_frame
	assert(game.vault_open and game.cave_charges == 0)
	assert(game._wall_ray(outside, inside).is_empty())
	assert(artifact.node.visible)
	_move_to_point(game, artifact)
	game._interact(false)
	assert(game.artifacts == 1 and not artifact.active)

	var rex: Dictionary
	var animated := {}
	for foe in game.foes:
		if foe.kind == "rex":
			rex = foe
		for tick in range(23):
			game._animate_enemy(foe, 0.035, 1.0 / 60)
		assert(is_finite(foe.model.rotation.x) and foe.gait > 0.0)
		animated[foe.kind] = true
	assert(animated.size() == 10)
	assert(rex.node is CharacterBody3D and rex.model.has_meta("jaw"))
	assert(rex.model.get_meta("limbs").size() == 2 and rex.model.scale.x > 2.0)
	var legion: Array = rex.model.get_meta("limbs")
	assert(absf(legion[0].root.rotation.x - legion[1].root.rotation.x) > 0.10)
	rex.windup = 0.16
	for k in range(12):
		game._animate_enemy(rex, 0.0, 1.0 / 60.0)
	assert(absf(rex.model.get_meta("jaw").rotation.x) > 0.10)
	game._damage_enemy(rex, 50)
	assert(rex.hp == 0 and not rex.bar.visible)
	print("Solid vault, clue and charge, opened passage, secret artifact, and ten enemy animation families passed.")

	game._open_title_menu()
	game.title_menu.save_button.pressed.emit()
	assert(not game.title_menu.load_button.disabled)
	game.cave_charges = 8
	game.title_menu.load_button.pressed.emit()
	assert(not game.title_menu.visible and game.vault_open and game.artifacts == 1 and game.cave_charges == 0)
	for tick in range(12):
		await physics_frame
		game._physics_process(1.0 / 60.0)
	print("EVERest release checks passed.")
	quit(0)

