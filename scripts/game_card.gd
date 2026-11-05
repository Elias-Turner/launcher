class_name GameCard
extends Control

## GameCard: Representa visualmente un juego en la biblioteca del Lanzador.
## Maneja animaciones suaves al enfocar/apuntar y soporte completo para ratón y teclado.

# Señales 
signal card_pressed(game_info: Dictionary) ## Señal que se emite cuando se presiona la tarjeta
signal card_focused(game_info: Dictionary) ## Señal que se emite cuando la tarjeta recibe focus

# @onready: variables que se inicializan cuando el nodo entra en el árbol de escenas
@onready var icon_rect: TextureRect = %IconRect
## Rectángulo que muestra la carátula del juego
@onready var name_label: Label = %NameLabel
## Etiqueta que muestra el nombre del juego
@onready var aspect_ratio_container: AspectRatioContainer = $VBoxContainer/AspectRatioContainer ## Contenedor que mantiene la proporción de la carátula

# diccionario que almacena la información del juego
var game_info: Dictionary = {}
# variable que indica si la carta esta cubierta
var _is_hovered: bool = false
# varible que indica si la carta esta enfocada
var _is_focused: bool = false
# variable de tween que se usa para las animaciones
var _tween: Tween

func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(350, 350)
	pivot_offset = custom_minimum_size * 0.5

	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	focus_entered.connect(_on_focus_entered)
	focus_exited.connect(_on_focus_exited)
	gui_input.connect(_on_gui_input)

## Configura la tarjeta con los datos del juego y su carátula
# @param p_game_info Diccionario con la información de juego
# @param p_icon Textura que se usara como carátula del juego
# @pre-condiciones: p_game_info no puede estar vacio, p_icon no puede ser nulo
# @post-condiciones: La tarjeta se configura con los datos del juego y su carátula
func setup(p_game_info: Dictionary, p_icon: Texture2D) -> void:
	game_info = p_game_info

	if name_label:
		name_label.text = game_info.get("name", "Juego")

	if icon_rect and p_icon:
		icon_rect.texture = p_icon
		if p_icon.get_height() > 0:
			var proporcion = float(p_icon.get_width()) / float(p_icon.get_height())
			aspect_ratio_container.ratio = proporcion

## Función que notifica el redimencionamiento del nodo
# @param what int con el tipo de notificación
# @pre-condiciones: what debe ser NOTIFICATION_RESIZED
# @post-condiciones: El pivot_offset se actualiza con el nuevo tamaño del nodo
func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		pivot_offset = size * 0.5

## Función que se ejecuta cuando el ratón entra en el nodo
# @pre-condiciones: El ratón debe estar sobre el nodo
# @post-condiciones: El nodo se escala al 1.04%
func _on_mouse_entered() -> void:
	_is_hovered = true
	_animate_card(1.04)

## Función que se ejecuta cuando el cursor del ratón sale del nodo
# @pre-condiciones: El ratón debe estar fuera del nodo
# @post-condiciones: Si el nodo no esta enfocado, el nodo se escala al 1.0%
func _on_mouse_exited() -> void:
	_is_hovered = false
	if not _is_focused:
		_animate_card(1.0)

## Función que se ejecuta cuando el nodo recibe focus
# @pre-condiciones: El nodo debe recibir focus
# @post-condiciones: El nodo se escala al 1.04% y se emite la señal card_focused
func _on_focus_entered() -> void:
	_is_focused = true
	_animate_card(1.04)
	card_focused.emit(game_info)

## Función que se ejecuta cuando el nodo pierde focus
# @pre-condiciones: El nodo debe perder focus
# @post-condiciones: Si el cursor del ratón no esta sobre el nodo, el nodo se escala al 1.0%
func _on_focus_exited() -> void:
	_is_focused = false
	if not _is_hovered:
		_animate_card(1.0)

## Función que se ejecuta cuando el nodo recibe input
# @param event InputEvent con el tipo de input
# @pre-condiciones: El nodo debe recibir input
# @post-condiciones: El nodo se escala al 1.04% y se emite la señal card_pressed
func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_trigger_selection()
			accept_event()
	elif event.is_action_pressed("ui_accept"):
		_trigger_selection()
		accept_event()

## Función que ejecuta la selección de la tarjeta
# @pre-condiciones: La tarjeta debe recibir input
# @post-condiciones: El nodo se escala al 0.96% y luego al 1.04% y se emite la señal card_pressed
func _trigger_selection() -> void:
	# Animación de confirmación
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "scale", Vector2(0.96, 0.96), 0.08)
	_tween.tween_property(self, "scale", Vector2(1.04, 1.04), 0.12)

	card_pressed.emit(game_info)
	
## Función que anima la tarjeta
# @param target_scale float con la escala objetivo
# @pre-condiciones: target_scale debe ser un float mayor a 0
# @post-condiciones: El nodo se escala al target_scale
func _animate_card(target_scale: float) -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "scale", Vector2(target_scale, target_scale), 0.15)
