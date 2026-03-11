extends Resource
class_name Commerce

@export var id: StringName = &"tenant"
@export var display_name: String = "Tenant"
@export_multiline var description: String = ""
@export var icon: Texture2D
@export var opening_hours: String = "Hours: —"

# For now: just icons (later you can replace with item/service defs)
@export var items: Array[ItemDef] = []

# Reusable JobDefs
@export var possible_jobs: Array[JobDef] = []
@export_range(0.0, 1.0, 0.01) var job_chance: float = 1.0

func roll_job_offer() -> Dictionary:
	if possible_jobs.is_empty():
		return {}
	if randf() > job_chance:
		return {}

	var job: JobDef = possible_jobs[randi() % possible_jobs.size()]
	if job == null:
		return {}

	return {
		"job": job,
		"title": job.pick_title(),
		"snippet": job.pick_snippet(),
		"pay": job.roll_pay(),
		"energy_cost": job.energy_cost,
	}
