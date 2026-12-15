extends SceneTree
## Test okna „Twórcy” (CreditsWindow) z menu głównego: przycisk otwiera okno z autorem, narzędziami i informacją
## o licencji MIT silnika Godot, „Licencje silnika” pokazuje pełne licencje (Engine.get_license_text), przyciski
## mają co najmniej 44 px, „Wróć” i „wstecz” zamykają okno; opisy tłumaczą się, nazwy własne nie.

const MENU := "res://scenes/main_menu.tscn"

var _failed := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String) -> void:
	if not ok:
		_failed += 1
	print(("OK   " if ok else "FAIL ") + what)


func _all_text(node: Node) -> String:
	var out := ""
	for child in node.get_children():
		if child is Label:
			out += (child as Label).text + "\n"
		elif child is RichTextLabel:
			out += (child as RichTextLabel).text + "\n"
	return out


func _run() -> void:
	var game: Node = root.get_node("Game")
	game.save_path = "user://test_savegame.json"  # ustawienia testowe
	game.set_language("pl")
	change_scene_to_file(MENU)
	await process_frame
	await process_frame
	var menu: Node = current_scene
	_check(menu.credits_button.custom_minimum_size.y >= 44, "przycisk „Twórcy” w menu, 44 px")
	menu.credits_button.pressed.emit()
	await process_frame
	var credits: CreditsWindow = menu.credits
	_check(credits != null and credits.visible, "przycisk otwiera okno")
	var text := _all_text(credits._content)
	_check(text.contains(CreditsWindow.AUTHOR) and text.contains("Claude (Anthropic)") and text.contains("SpriteKiln"),
			"autor, Claude i narzędzia na liście")
	_check(text.contains("Godot Engine") and text.contains("licencja MIT"), "wzmianka o silniku i licencji MIT")
	_check(credits.licenses_button.custom_minimum_size.y >= 44 and credits.close_button.custom_minimum_size.y >= 44,
			"przyciski okna 44 px")
	credits.licenses_button.pressed.emit()
	await process_frame
	text = _all_text(credits._content)
	_check(text.contains(Engine.get_license_text().substr(0, 40)) and text.contains("Permission is hereby granted, free of charge, to any person obtaining a copy of") and credits.licenses_button.text == "Twórcy",
			"„Licencje silnika” - pełna licencja, przycisk wraca do twórców")
	credits.close_button.pressed.emit()
	_check(not credits.visible, "„Wróć” zamyka okno")
	credits.open()
	_check(_all_text(credits._content).contains("Claude"), "ponowne otwarcie zaczyna od listy twórców")
	menu._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	_check(not credits.visible, "„wstecz” zamyka okno")
	game.set_language("en")
	_check(CreditsWindow.entry_text(["Godot Engine (godotengine.org)", "licencja MIT"]) == "Godot Engine (godotengine.org) - MIT license",
			"opis po angielsku, nazwa bez zmian")
	game.set_language("pl")
	DirAccess.remove_absolute(game.settings_path)
	DirAccess.remove_absolute("user://test_savegame.json")
	print("WYNIK: %s" % ("wszystko OK" if _failed == 0 else "%d błędów" % _failed))
	quit(1 if _failed else 0)
