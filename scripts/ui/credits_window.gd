class_name CreditsWindow
extends Control
## Okno „Twórcy” (przycisk w menu głównym; na wzór okna z Watry): kto robi grę, czym powstały grafiki i dźwięki
## (nagrania CC0 - assets/watra/LICENSE_Kenney.txt i ZRODLA.md w Watrze) oraz informacja o silniku Godot wymagana
## przez jego licencję MIT - pełne licencje silnika i jego składników (Engine.get_license_text, get_copyright_info,
## get_license_info) pod przyciskiem „Licencje silnika”. Nazwiska i nazwy własne nie są tłumaczone.

const AUTHOR := "Krzysztof Słota"
const YEAR := "2026"
const GOLD := Color(1, 0.78, 0.35)
const TEXT := Color(1, 0.92, 0.78)
const DIM := Color(1, 0.85, 0.6, 0.7)
## Sekcje: [nagłówek do tłumaczenia, [[nazwa (bez tłumaczenia), opis do tłumaczenia], ...]].
const SECTIONS := [
	["Pomysł, projekt i prowadzenie gry", [[AUTHOR, ""]]],
	["Programowanie, narzędzia i pomoc przy projekcie", [
		["Claude (Anthropic)", "asystent AI w Claude Code, pod kierunkiem autora"]]],
	["Grafika", [
		["Watra", "postacie, potwory, przedmioty i ozdoby przeniesione z dużej gry na komputer"],
		["SpriteKiln", "postacie i potwory pixel-art z modeli opisanych w plikach"],
		["PixelLab (pixellab.ai)", "grafiki i efekty ataków pixel-art tworzone z pomocą AI"],
		["", "część grafik, podłóg lochów i efektów rysowana w kodzie gry"]]],
	["Dźwięki (licencja CC0 - domena publiczna)", [
		["Kenney (kenney.nl)", "RPG Audio, Impact Sounds, Interface Sounds, Music Jingles"],
		["qubodup", "Impact (opengameart.org)"],
		["Ben Jaszczak, Brian Nelson", "Medieval sound effects - Weapon impacts (opengameart.org)"],
		["lentikula", "Basic Spell Impacts (lentikula.itch.io)"],
		["", "pozostałe efekty syntezowane w kodzie gry"]]],
	["Silnik", [
		["Godot Engine (godotengine.org)", "licencja MIT"],
		["", "Copyright (c) 2014-present Godot Engine contributors. Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur."]]],
	["Testerzy", [
		["", "dziękujemy wszystkim, którzy grają we wczesne wersje i zgłaszają uwagi!"]]],
]

var licenses_button: Button
var close_button: Button
var _content: VBoxContainer
var _scroll: ScrollContainer
var _showing_licenses := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.05, 0.06, 1.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 12
	column.offset_right = -12
	column.offset_top = 10
	column.offset_bottom = -16
	column.add_theme_constant_override("separation", 8)
	add_child(column)
	var title := _label(tr("Twórcy"), 24, GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	_scroll = ScrollContainer.new()
	TouchUi.drag_scroll(_scroll)  # przewijanie palcem
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_scroll)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 4)
	_scroll.add_child(_content)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 8)
	column.add_child(buttons)
	licenses_button = _button(buttons, tr("Licencje silnika"))
	licenses_button.pressed.connect(toggle_licenses)
	close_button = _button(buttons, tr("Wróć"))
	close_button.pressed.connect(close)
	_show_credits()


## Pokazuje okno od początku listy twórców.
func open() -> void:
	if _showing_licenses:
		toggle_licenses()
	_scroll.scroll_vertical = 0
	visible = true


func close() -> void:
	visible = false


## Przełącza między listą twórców a pełnymi licencjami silnika.
func toggle_licenses() -> void:
	_showing_licenses = not _showing_licenses
	if _showing_licenses:
		_show_licenses()
	else:
		_show_credits()
	licenses_button.text = tr("Twórcy") if _showing_licenses else tr("Licencje silnika")
	_scroll.scroll_vertical = 0


## Lista twórców: tytuł gry, hasło, sekcje (SECTIONS) i prawa autorskie.
func _show_credits() -> void:
	_clear()
	var name_label := _label("Watra Mobile", 20, GOLD)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(name_label)
	var motto := _label(tr("Dopóki płonie ogień, Ostoja trwa"), 13, DIM)
	motto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(motto)
	for section: Array in SECTIONS:
		var head := _label(Lang.t(section[0]), 15, GOLD)
		head.custom_minimum_size.y = 26
		head.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		_content.add_child(head)
		for entry: Array in section[1]:
			_content.add_child(_label(entry_text(entry), 13, TEXT))
	var copyright := _label("\n© %s %s" % [YEAR, AUTHOR], 13, DIM)
	copyright.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(copyright)


## Wiersz sekcji: „nazwa - opis” (opis przetłumaczony; linia praw autorskich i nazwy bez tłumaczenia).
static func entry_text(entry: Array) -> String:
	var line: String = entry[0]
	var about: String = entry[1]
	if about != "" and not about.begins_with("Copyright"):
		about = Lang.t(about)
	if line != "" and about != "":
		return line + " - " + about
	return line if line != "" else about


## Pełne licencje silnika: licencja Godota, jego składniki (prawa autorskie, licencja) i treści tych licencji.
func _show_licenses() -> void:
	_clear()
	var parts: Array[String] = [tr("Ta gra używa silnika Godot Engine, dostępnego na licencji MIT:"), "",
			reflow(Engine.get_license_text()), "", tr("Składniki silnika i ich licencje:")]
	for component: Dictionary in Engine.get_copyright_info():
		parts.append("")
		parts.append("- %s" % component["name"])
		for part: Dictionary in component["parts"]:
			for owner: String in part["copyright"]:
				parts.append("  (c) %s" % owner)
			parts.append("  %s" % part["license"])
	var info := Engine.get_license_info()
	for license: String in info:
		parts.append("")
		parts.append("----- %s -----" % license)
		parts.append(reflow(str(info[license])))
	# jeden duży napis zamiast setek etykiet - lżej na telefonie
	var text := RichTextLabel.new()
	text.bbcode_enabled = false
	text.fit_content = true
	text.scroll_active = false
	text.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.mouse_filter = Control.MOUSE_FILTER_PASS
	text.add_theme_font_size_override("normal_font_size", 10)
	text.add_theme_color_override("default_color", TEXT)
	text.text = "\n".join(parts)
	_content.add_child(text)


## Tekst licencji łamany co 80 znaków -> akapity (pusta linia zostaje), żeby na wąskim ekranie łamał się sam.
static func reflow(text: String) -> String:
	var paragraphs := text.replace("\r", "").split("\n\n")
	var out: PackedStringArray = []
	for p in paragraphs:
		out.append(" ".join(p.split("\n")).strip_edges())
	return "\n\n".join(out)


func _clear() -> void:
	for child in _content.get_children():
		_content.remove_child(child)
		child.queue_free()


## Napis bez automatycznego tłumaczenia (tłumaczymy przed wstawieniem; nazwy własne zostają).
func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	return l


func _button(parent: Control, text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(150, 48)
	b.add_theme_font_size_override("font_size", 16)
	parent.add_child(b)
	return b
