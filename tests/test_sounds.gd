extends SceneTree
## Test dźwięków, które się urywały (15.12.2026): Fx.sound gra w scenie, a nie w węźle, który go wywołał (przedmiot,
## boss), więc znika dopiero po skończeniu; gra też przy zatrzymanej grze. Końcówki plików sprawdza
## `python tools/sound_check.py` (ucięte nagrania).

var _failed := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String) -> void:
	if not ok:
		_failed += 1
	print(("OK   " if ok else "FAIL ") + what)


func _run() -> void:
	var scene := Node2D.new()
	root.add_child(scene)
	current_scene = scene
	var source := Node2D.new()
	scene.add_child(source)
	var player := Fx.sound(source, preload("res://assets/watra/legendary_pickup.ogg"), -4.0, 1.0)
	_check(player.get_parent() == scene and player.playing, "dźwięk gra w scenie, nie w źródle")
	_check(player.process_mode == Node.PROCESS_MODE_ALWAYS, "gra także przy pauzie")
	source.queue_free()
	await process_frame
	await process_frame
	_check(is_instance_valid(player) and player.playing, "źródło usunięte - dźwięk gra dalej")
	player.finished.emit()
	await process_frame
	_check(not is_instance_valid(player), "po skończeniu odtwarzacz znika")
	print("WYNIK: %s" % ("wszystko OK" if _failed == 0 else "%d błędów" % _failed))
	quit(1 if _failed else 0)

