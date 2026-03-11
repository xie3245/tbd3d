extends PanelContainer
class_name CommercialPanel

const icon_size: Vector2i = Vector2i(80, 80)
@onready var cmname: Label = $MarginContainer/VBox/Name
@onready var cmdescription: RichTextLabel = $MarginContainer/VBox/Description
@onready var backButton: Button = $MarginContainer/VBox/BackButton
@onready var hbox: HBoxContainer = $MarginContainer/VBox/ItemsHorizontal
@onready var jobPopup: PanelContainer = $MarginContainer/VBox/JobOfferPopup

func _ready() -> void:
	visible = false
	SignalBus.commercial_clicked.connect(Callable(self, "on_click"))


func on_click(_text:String, instance: Node) -> void:
	visible = true
	jobPopup.visible = false
	backButton.hide()
	var building := instance as commercialBuildingInstance
	backButton.pressed.connect(func(): show_commerces(building.get_commerces()))
	show_commerces(building.get_commerces()) 

	
func show_commerces(commerces: Array[Commerce]) -> void:
	cmname.hide()
	cmdescription.hide()
	backButton.hide()
	jobPopup.hide()
	clearHBox()

	if commerces == null or commerces.is_empty():
		return

	hbox.visible = true

	for i in range(commerces.size()):
		var commerce := commerces[i]
		if commerce == null:
			continue
		hbox.add_child(_make_card(commerce.icon, commerce.display_name, Callable(self, "show_commerce").bind(commerce)))

func show_commerce(cm: Commerce) -> void:
	backButton.show()
	cmname.text = cm.display_name
	cmname.show()
	cmdescription.text ="[i]%s[/i]" % cm.description
	cmdescription.show()
	show_items(cm)
	jobPopup.show_job(cm)
	
func show_items(cm: Commerce) -> void:
	clearHBox()
	var items = cm.items
	
	if items == null or items.is_empty():
		return

	hbox.visible = true
	
	for item in items:
		hbox.add_child(_make_card(item.icon, "%s $%d\n%s" % [item.display_name, item.money_cost, item.description], func():_handleItem(item)))
	
func _make_card(icon: Texture2D, display_name: String, icon_pressed: Callable) -> Control:
	var card := VBoxContainer.new()
	card.custom_minimum_size = Vector2(icon_size.x, 0)
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	# Icon (fixed 100x100)
	var btn := TextureButton.new()
	btn.custom_minimum_size = Vector2(icon_size.x, icon_size.y)
	btn.ignore_texture_size = true
	btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	btn.focus_mode = Control.FOCUS_NONE
	btn.texture_normal = icon
	btn.pressed.connect(icon_pressed)

	# Name below (always visible)
	var name_lbl := Label.new()
	name_lbl.text = display_name
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.custom_minimum_size = Vector2(icon_size.x*2.0, 0)
	name_lbl.add_theme_font_size_override("font_size", 12)
	
	card.add_child(btn)
	card.add_child(name_lbl)
	


	return card
	
func clearHBox() -> void:
	hbox.visible = false
	for c in hbox.get_children():
		c.queue_free()

func _handleItem(item: ItemDef) -> void:
	SignalBus.change_cash.emit(-item.money_cost)
	SignalBus.change_need.emit(item.need_type, item.need_amount)
