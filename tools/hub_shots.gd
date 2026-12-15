extends SceneTree
## Zrzuty bazy (Ostoi): widok gracza przy Watrze i widok z daleka na całą polanę (kamera oddalona).
## Użycie: SCRIPT=tools/hub_shots.gd tools/screenshot.sh <prefiks> (rozdzielczość jako RESOLUTION)
## Pliki: <prefiks>_1_gracz.png, <prefiks>_2_calosc.png, <prefiks>_3_dol.png

var _prefix := "/tmp/hub"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_prefix = args[0]
	root.get_node("Game").save_path = "user://test_savegame.json"
	_run.call_deferred()


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s_%s.png" % [_prefix, name])


func _run() -> void:
	var game: Node = root.get_node("Game")
	DirAccess.remove_absolute(game.save_path)
	game.load_game()
	game.reset_hero()
	game.embers = 430
	game.best_level = 4
	var arena: Node = load("res://scenes/prototype.tscn").instantiate()
	root.add_child(arena)
	await create_timer(1.0).timeout
	await _shot("1_gracz")
	var cam: Camera2D = arena.hero.get_node_or_null("Camera2D")
	if cam == null:
		for c in arena.hero.get_children():
			if c is Camera2D:
				cam = c
	cam.position_smoothing_enabled = false
	for c in arena.get_children():
		if c is CanvasLayer:
			c.visible = false
	var view: Vector2 = root.get_visible_rect().size
	var area: Rect2 = arena.area
	var z := minf(view.x / area.size.x, view.y / area.size.y)
	cam.zoom = Vector2(z, z)
	cam.global_position = area.get_center()
	cam.position = area.get_center() - arena.hero.position
	await create_timer(0.5).timeout
	await _shot("2_calosc")
	quit()
