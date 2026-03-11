@tool
extends EditorScript

const OUT_DIR := "res://resources/jobs"
const JOBS := {
	"barista": {
		"pay_min": 1.2, "pay_max": 2.2,
		"energy_cost": 100,
		"skills": ["customer_service","focus"],
		"titles": ["Barista Shift","Coffee Bar Support","Espresso Station Helper","Coffee Rush Assist"],
		"snippets": [
			"You pull a shot that looks… professional.",
			"A customer calls your coffee “exactly what I needed.”",
			"You nail the foam. Twice.",
			"Someone asks for your recommendation like you’re an expert."
		],
	},
	"cashier": {
		"pay_min": 1.0, "pay_max": 1.6,
		"energy_cost": 80,
		"skills": ["customer_service", "focus"],
		"titles": [
			"Cashier",
			"Register Operator",
			"Front Counter",
			"Checkout Attendant"
		],
		"snippets": [
			"Exact change appears like magic.",
			"A familiar regular shows up with a friendly nod.",
			"One small purchase turns into a tiny adventure.",
			"The receipt tears perfectly on the first try."
		],
	},

	"stocking": {
		"pay_min": 1.2, "pay_max": 2.0,
		"energy_cost": 140,
		"skills": ["endurance", "focus"],
		"titles": [
			"Shelf Stocking",
			"Aisle Support",
			"Backroom Support",
			"Inventory Refill"
		],
		"snippets": [
			"A neat display looks oddly satisfying.",
			"Someone compliments how organized everything looks.",
			"A new favorite snack gets noticed in passing.",
			"Everything ends up aligned... briefly."
		],
	},

	"cleaning": {
		"pay_min": 1.2, "pay_max": 2.2,
		"energy_cost": 140,
		"skills": ["endurance", "focus"],
		"titles": [
			"Cleanup",
			"Sanitation Support",
			"Floor Care",
			"Facility Reset"
		],
		"snippets": [
			"The place ends up sparkling like a showroom.",
			"Clean lines and tidy corners feel strangely rewarding.",
			"A mop glides like it has its own plan.",
			"A lost pen turns up like a tiny prize."
		],
	},
	"dish_station": {
		"pay_min": 1.2, "pay_max": 2.0,
		"energy_cost": 150,
		"skills": ["endurance", "routine"],
		"titles": [
			"Dish Station",
			"Wash Station",
			"Kitchen Support",
			"Back-of-House Support"
		],
		"snippets": [
			"Rinse, stack, repeat—oddly calming.",
			"Clean plates return and morale improves.",
			"Cutlery comes out shining like new.",
			"Stubborn residue finally gives up."
		],
	},

	"counter_service": {
		"pay_min": 1.2, "pay_max": 2.2,
		"energy_cost": 110,
		"skills": ["customer_service", "focus"],
		"titles": [
			"Counter Service",
			"Order Support",
			"Service Line Support",
			"Prep Support"
		],
		"snippets": [
			"Orders line up and somehow flow smoothly.",
			"A customer leaves with a noticeably better mood.",
			"Everything lands on the tray like it was rehearsed.",
			"One polite compliment carries the whole shift."
		],
	},

	"delivery": {
		"pay_min": 1.4, "pay_max": 2.6,
		"energy_cost": 160,
		"skills": ["navigation", "endurance"],
		"titles": [
			"Local Delivery",
			"Courier Run",
			"Drop-off Support",
			"Route Runner"
		],
		"snippets": [
			"Shortcuts around town feel like secret passages.",
			"A friendly dog approves the route.",
			"Timing works out perfectly for once.",
			"Thanks arrive like the package was treasure."
		],
	},

	"reception": {
		"pay_min": 1.4, "pay_max": 2.4,
		"energy_cost": 90,
		"skills": ["admin", "customer_service"],
		"titles": [
			"Reception Desk",
			"Front Desk",
			"Visitor Check-in",
			"Phone Desk"
		],
		"snippets": [
			"The phone rings the moment the chair squeaks.",
			"The lobby stays calm and orderly.",
			"A compliment lands on the neat handwriting.",
			"Directions get delivered with confident politeness."
		],
	},

	"paperwork": {
		"pay_min": 1.4, "pay_max": 2.6,
		"energy_cost": 160,
		"skills": ["admin", "focus"],
		"titles": [
			"Document Sorting",
			"Filing",
			"Records Support",
			"Scanning"
		],
		"snippets": [
			"Alphabetical order starts to feel like art.",
			"The right document appears on the first try.",
			"The scanner behaves all day. A miracle.",
			"The stack disappears and the desk looks proud."
		],
	},

	"event_crew": {
		"pay_min": 1.8, "pay_max": 3.5,
		"energy_cost": 180,
		"skills": ["strength", "endurance"],
		"titles": [
			"Setup Crew",
			"Venue Support",
			"Room Setup",
			"Breakdown Crew"
		],
		"snippets": [
			"Chairs line up like they planned it.",
			"Someone says, \"Wow, this is actually organized.\"",
			"A banner ends up perfectly straight on the first attempt.",
			"The crew celebrates with a well-timed high-five."
		],
	},

	"tech_counter": {
		"pay_min": 1.8, "pay_max": 3.0,
		"energy_cost": 190,
		"skills": ["tech", "focus"],
		"titles": [
			"Service Counter",
			"Device Intake",
			"Parts Sorting",
			"Accessory Fit"
		],
		"snippets": [
			"A protective layer goes on with zero bubbles.",
			"Labels end up so neat they look official.",
			"\"That was easy—thanks,\" says a relieved customer.",
			"Parts sort themselves like a puzzle falling into place."
		],
	},

	"quality_check": {
		"pay_min": 1.2, "pay_max": 2.2,
		"energy_cost": 180,
		"skills": ["focus", "routine"],
		"titles": [
			"Quality Check",
			"Stock Sorting",
			"Crate Unload",
			"Display Setup"
		],
		"snippets": [
			"A tidy display makes the whole aisle feel brighter.",
			"Someone asks how it always looks this neat.",
			"A crate opens and the place suddenly smells better.",
			"Everything gets arranged with surprising precision."
		],
	},

	"venue_attendant": {
		"pay_min": 1.4, "pay_max": 2.6,
		"energy_cost": 110,
		"skills": ["customer_service", "endurance"],
		"titles": [
			"Ticketing",
			"Guest Assistance",
			"Floor Attendant",
			"Room Reset"
		],
		"snippets": [
			"A quick check-in keeps the line moving.",
			"Someone whispers a happy \"thank you\" and hurries in.",
			"Rows straighten up in record time.",
			"A cool poster gets noticed on the way past."
		],
	},

	"facility_attendant": {
		"pay_min": 1.4, "pay_max": 2.6,
		"energy_cost": 120,
		"skills": ["routine", "endurance"],
		"titles": [
			"Facility Attendant",
			"Supply Restock",
			"Front Desk Support",
			"Equipment Care"
		],
		"snippets": [
			"Fresh supplies appear at exactly the right moment.",
			"\"This place is always so clean,\" says a happy visitor.",
			"The front desk runs smoothly all session.",
			"A small fix prevents a bigger problem later."
		],
	},

	"parcel_handling": {
		"pay_min": 1.4, "pay_max": 2.6,
		"energy_cost": 140,
		"skills": ["focus", "endurance"],
		"titles": [
			"Counter Scan",
			"Backroom Sort",
			"Labeling",
			"Parcel Handling"
		],
		"snippets": [
			"Boxes stack like building blocks.",
			"Labels scan with a satisfying rhythm.",
			"\"That was fast!\" says an impressed customer.",
			"Everything ends up in the right place on the first try."
		],
	},

	"service_attendant": {
		"pay_min": 1.2, "pay_max": 2.2,
		"energy_cost": 190,
		"skills": ["routine", "customer_service"],
		"titles": [
			"Service Attendant",
			"Customer Assist",
			"Supply Restock",
			"Workstation Reset"
		],
		"snippets": [
			"Everything runs smoothly with quiet efficiency.",
			"Someone offers a quick, genuine thanks.",
			"Neat stacks appear where chaos used to be.",
			"The shift ends with time to spare and a clean workspace."
		],
	},
	"prep_cook": {
		"pay_min": 1.4, "pay_max": 2.5,
		"energy_cost": 150,
		"skills": ["routine", "focus"],
		"titles": [
			"Prep Cook",
			"Kitchen Prep",
			"Food Prep Support",
			"Line Prep"
		],
		"snippets": [
			"Everything gets chopped, sorted, and lined up just in time.",
			"The rush hits, but the prep holds together.",
			"A station stays clean enough to feel professional.",
			"You keep the line moving without dropping the rhythm."
		],
	},
}

func _to_psa(a: Array) -> PackedStringArray:
	var psa := PackedStringArray()
	for v in a:
		psa.append(str(v))
	return psa

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))

	for key in JOBS.keys():
		var d: Dictionary = JOBS[key]

		var jd := JobDef.new()
		jd.id = StringName(key)

		jd.pay_min = float(d["pay_min"])
		jd.pay_max = float(d["pay_max"])
		jd.energy_cost = int(d.get("energy_cost", 10))
		jd.skills = _to_psa(d.get("skills", []))

		jd.titles = _to_psa(d.get("titles", []))
		jd.snippet_pool = _to_psa(d.get("snippets", []))

		print(
			key,
			" titles=", jd.titles.size(),
			" snippets=", jd.snippet_pool.size(),
			" energy_cost=", jd.energy_cost
		)

		var path := "%s/%s.tres" % [OUT_DIR, key]
		if ResourceLoader.exists(path):
			var remove_err := DirAccess.remove_absolute(path)
			if remove_err != OK:
				push_error("Failed to remove existing resource at %s (err %d)" % [path, remove_err])
				return
				
		var err := ResourceSaver.save(jd, path)
		if err != OK:
			push_error("Failed saving %s err=%s" % [path, str(err)])

	EditorInterface.get_resource_filesystem().scan()
