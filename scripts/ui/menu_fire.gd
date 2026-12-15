class_name MenuFire
extends Node2D
## Żywe ognisko na tle menu głównego (main_menu.gd ustawia je w miejscu ogniska na obrazku): ciepła poświata
## migocząca jak płomień i iskry lecące w górę, lekko znoszone wiatrem. Lekkie dla słabszych telefonów -
## jedna tekstura gradientu i kilkanaście cząsteczek (CPUParticles2D), rysowane w kodzie.

const GLOW := Color(1.0, 0.62, 0.25)
## Ile iskier naraz i jak długo leci jedna (s).
const SPARKS := 14
const SPARK_LIFE := 2.2

var glow: Sprite2D
var sparks: CPUParticles2D
var _t := 0.0


func _ready() -> void:
	glow = Sprite2D.new()
	var tex := GradientTexture2D.new()
	tex.width = 64
	tex.height = 64
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	var g := Gradient.new()
	g.set_color(0, Color(GLOW, 0.55))
	g.set_color(1, Color(GLOW, 0.0))
	tex.gradient = g
	glow.texture = tex
	glow.scale = Vector2(1.1, 0.75)  # spłaszczona - plac grodu widziany z ukosa
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = mat
	add_child(glow)
	sparks = CPUParticles2D.new()
	sparks.amount = SPARKS
	sparks.lifetime = SPARK_LIFE
	sparks.preprocess = SPARK_LIFE  # iskry już lecą, gdy menu się pokaże
	sparks.position = Vector2(0, -3)
	sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	sparks.emission_rect_extents = Vector2(3, 1)
	sparks.direction = Vector2(0, -1)
	sparks.spread = 18.0
	sparks.gravity = Vector2(4, -6)  # lekki wiatr w prawo
	sparks.initial_velocity_min = 8.0
	sparks.initial_velocity_max = 18.0
	sparks.damping_min = 1.0
	sparks.damping_max = 3.0
	sparks.scale_amount_min = 1.0
	sparks.scale_amount_max = 1.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.95, 0.6, 1.0))
	ramp.add_point(0.4, Color(1.0, 0.6, 0.2, 0.9))
	ramp.set_color(ramp.get_point_count() - 1, Color(0.9, 0.3, 0.1, 0.0))
	sparks.color_ramp = ramp
	sparks.material = mat
	add_child(sparks)


## Migotanie: dwie fale o różnym tempie i odrobina losowości - jak żywy płomień, nie równe pulsowanie.
func _process(delta: float) -> void:
	_t += delta
	var flicker := 0.78 + 0.12 * sin(_t * 7.3) + 0.07 * sin(_t * 17.1 + 1.3) + randf_range(-0.03, 0.03)
	glow.modulate.a = flicker
	glow.scale = Vector2(1.1, 0.75) * (0.95 + 0.05 * flicker)
