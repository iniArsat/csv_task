extends Control

const csv_path := "res://resource/data_job.csv"

@onready var dropdown: OptionButton = $Panel/OptionButton
@onready var job_name: Label = $Panel/JobNameLabel
@onready var job_desc: Label = $Panel/DescriptionLabel
@onready var skills_box: VBoxContainer = $Panel/SkillsContainer

var jobs: Array = []

func _ready() -> void:
	_load_jobs()
	_setup_dropdown()
	if jobs.size() > 0:
		_display_job(0)

func _load_jobs() -> void:
	jobs.clear()
	var file := FileAccess.open(csv_path, FileAccess.READ)
	if file == null:
		printerr("csv not found: %s" % csv_path)
		return

	# Skip header line
	file.get_csv_line(";")
	while not file.eof_reached():
		var row := file.get_csv_line(";")
		if row.size() < 4:
			continue
			
		jobs += [{
			"id": row[0].to_int(),
			"name": row[1],
			"desc": row[2],
			"skills": _skills_name(row[3])
		}]
	file.close()

func _skills_name(raw_text: String) -> Array[String]:
	var skills: Array[String] = []
	for line in raw_text.replace("\r", "").split("\n"):
		for skill in line.split(";"):
			skill = skill.strip_edges()
			if skill != "":
				skills.append(skill)
	return skills

func _setup_dropdown() -> void:
	dropdown.clear()
	for i in range(jobs.size()):
		dropdown.add_item(jobs[i]["name"])
	
	if not dropdown.item_selected.is_connected(func(index): _display_job(index)):
		dropdown.item_selected.connect(func(index): _display_job(index))

func _display_job(index: int) -> void:
	if index < 0 or index >= jobs.size():
		return

	var job = jobs[index]
	job_name.text = job["name"]
	job_desc.text = job["desc"]

	_clear_skills()
	for skill in job["skills"]:
		skills_box.add_child(_create_skill_label(skill))

func _clear_skills() -> void:
	for child in skills_box.get_children():
		child.queue_free()

func _create_skill_label(text: String) -> Label:
	var lbl := Label.new()
	lbl.text = "-> %s" % text
	return lbl
