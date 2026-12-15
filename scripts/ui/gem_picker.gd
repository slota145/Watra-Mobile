class_name GemPicker
extends Control
## Wybór kamienia wysuwany od dołu ekranu (ustalone z autorem 13.11.2026) - drogi wkładania kamieni:
## - karta umiejętności (`open_skill`, decyzje autora 26.11.2026 - zamiast gniazd i sakwy w zakładce „Kamienie”): u góry
##   5 gniazd umiejętności (zaznaczone - pierwsze puste), pod nimi tylko kamienie, które da się włożyć w zaznaczone
##   gniazdo, z „Włóż”/„Wymień”; okno zostaje otwarte, a zaznaczenie przechodzi na następne wolne gniazdo. Zajęte
##   gniazdo - jego kamień z „Wyjmij” i „Ulepsz”; zamknięte - „Otwórz” Kluczem Runicznym (drugie stuknięcie
##   potwierdza). Strzałki ‹ › w nagłówku - poprzednia / następna umiejętność (`skill_order`);
## - „najpierw gniazdo” (`open_item_socket`): lista tylko pasujących kamieni z sakwy, przy każdym
##   co zrobi w tej umiejętności albo w tym przedmiocie (Gems.support_text, Gems.jewel_text); kamień, którego nie da się
##   włożyć, jest przygaszony z powodem (kamienie unikalne innych umiejętności są ukryte - prośba autora 15.11.2026); u góry kamień, który już siedzi w gnieździe, z przyciskiem „Wyjmij”;
## - „najpierw kamień” (`open_gem` - stuknięcie kamienia w sakwie): opis kamienia i lista miejsc, gdzie pasuje (kamień
##   umiejętności - kupione umiejętności, szlachetny - założone przedmioty i torba), przy każdym działanie i „Włóż”
##   (w pierwsze wolne gniazdo). Klucz Runiczny - umiejętności z zamkniętymi gniazdami („Otwórz”), Dłuto Jubilera -
##   przedmioty z jednym gniazdem („Dorób”); oba z potwierdzeniem drugim stuknięciem.
## Kamień z sakwy ma też na górze „Ulepsz” (złoto + odpryski; okno zostaje otwarte z ulepszonym kamieniem),
## „Rozbij” (jedna sztuka, potwierdzenie drugim stuknięciem); kamień w gnieździe - „Ulepsz” w miejscu.
## Każdy przycisk ma co najmniej 44 px, „Zamknij” na dole pod kciukiem. Po włożeniu okno zamyka się (sygnał `changed`).
## Stan trzyma i zapisuje Game. Działa przy zatrzymanej grze.

signal changed
signal closed

const GOLD := Color(1, 0.78, 0.35)
const TEXT := Color(1, 0.92, 0.78)
const DIM := Color(1, 0.85, 0.6, 0.75)
const RED := Color(1, 0.5, 0.42)
const PUT_SOUND := preload("res://assets/watra/handleSmallLeather.ogg")
const GEM_SOUND := preload("res://assets/watra/glass_002.ogg")

## Tryb: "skill" (karta umiejętności), "item_socket" albo "gem".
var mode := ""
var skill := ""
var item: Dictionary = {}
var index := -1
var gem := ""
## Przycisk czekający na drugie stuknięcie (klucz, dłuto).
var armed := ""
var title_label: Label
var sub_label: Label
var list: VBoxContainer
var scroll: ScrollContainer
var close_button: Button
## Przyciski akcji w wierszach (do testów): klucz wiersza -> przycisk.
var actions := {}
## Karta umiejętności: umiejętności do przechodzenia strzałkami, pola 5 gniazd i strzałki.
var skill_order: Array = []
var socket_row: HBoxContainer
var card_slots: Array[GemSlot] = []
var prev_button: Button
var next_button: Button
var _panel: PanelContainer
var _game: Node


func _ready() -> void:
	_game = get_node("/root/Game")
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	gui_input.connect(func(e: InputEvent) -> void:
		if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed:
			close())
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.45)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	_panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.07, 0.06, 0.98)
	style.border_color = GOLD
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(10)
	_panel.add_theme_stylebox_override("panel", style)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_panel.offset_left = 8
	_panel.offset_right = -8
	_panel.offset_bottom = -8
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 5)
	_panel.add_child(col)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 4)
	col.add_child(header)
	prev_button = _arrow(header, "‹", -1)
	title_label = _label(header, "", 16, GOLD, true)  # zawijane - długa nazwa nie rozpycha okna poza ekran
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	next_button = _arrow(header, "›", 1)
	sub_label = _label(col, "", 11, DIM, true)
	socket_row = HBoxContainer.new()
	socket_row.alignment = BoxContainer.ALIGNMENT_CENTER
	socket_row.add_theme_constant_override("separation", 6)
	col.add_child(socket_row)
	for i in Gems.SKILL_SOCKETS:
		var slot := GemSlot.new(48.0)
		slot.index = i
		slot.pressed.connect(_on_card_socket.bind(i))
		socket_row.add_child(slot)
		card_slots.append(slot)
	scroll = ScrollContainer.new()
	TouchUi.drag_scroll(scroll)  # przewijanie palcem po wierszach i przyciskach
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)
	close_button = Button.new()
	close_button.text = tr("Zamknij")
	close_button.custom_minimum_size = Vector2(0, 48)
	close_button.add_theme_font_size_override("font_size", 14)
	close_button.pressed.connect(close)
	col.add_child(close_button)


## Karta umiejętności: jej gniazda i kamienie do włożenia; `order` - umiejętności pod strzałkami ‹ ›.
func open_skill(skill_id: String, order: Array = []) -> void:
	_open("skill")
	skill = skill_id
	skill_order = order
	index = _first_free(-1)
	_build()


## Gniazdo `i` przedmiotu (słownik z torby albo założony): pasujące kamienie szlachetne.
func open_item_socket(target: Dictionary, i: int) -> void:
	_open("item_socket")
	item = target
	index = i
	_build()


## Kamień (klucz, dłuto) z sakwy: gdzie pasuje i co tam zrobi.
func open_gem(id: String) -> void:
	_open("gem")
	gem = id
	_build()


func close() -> void:
	visible = false
	armed = ""
	closed.emit()


func _open(new_mode: String) -> void:
	mode = new_mode
	armed = ""
	skill = ""
	item = {}
	index = -1
	gem = ""
	title_label.remove_theme_color_override("font_color")
	title_label.add_theme_color_override("font_color", GOLD)
	socket_row.visible = new_mode == "skill"
	prev_button.visible = false
	next_button.visible = false
	visible = true


func _build() -> void:
	for c in list.get_children():
		list.remove_child(c)
		c.queue_free()
	actions.clear()
	match mode:
		"skill":
			_build_skill()
		"item_socket":
			_build_item_socket()
		"gem":
			_build_gem()
	_fit.call_deferred()


## Lista nie wyższa niż ok. 60% ekranu - reszta przewija się palcem.
func _fit() -> void:
	var limit := get_viewport_rect().size.y * 0.6
	scroll.custom_minimum_size = Vector2(0, minf(list.get_combined_minimum_size().y, limit))


# --- najpierw gniazdo ---

## Karta umiejętności: gniazda u góry, pod nimi - zależnie od zaznaczonego gniazda - kamień w nim (Wyjmij, Ulepsz),
## otwieranie kluczem (zamknięte) i kamienie z sakwy, które da się w nie włożyć.
func _build_skill() -> void:
	title_label.text = Skills.name_of(skill)
	var many := skill_order.size() > 1 and skill_order.has(skill)
	prev_button.visible = many
	next_button.visible = many
	var sockets: Array = _game.skill_sockets(skill)
	var open: int = _game.skill_open_count(skill)
	for i in Gems.SKILL_SOCKETS:
		card_slots[i].show_gem(sockets[i] if i < open else "", 0, i == index, i >= open)
	if index >= open:
		sub_label.text = tr("Gniazdo %d - zamknięte") % (index + 1)
		_key_row()
		return
	var current: String = sockets[index]
	sub_label.text = tr("Gniazdo %d - stuknij kamień, żeby go włożyć, albo inne gniazdo") % (index + 1) if current == "" \
			else tr("Gniazdo %d - wyjmij kamień albo wymień go na inny") % (index + 1)
	_current_row(current, Gems.support_text(current, skill) if current != "" else "")
	var fit: Array = []
	for id in _game.gem_list("support"):
		if _game.skill_socket_problem(skill, index, id) == "":
			fit.append(id)
	if fit.is_empty():
		_label(list, tr("Brak kamieni, które pasują do tego gniazda. Kamienie wypadają w lochach od poziomu %d.")
				% Gems.MIN_LEVEL, 12, DIM, true)
		return
	_label(list, tr("Kamienie z sakwy - co zrobią w: %s") % Skills.name_of(skill), 12, GOLD, true)
	for id in fit:
		var b := _row(id, Gems.icon_of(id), Gems.name_of(id), Gems.color_of(id), Gems.support_text(id, skill), "",
				tr("Wymień") if current != "" else tr("Włóż"))
		b.pressed.connect(func() -> void:
			if _game.socket_skill(skill, index, id):
				_card_done(PUT_SOUND, true))


## Zamknięte gniazdo: „Otwórz” Kluczem Runicznym (drugie stuknięcie potwierdza) albo skąd wziąć klucz.
func _key_row() -> void:
	var keys: int = _game.gem_count(Gems.KEY)
	if keys <= 0:
		_label(list, tr("Gniazdo zamknięte. Otwiera je Klucz Runiczny - rzadki łup ze skrzyni Wodza."), 12, DIM, true)
		return
	var b := _row("key", Gems.icon_of(Gems.KEY), Gems.name_of(Gems.KEY), Gems.color_of(Gems.KEY),
			tr("Otwiera kolejne gniazdo tej umiejętności (masz %d).") % keys, "",
			tr("Na pewno?") if armed == "key" else tr("Otwórz"))
	b.pressed.connect(func() -> void:
		if armed != "key":
			armed = "key"
			_build()
			return
		armed = ""
		if _game.open_skill_socket(skill):
			index = _game.skill_open_count(skill) - 1
			_card_done(GEM_SOUND, false))


## Stuknięcie gniazda na karcie - zaznacza je.
func _on_card_socket(i: int) -> void:
	index = i
	armed = ""
	_build()


## Po zmianie na karcie: dźwięk, odświeżenie okna pod spodem; `advance` - zaznaczenie na następne wolne gniazdo.
func _card_done(sound: AudioStream, advance: bool) -> void:
	_play(sound)
	changed.emit()
	if advance:
		index = _first_free(index)
	_build()


## Pierwsze puste otwarte gniazdo po `after` (dookoła); brak - zostaje `after` (na starcie: 0).
func _first_free(after: int) -> int:
	var sockets: Array = _game.skill_sockets(skill)
	var open: int = _game.skill_open_count(skill)
	for k in open:
		var i := (after + 1 + k) % open
		if sockets[i] == "":
			return i
	return maxi(after, 0)


## Strzałka w nagłówku karty: poprzednia (-1) / następna (1) umiejętność z `skill_order`.
func _arrow(parent: Control, text: String, step: int) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(44, 44)
	b.add_theme_font_size_override("font_size", 20)
	b.visible = false
	b.pressed.connect(func() -> void:
		var at := skill_order.find(skill)
		if at < 0:
			return
		skill = skill_order[(at + step + skill_order.size()) % skill_order.size()]
		armed = ""
		index = _first_free(-1)
		_build())
	parent.add_child(b)
	return b


func _build_item_socket() -> void:
	title_label.text = tr("%s - gniazdo %d") % [Items.name_of(item), index + 1]
	var current: String = item.sockets[index]
	_current_row(current, Gems.jewel_text(current, item.slot) if current != "" else "")
	var gems: Array = _game.gem_list("jewel")
	sub_label.text = tr("Kamienie szlachetne z sakwy i ich premie")
	if gems.is_empty():
		_label(list, tr("Brak kamieni szlachetnych. Wypadają w lochach od poziomu %d.") % Gems.MIN_LEVEL, 12, DIM, true)
	for id in gems:
		var b := _row(id, Gems.icon_of(id), Gems.name_of(id), Gems.color_of(id), Gems.jewel_text(id, item.slot), "",
				tr("Wymień") if current != "" else tr("Włóż"))
		b.pressed.connect(func() -> void:
			if _game.socket_item(item, index, id):
				_done(PUT_SOUND))


## Kamień siedzący w gnieździe: opis i „Wyjmij” (za darmo, wraca do sakwy).
func _current_row(current: String, effect: String) -> void:
	if current == "":
		return
	var b := _row("out", Gems.icon_of(current), tr("W gnieździe: %s") % Gems.name_of(current), Gems.color_of(current),
			effect, "", tr("Wyjmij"))
	b.pressed.connect(func() -> void:
		var ok: bool = _game.unsocket_skill(skill, index) if mode == "skill" else _game.unsocket_item(item, index)
		if ok:
			if mode == "skill":
				_card_done(PUT_SOUND, false)  # karta zostaje otwarta
			else:
				_done(PUT_SOUND))
	_upgrade_row(current, func() -> String:
		return _game.upgrade_gem(current, skill, {}, index) if mode == "skill" \
				else _game.upgrade_gem(current, "", item, index))
	var sep := HSeparator.new()
	list.add_child(sep)


# --- najpierw kamień ---

func _build_gem() -> void:
	title_label.text = Gems.name_of(gem)
	title_label.add_theme_color_override("font_color", Gems.color_of(gem))
	sub_label.text = Gems.kind_line(gem) + "  ·  " + tr("Sztuk: %d") % _game.gem_count(gem)
	if Gems.can_shatter(gem):
		for line in Gems.description(gem):
			_label(list, line, 12, TEXT, true)
		_upgrade_row(gem, func() -> String: return _game.upgrade_gem(gem))
		_shatter_row()
		list.add_child(HSeparator.new())
	if gem == Gems.KEY:
		_build_key()
	elif gem == Gems.CHISEL:
		_build_chisel()
	elif gem == Gems.WEAPON_SEAL:  # Pieczęć Oręża używa się na liście broni (okno umiejętności, kamień run)
		for line in Gems.description(gem):
			_label(list, line, 12, TEXT, true)
	elif Gems.is_support(gem):
		# tylko umiejętności, do których kamień da się teraz włożyć; najpierw te z przycisków broni w ręku
		# i zapasowej (prośba autora 26.11.2026), potem reszta
		var fit: Array[String] = []
		for id in Skills.ORDER:
			if _game.skills_owned.has(id):
				var free: int = _game.free_skill_socket(id)
				if free >= 0 and _game.skill_socket_problem(id, free, gem) == "":
					fit.append(id)
		var worn: Array = _game.skill_slots.duplicate()
		if _game.spare_weapon != "":
			worn.append_array(_game.weapon_slots.get(_game.spare_weapon, []))
		var first := fit.filter(func(id: String) -> bool: return worn.has(id))
		var rest := fit.filter(func(id: String) -> bool: return not worn.has(id))
		if fit.is_empty():
			_label(list, tr("Teraz nie pasuje do żadnej umiejętności (brak wolnego gniazda albo kamień tego rodzaju już siedzi)."),
					12, DIM, true)
		if not first.is_empty():
			_label(list, tr("Gdzie włożyć - na przyciskach:"), 12, GOLD)
			for id: String in first:
				_socket_row(id)
		if not rest.is_empty():
			_label(list, tr("Gdzie włożyć - pozostałe:") if not first.is_empty() else tr("Gdzie włożyć:"), 12, GOLD)
			for id: String in rest:
				_socket_row(id)
	else:
		_label(list, tr("Gdzie włożyć:"), 12, GOLD)
		_item_rows(func(it: Dictionary) -> String: return "" if _game.free_item_socket(it) >= 0 \
				else tr("Brak wolnego gniazda (dorabia je Dłuto Jubilera)."),
				func(it: Dictionary) -> String: return Gems.jewel_text(gem, it.slot), tr("Włóż"),
				func(it: Dictionary) -> bool: return _game.socket_item(it, _game.free_item_socket(it), gem), PUT_SOUND)


## Wiersz umiejętności, do której wybrany kamień da się włożyć (w pierwsze wolne gniazdo).
func _socket_row(id: String) -> void:
	var b := _row(id, Skills.icon_of(id), Skills.name_of(id), GOLD, Gems.support_text(gem, id), "", tr("Włóż"))
	b.pressed.connect(func() -> void:
		if _game.socket_skill(id, _game.free_skill_socket(id), gem):
			_done(PUT_SOUND))


## Klucz: umiejętności, które mają jeszcze zamknięte gniazda.
func _build_key() -> void:
	_label(list, Gems.description(gem)[0], 12, TEXT, true)
	var any := false
	for id in Skills.ORDER:
		if not _game.skills_owned.has(id):
			continue
		any = true
		var open: int = _game.skill_open_count(id)
		var full := open >= Gems.SKILL_SOCKETS
		var b := _row(id, Skills.icon_of(id), Skills.name_of(id), GOLD,
				tr("Otwarte gniazda: %d / %d") % [open, Gems.SKILL_SOCKETS], tr("Wszystkie gniazda otwarte.") if full else "",
				tr("Na pewno?") if armed == id else tr("Otwórz"))
		b.disabled = full
		b.pressed.connect(func() -> void:
			if armed != id:
				armed = id
				_build()
			elif _game.open_skill_socket(id):
				_done(GEM_SOUND))
	if not any:
		_label(list, tr("Najpierw kup umiejętność przy kamieniu run w bazie."), 12, DIM, true)


## Dłuto: przedmioty z jednym gniazdem.
func _build_chisel() -> void:
	_label(list, Gems.description(gem)[0], 12, TEXT, true)
	_item_rows(func(it: Dictionary) -> String: return tr("Ma już %d gniazda.") % Items.MAX_SOCKETS \
			if it.sockets.size() >= Items.MAX_SOCKETS else "",
			func(it: Dictionary) -> String: return tr("Gniazda: %d / %d") % [it.sockets.size(), Items.MAX_SOCKETS],
			"", func(it: Dictionary) -> bool: return _game.add_socket(it), GEM_SOUND, true)


## Wiersze przedmiotów (założone, potem torba): `reason_of` - czemu się nie da, `effect_of` - opis, `act` - akcja.
## `confirm` - akcja z potwierdzeniem drugim stuknięciem (napis przycisku „Dorób”).
func _item_rows(reason_of: Callable, effect_of: Callable, action_text: String, act: Callable, sound: AudioStream,
		confirm := false) -> void:
	var items: Array = _game.all_items()
	if items.is_empty():
		_label(list, tr("Brak przedmiotów."), 12, DIM, true)
	for k in items.size():
		var it: Dictionary = items[k]
		var key := "item_%d" % k
		var worn: bool = k < _game.equipped.size()  # all_items: najpierw założone
		var name := Items.name_of(it) + (" · " + tr("założony") if worn else "")
		var text := action_text
		if confirm:
			text = tr("Na pewno?") if armed == key else tr("Dorób")
		var reason: String = reason_of.call(it)
		var b := _row(key, Items.icon_of(it), name, Items.color_of(it), effect_of.call(it), reason, text)
		b.disabled = reason != ""
		b.pressed.connect(func() -> void:
			if confirm and armed != key:
				armed = key
				_build()
			elif act.call(it):
				_done(sound))


# --- ulepszanie i rozbijanie ---

## Wiersz „Ulepsz”: co da ulepszenie i koszt; `act` ulepsza i zwraca nowy identyfikator. Okno zostaje otwarte:
## w trybie kamienia pokazuje ulepszony kamień, w gnieździe - gniazdo z nim.
func _upgrade_row(id: String, act: Callable) -> void:
	if not Gems.is_support(id) and not Gems.is_jewel(id) or Gems.is_unique(id):
		return
	var cost := Gems.upgrade_cost(id)
	var effect := ""
	var reason := ""
	if not Gems.can_upgrade(id):
		effect = tr("Najwyższy poziom.") if Gems.is_support(id) else tr("Ma już wszystkie premie.")
	else:
		if Gems.is_support(id):
			var next := Gems.make(Gems.kind_of(id), Gems.level_of(id) + 1)
			effect = tr("Poziom %d -> %d: %s") % [Gems.level_of(id), Gems.level_of(next), Gems.short_text(next, skill)]
		else:
			effect = tr("Dokłada losową premię (%d -> %d).") % [Gems.level_of(id), Gems.level_of(id) + 1]
		effect += "\n" + Lang.n(cost, "Koszt: %d odprysk (masz %d).", "Koszt: %d odpryski (masz %d).",
				"Koszt: %d odprysków (masz %d).") % [cost, _game.shards]
		if not _game.can_afford_upgrade(id):
			reason = tr("Za mało odprysków - rozbij niepotrzebne kamienie.")
	var b := _row("upgrade", Gems.icon_of(id), tr("Ulepsz"), GOLD, effect, reason, tr("Ulepsz"))
	b.disabled = reason != "" or not Gems.can_upgrade(id)
	b.pressed.connect(func() -> void:
		var new_id: String = act.call()
		if new_id == "":
			return
		_play(GEM_SOUND)
		if mode == "gem":
			gem = new_id
		armed = ""
		changed.emit()
		_build())


## Wiersz „Rozbij”: jedna sztuka na odpryski, potwierdzenie drugim stuknięciem.
func _shatter_row() -> void:
	var key := "shatter"
	var value := Gems.shard_value(gem)
	var effect := Lang.n(value, "+%d odprysk (ulepszają kamienie)", "+%d odpryski (ulepszają kamienie)",
			"+%d odprysków (ulepszają kamienie)") % value
	var b := _row(key, Gems.icon_of(gem), tr("Rozbij sztukę"), Gems.color_of(gem), effect, "",
			tr("Na pewno?") if armed == key else tr("Rozbij"))
	b.pressed.connect(func() -> void:
		if armed != key:
			armed = key
			_build()
			return
		if _game.shatter_gem(gem) == 0:
			return
		armed = ""
		if _game.gem_count(gem) > 0:
			_play(GEM_SOUND)
			changed.emit()
			_build()
		else:
			_done(GEM_SOUND))


# --- wiersze ---

## Wiersz: ikona, nazwa w kolorze, opis działania, powód (czerwony - wtedy wiersz przygaszony) i przycisk akcji.
func _row(key: String, icon: Texture2D, title: String, color: Color, effect: String, reason: String,
		action_text: String) -> Button:
	var panel := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.16, 0.11, 0.08)
	st.border_color = color.darkened(0.35)
	st.set_border_width_all(1)
	st.set_corner_radius_all(4)
	st.set_content_margin_all(4)
	panel.add_theme_stylebox_override("panel", st)
	list.add_child(panel)
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	var tex := TextureRect.new()
	tex.texture = icon
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.custom_minimum_size = Vector2(36, 36)
	tex.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_child(tex)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 0)
	box.add_child(col)
	_label(col, title, 13, color, true)
	if effect != "":
		_label(col, effect, 11, TEXT, true)
	if reason != "":
		_label(col, reason, 11, RED, true)
		tex.modulate = Color(1, 1, 1, 0.45)
	var b := Button.new()
	b.text = action_text
	b.custom_minimum_size = Vector2(78, 44)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 13)
	b.clip_text = true
	box.add_child(b)
	actions[key] = b
	return b


func _done(sound: AudioStream) -> void:
	_play(sound)
	changed.emit()
	close()


func _play(sound: AudioStream) -> void:
	var audio := AudioStreamPlayer.new()
	audio.stream = sound
	audio.volume_db = -8.0
	get_parent().add_child(audio)
	audio.play()
	audio.finished.connect(audio.queue_free)


func _label(parent: Control, text: String, font_size: int, color: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(l)
	return l
