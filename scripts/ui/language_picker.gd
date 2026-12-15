class_name LanguagePicker
extends Control
## Wybór języka na cały ekran: przy pierwszym uruchomieniu (Game.language == "") i z przycisku języka w menu.
## Napis u góry jest w obu językach naraz, a przyciski noszą nazwy języków w nich samych (Lang.LANGUAGES), więc
## nic tu nie przechodzi przez tłumaczenie. Język telefonu stoi na pierwszym miejscu. Sygnał `chosen` z kodem języka.

signal chosen(code: String)

const GOLD := Color(1, 0.78, 0.35)
const DIM := Color(0.85, 0.8, 0.72)
## Nagłówek i dopisek w obu językach (celowo bez tłumaczenia - translations/pomijane.txt).
const HEADER := "Wybierz język\nChoose language"
const NOTE := "Zmienisz go później w menu.\nYou can change it later in the menu."

## Przyciski języków (kod -> przycisk), w kolejności na ekranie.
var buttons := {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.05, 0.06, 1.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.add_theme_constant_override("separation", 14)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(column)
	var fire := TextureRect.new()
	fire.texture = load("res://assets/icon.png")
	fire.custom_minimum_size = Vector2(96, 96)
	fire.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fire.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fire.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(fire)
	var header := Label.new()
	header.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	header.text = HEADER
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 22)
	header.add_theme_color_override("font_color", GOLD)
	column.add_child(header)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 10)
	column.add_child(gap)
	for code in order():
		var b := Button.new()
		b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		b.text = Lang.LANGUAGES[code]
		b.custom_minimum_size = Vector2(240, 56)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(_on_pressed.bind(code))
		column.add_child(b)
		buttons[code] = b
	var note := Label.new()
	note.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	note.text = "\n" + NOTE
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size", 13)
	note.add_theme_color_override("font_color", DIM)
	column.add_child(note)


## Kody języków do pokazania: najpierw język telefonu (jeśli gra go ma), potem reszta.
static func order() -> Array:
	var codes: Array = Lang.LANGUAGES.keys()
	var system := OS.get_locale_language()
	if codes.has(system):
		codes.erase(system)
		codes.push_front(system)
	return codes


func _on_pressed(code: String) -> void:
	chosen.emit(code)
