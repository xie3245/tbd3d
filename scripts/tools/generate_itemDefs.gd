@tool
extends EditorScript

const OUT_DIR := "res://resources/items"

const ITEMS := {
	"coffee": {
		"display_name": "Coffee",
		"description": "A quick caffeine boost.",
		"icon": "res://sprites/store.png",
		"money_cost": 5,
		"need_type": ItemDef.NeedType.ENERGY,
		"need_amount": 12,
	},
	"sandwich": {
		"display_name": "Sandwich",
		"description": "Simple, filling, reliable.",
		"icon": "res://sprites/store.png",
		"money_cost": 8,
		"need_type": ItemDef.NeedType.HUNGER,
		"need_amount": 22,
	},
	"bagel": {
		"display_name": "Bagel",
		"description": "Cheap, dense, and gets the job done.",
		"icon": "res://sprites/store.png",
		"money_cost": 4,
		"need_type": ItemDef.NeedType.HUNGER,
		"need_amount": 14,
	},
	"pastry": {
		"display_name": "Pastry",
		"description": "Flaky, sweet, and gone in seconds.",
		"icon": "res://sprites/store.png",
		"money_cost": 4,
		"need_type": ItemDef.NeedType.HUNGER,
		"need_amount": 10,
	},
	"muffin": {
		"display_name": "Muffin",
		"description": "Portable breakfast with dangerous crumb potential.",
		"icon": "res://sprites/store.png",
		"money_cost": 4,
		"need_type": ItemDef.NeedType.HUNGER,
		"need_amount": 11,
	},
	"fruit_cup": {
		"display_name": "Fruit Cup",
		"description": "Fresh enough to feel responsible.",
		"icon": "res://sprites/store.png",
		"money_cost": 12,
		"need_type": ItemDef.NeedType.HUNGER,
		"need_amount": 13,
	},
	"salad_bowl": {
		"display_name": "Salad Bowl",
		"description": "A full meal pretending to be light.",
		"icon": "res://sprites/store.png",
		"money_cost": 15,
		"need_type": ItemDef.NeedType.HUNGER,
		"need_amount": 24,
	},
	"wrap": {
		"display_name": "Wrap",
		"description": "Fast, filling, and easy to eat on the move.",
		"icon": "res://sprites/store.png",
		"money_cost": 18,
		"need_type": ItemDef.NeedType.HUNGER,
		"need_amount": 26,
	},
	"burger_combo": {
		"display_name": "Burger Combo",
		"description": "Expensive, heavy, worth it.",
		"icon": "res://sprites/store.png",
		"money_cost": 20,
		"need_type": ItemDef.NeedType.HUNGER,
		"need_amount": 34,
	},
	"instant_noodles": {
		"display_name": "Instant Noodles",
		"description": "Hot, salty, and exactly as reliable as expected.",
		"icon": "res://sprites/store.png",
		"money_cost": 5,
		"need_type": ItemDef.NeedType.HUNGER,
		"need_amount": 18,
	},
	"chips": {
		"display_name": "Chips",
		"description": "Crunch now, regret later.",
		"icon": "res://sprites/store.png",
		"money_cost": 3,
		"need_type": ItemDef.NeedType.HUNGER,
		"need_amount": 8,
	},
	"popcorn": {
		"display_name": "Popcorn",
		"description": "Mostly air, somehow still expensive.",
		"icon": "res://sprites/store.png",
		"money_cost": 6,
		"need_type": ItemDef.NeedType.HUNGER,
		"need_amount": 16,
	},
	"protein_bar": {
		"display_name": "Protein Bar",
		"description": "Compact, efficient, and only slightly suspicious.",
		"icon": "res://sprites/store.png",
		"money_cost": 5,
		"need_type": ItemDef.NeedType.HUNGER,
		"need_amount": 12,
	},
	"soup_cup": {
		"display_name": "Soup Cup",
		"description": "Warm enough to count as comfort.",
		"icon": "res://sprites/store.png",
		"money_cost": 6,
		"need_type": ItemDef.NeedType.HUNGER,
		"need_amount": 17,
	},
	"energy_drink": {
		"display_name": "Energy Drink",
		"description": "Fast boost, questionable life choice.",
		"icon": "res://sprites/store.png",
		"money_cost": 6,
		"need_type": ItemDef.NeedType.ENERGY,
		"need_amount": 18,
	},
	"hostel_bed": {
		"display_name": "Hostel Bed",
		"description": "A cheap place to spend the night.",
		"icon": "res://sprites/store.png",
		"money_cost": 25,
		"need_type": ItemDef.NeedType.SHELTER,
		"need_amount": 70,
	},
	"shelter_cot": {
		"display_name": "Shelter Cot",
		"description": "Basic overnight rest.",
		"icon": "res://sprites/store.png",
		"money_cost": 15,
		"need_type": ItemDef.NeedType.SHELTER,
		"need_amount": 45,
	},
	"private_booth": {
		"display_name": "Private Booth",
		"description": "Basic overnight rest.",
		"icon": "res://sprites/store.png",
		"money_cost": 15,
		"need_type": ItemDef.NeedType.SHELTER,
		"need_amount": 45,
	}
}

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))

	for key in ITEMS.keys():
		var d: Dictionary = ITEMS[key]

		var item := ItemDef.new()
		item.id = StringName(key)
		item.display_name = str(d.get("display_name", key))
		item.description = str(d.get("description", ""))
		item.money_cost = int(d.get("money_cost", 0))
		item.need_type = int(d.get("need_type", ItemDef.NeedType.ENERGY))
		item.need_amount = int(d.get("need_amount", 0))

		var icon_path := str(d.get("icon", ""))
		if icon_path != "":
			item.icon = load(icon_path)

		var path := "%s/%s.tres" % [OUT_DIR, key]
		if ResourceLoader.exists(path):
			var remove_err := DirAccess.remove_absolute(path)
			if remove_err != OK:
				push_error("Failed to remove existing resource at %s (err %d)" % [path, remove_err])
				return
				
		var err := ResourceSaver.save(item, path)
		if err != OK:
			push_error("Failed saving %s err=%s" % [path, str(err)])

	EditorInterface.get_resource_filesystem().scan()
