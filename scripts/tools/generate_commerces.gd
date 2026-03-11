@tool
extends EditorScript

const OUT_DIR := "res://resources/commerces"
const JOB_DIR := "res://resources/jobs"
const ITEM_DIR := "res://resources/items"

const COMMERCES := {
	"kofi_corner": {
		"display_name": "Kofi Corner",
		"description": "A small café with a loud grinder, quiet regulars, and exactly one table that’s always taken.",
		"opening_hours": "Mon–Fri 06:30–18:30 · Sat 08:00–16:00 · Sun 09:00–14:00",
		"icon": "res://sprites/store.png",
		"item_ids": ["coffee", "sandwich", "bagel", "pastry", "muffin"],
		"job_chance": 0.80,
		"job_ids": ["prep_cook", "counter_service", "cashier", "cleaning", "dish_station"],
	},

	"neon_kiosk": {
		"display_name": "Neon Kiosk",
		"description": "Bright lights, tiny shelves, and a surprising amount of local news exchanged at the counter.",
		"opening_hours": "Daily 07:00–23:00",
		"icon": "res://sprites/store.png",
		"item_ids": ["coffee", "energy_drink", "chips", "instant_noodles", "protein_bar"],
		"job_chance": 0.75,
		"job_ids": ["cashier", "stocking", "cleaning"],
	},

	"green_grain": {
		"display_name": "Green & Grain",
		"description": "A tidy grocery where the fruit display looks like it was staged for a photo shoot.",
		"opening_hours": "Mon–Sat 07:00–20:00 · Sun closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["sandwich", "fruit_cup", "salad_bowl", "protein_bar"],
		"job_chance": 0.78,
		"job_ids": ["prep_cook", "cashier", "stocking", "quality_check", "cleaning"],
	},

	"old_town_bakery": {
		"display_name": "Old Town Bakery",
		"description": "Warm air, quick lines, and the mysterious ability to sell out of everything before noon.",
		"opening_hours": "Mon–Fri 06:00–13:00 · Sat 06:30–12:00 · Sun closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["coffee", "sandwich", "bagel", "pastry", "muffin"],
		"job_chance": 0.72,
		"job_ids": ["prep_cook", "counter_service", "dish_station", "cleaning"],
	},

	"quickbite_wraps": {
		"display_name": "QuickBite Wraps",
		"description": "Fast food with serious rhythm—orders land like a dance routine when it’s busy.",
		"opening_hours": "Mon–Thu 11:00–22:00 · Fri–Sat 11:00–01:00 · Sun 12:00–21:00",
		"icon": "res://sprites/store.png",
		"item_ids": ["sandwich", "energy_drink", "wrap", "burger_combo", "chips"],
		"job_chance": 0.76,
		"job_ids": ["prep_cook", "counter_service", "dish_station", "cleaning"],
	},

	"staple_sons_print": {
		"display_name": "Staple & Sons Print",
		"description": "Prints, copies, and a stapler that disappears like it has hobbies outside work.",
		"opening_hours": "Mon–Fri 08:00–18:00 · Sat 09:00–13:00 · Sun closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["coffee"],
		"job_chance": 0.60,
		"job_ids": ["paperwork", "cashier", "service_attendant"],
	},

	"fixit_tech": {
		"display_name": "FixIt Tech",
		"description": "Repairs, accessories, and a counter where every story begins with “It just stopped.”",
		"opening_hours": "Mon–Fri 10:00–19:00 · Sat 10:00–16:00 · Sun closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["energy_drink"],
		"job_chance": 0.62,
		"job_ids": ["tech_counter", "paperwork", "cashier"],
	},

	"brightbyte_net_cafe": {
		"display_name": "BrightByte Net Café",
		"description": "Keyboards click, headsets hum, and the snack shelf quietly funds the whole operation.",
		"opening_hours": "Daily 12:00–22:00",
		"icon": "res://sprites/store.png",
		"item_ids": ["private_booth", "coffee", "energy_drink", "chips", "instant_noodles"],
		"job_chance": 0.58,
		"job_ids": ["service_attendant", "cashier", "cleaning"],
	},

	"sunset_laundry": {
		"display_name": "Sunset Laundry",
		"description": "A steady spin-cycle soundtrack, clean counters, and a bulletin board full of tiny dramas.",
		"opening_hours": "Mon–Fri 07:00–21:00 · Sat 08:00–20:00 · Sun 10:00–18:00",
		"icon": "res://sprites/store.png",
		"item_ids": ["coffee", "chips"],
		"job_chance": 0.55,
		"job_ids": ["facility_attendant", "service_attendant", "cleaning"],
	},

	"town_parcel_point": {
		"display_name": "Town Parcel Point",
		"description": "Stacks of boxes, quick scans, and a line that always moves faster than it looks.",
		"opening_hours": "Mon–Fri 08:00–18:30 · Sat 09:00–14:00 · Sun closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["energy_drink", "coffee", "protein_bar"],
		"job_chance": 0.70,
		"job_ids": ["parcel_handling", "cashier", "service_attendant"],
	},

	"night_owl_cinema": {
		"display_name": "Night Owl Cinema",
		"description": "Posters, soft lighting, and the uncanny talent to sell popcorn at exactly the right moments.",
		"opening_hours": "Mon–Thu 17:00–23:00 · Fri 17:00–01:00 · Sat 14:00–01:00 · Sun 14:00–22:00",
		"icon": "res://sprites/store.png",
		"item_ids": ["energy_drink", "popcorn", "chips"],
		"job_chance": 0.66,
		"job_ids": ["venue_attendant", "service_attendant", "cleaning"],
	},

	"spark_arcade": {
		"display_name": "Spark Arcade",
		"description": "Bright lights, friendly competition, and a prize wall that judges everyone equally.",
		"opening_hours": "Mon–Thu 16:00–22:00 · Fri 16:00–00:00 · Sat 12:00–00:00 · Sun 12:00–20:00",
		"icon": "res://sprites/store.png",
		"item_ids": ["energy_drink", "chips", "protein_bar"],
		"job_chance": 0.68,
		"job_ids": ["venue_attendant", "service_attendant", "cashier"],
	},

	"metrofit_gym": {
		"display_name": "MetroFit Gym",
		"description": "A front desk with calm energy, clean lines, and motivational posters that are very serious about it.",
		"opening_hours": "Mon–Fri 06:00–22:00 · Sat 08:00–20:00 · Sun 09:00–18:00",
		"icon": "res://sprites/store.png",
		"item_ids": ["energy_drink", "protein_bar"],
		"job_chance": 0.52,
		"job_ids": ["facility_attendant", "reception", "cleaning"],
	},

	"evergreen_florist": {
		"display_name": "Evergreen Florist",
		"description": "Fresh arrangements, careful hands, and ribbons that somehow tie themselves into knots.",
		"opening_hours": "Mon–Fri 09:00–18:00 · Sat 09:00–16:00 · Sun 10:00–13:00",
		"icon": "res://sprites/store.png",
		"item_ids": ["coffee"],
		"job_chance": 0.50,
		"job_ids": ["quality_check", "cashier", "service_attendant", "delivery"],
	},

	"bluebird_pet_shop": {
		"display_name": "Bluebird Pet Shop",
		"description": "Friendly faces, tiny paws, and a bell that rings like it owns the place.",
		"opening_hours": "Mon–Fri 10:00–18:00 · Sat 10:00–16:00 · Sun closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["sandwich"],
		"job_chance": 0.48,
		"job_ids": ["service_attendant", "cashier", "cleaning", "quality_check"],
	},

	"hearth_hammer": {
		"display_name": "Hearth & Hammer",
		"description": "A hardware shop where every aisle feels like a small quest with a satisfying ending.",
		"opening_hours": "Mon–Fri 08:00–18:00 · Sat 08:00–16:00 · Sun closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["energy_drink"],
		"job_chance": 0.55,
		"job_ids": ["stocking", "cashier", "cleaning", "service_attendant"],
	},

	"riverbend_books": {
		"display_name": "Riverbend Book Nook",
		"description": "Quiet shelves, excellent recommendations, and a cat that seems employed but never clocks in.",
		"opening_hours": "Mon–Fri 09:00–18:00 · Sat 10:00–15:00 · Sun closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["coffee", "pastry"],
		"job_chance": 0.42,
		"job_ids": ["cashier", "paperwork", "service_attendant"],
	},

	"silverline_hair": {
		"display_name": "Silverline Hair Studio",
		"description": "Clean mirrors, gentle chatter, and a schedule that runs like a well-rehearsed show.",
		"opening_hours": "Tue–Fri 09:00–18:30 · Sat 08:00–15:00 · Sun/Mon closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["coffee"],
		"job_chance": 0.45,
		"job_ids": ["reception", "service_attendant", "cleaning"],
	},

	"bicycle_repair_shed": {
		"display_name": "Bicycle Repair Shed",
		"description": "Tools on hooks, parts in bins, and a faint smell of optimism and rubber.",
		"opening_hours": "Mon–Fri 10:00–18:00 · Sat 10:00–14:00 · Sun closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["energy_drink"],
		"job_chance": 0.44,
		"job_ids": ["service_attendant", "stocking", "cleaning"],
	},

	"glass_key_locksmith": {
		"display_name": "Glass & Key Locksmith",
		"description": "Small keys, big focus, and the quiet confidence of a place that solves problems quickly.",
		"opening_hours": "Mon–Fri 09:00–17:30 · Sat 10:00–13:00 · Sun closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["coffee"],
		"job_chance": 0.40,
		"job_ids": ["service_attendant", "cashier", "paperwork"],
	},

	"corner_clinic_reception": {
		"display_name": "Corner Clinic Reception",
		"description": "Soft lighting, calm voices, and clipboards that multiply when nobody is watching.",
		"opening_hours": "Mon–Fri 08:00–17:00 · Sat 09:00–12:00 · Sun closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["coffee"],
		"job_chance": 0.38,
		"job_ids": ["reception", "paperwork"],
	},

	"town_hall_annex": {
		"display_name": "Town Hall Annex",
		"description": "Forms, stamps, and a waiting room that runs on polite smiles and quiet patience.",
		"opening_hours": "Mon–Fri 08:30–16:30 · Thu until 19:00 · Sat/Sun closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["coffee"],
		"job_chance": 0.36,
		"job_ids": ["reception", "paperwork", "service_attendant"],
	},

	"second_chance_thrift": {
		"display_name": "Second Chance Thrift",
		"description": "A treasure hunt disguised as a store, with racks that always hide one amazing find.",
		"opening_hours": "Mon–Sat 10:00–18:00 · Sun closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["sandwich"],
		"job_chance": 0.50,
		"job_ids": ["cashier", "stocking", "quality_check", "cleaning"],
	},

	"paper_petal_stationery": {
		"display_name": "Paper & Petal Stationery",
		"description": "Crisp notebooks, fancy pens, and a suspiciously soothing silence near the postcard rack.",
		"opening_hours": "Mon–Fri 09:00–18:00 · Sat 10:00–16:00 · Sun closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["coffee"],
		"job_chance": 0.46,
		"job_ids": ["cashier", "paperwork", "service_attendant"],
	},

	"cornerstone_co_work": {
		"display_name": "Cornerstone Co-Work",
		"description": "Clean desks, quiet ambition, and a coffee machine that gets more praise than the presentations.",
		"opening_hours": "Mon–Fri 08:00–20:00 · Sat 10:00–16:00 · Sun closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["coffee", "sandwich", "protein_bar"],
		"job_chance": 0.41,
		"job_ids": ["reception", "paperwork", "cleaning"],
	},

	"tiny_stage_venue": {
		"display_name": "Tiny Stage Venue",
		"description": "A small room with big energy—every event feels like it could become a local legend.",
		"opening_hours": "Wed–Thu 17:00–23:00 · Fri–Sat 17:00–01:00 · Sun 16:00–22:00 · Mon/Tue closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["energy_drink", "chips", "popcorn"],
		"job_chance": 0.60,
		"job_ids": ["event_crew", "venue_attendant", "service_attendant", "cleaning"],
	},

	"harborline_market_stall": {
		"display_name": "Harborline Market Stall",
		"description": "Seasonal goods, quick smiles, and a table that becomes an art display when arranged just right.",
		"opening_hours": "Fri 12:00–18:00 · Sat 09:00–16:00 · Sun 10:00–14:00 · Mon–Thu closed",
		"icon": "res://sprites/store.png",
		"item_ids": ["sandwich", "coffee", "fruit_cup", "pastry"],
		"job_chance": 0.58,
		"job_ids": ["cashier", "quality_check", "service_attendant", "delivery"],
	},
}

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))

	for key in COMMERCES.keys():
		var d: Dictionary = COMMERCES[key]

		var c := Commerce.new()
		c.id = StringName(key)
		c.display_name = str(d.get("display_name", key))
		c.description = str(d.get("description", ""))
		c.opening_hours = str(d.get("opening_hours", "Hours: —"))
		c.job_chance = float(d.get("job_chance", 1.0))

		var icon_path := str(d.get("icon", ""))
		if icon_path != "" and ResourceLoader.exists(icon_path):
			c.icon = load(icon_path) as Texture2D

		var item_ids: Array = d.get("item_ids", [])
		var items: Array[ItemDef] = []
		for iid in item_ids:
			var id := str(iid)
			var item_path := "%s/%s.tres" % [ITEM_DIR, id]
			if ResourceLoader.exists(item_path):
				var item := load(item_path) as ItemDef
				if item != null:
					items.append(item)
			else:
				push_warning("Missing ItemDef: %s" % item_path)
		c.items = items

		var job_ids: Array = d.get("job_ids", [])
		var jobs: Array[JobDef] = []
		for jid in job_ids:
			var id := str(jid)
			var job_path := "%s/%s.tres" % [JOB_DIR, id]
			if ResourceLoader.exists(job_path):
				var jd := load(job_path) as JobDef
				if jd != null:
					jobs.append(jd)
			else:
				push_warning("Missing JobDef: %s" % job_path)
		c.possible_jobs = jobs

		var out_path := "%s/%s.tres" % [OUT_DIR, key]
		
		if ResourceLoader.exists(out_path):
			var remove_err := DirAccess.remove_absolute(out_path)
			if remove_err != OK:
				push_error("Failed to remove existing resource at %s (err %d)" % [out_path, remove_err])
				return
			
		var err := ResourceSaver.save(c, out_path)
		if err != OK:
			push_error("Failed saving %s (err=%s)" % [out_path, str(err)])

	EditorInterface.get_resource_filesystem().scan()
