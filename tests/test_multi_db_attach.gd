extends AutoworkTest

var primary_db: SQLiteDatabase

func _before_each() -> void:
	if FileAccess.file_exists("user://primary.db"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://primary.db"))
	if FileAccess.file_exists("user://secondary.db"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://secondary.db"))
		
	primary_db = SQLiteDatabase.new()
	primary_db.get_sqlite().open("user://primary.db")
	var p_col = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	var p_col2 = SQLiteColumnSchema.create("name", TYPE_STRING, null, false, false, false, false)
	primary_db.create_table("people", [p_col, p_col2]).execute([])
	primary_db.insert_row("people", {"name": "Alice"}).execute([])

func _after_each() -> void:
	if primary_db:
		primary_db.get_sqlite().close()
		primary_db = null

func test_attach_secondary_db() -> void:
	# Create secondary first
	var secondary_db = SQLiteDatabase.new()
	secondary_db.get_sqlite().open("user://secondary.db")
	var s_col = SQLiteColumnSchema.create("person_id", TYPE_INT, null, false, false, false, false)
	var s_col2 = SQLiteColumnSchema.create("score", TYPE_INT, null, false, false, false, false)
	secondary_db.create_table("scores", [s_col, s_col2]).execute([])
	secondary_db.insert_row("scores", {"person_id": 1, "score": 9000}).execute([])
	secondary_db.get_sqlite().close()
	
	# Attach secondary to primary
	var attach_res = primary_db.attach_database("user://secondary.db", "secondary")
	assert_true(attach_res, "Attach database should return true")
	
	# Perform cross query
	var query = primary_db.create_query("SELECT p.name, s.score FROM people p INNER JOIN secondary.scores s ON p.id = s.person_id;")
	var res = query.execute([]).get_result()
	
	assert_eq(res.size(), 1)
	assert_eq(res[0].name, "Alice")
	assert_eq(res[0].score, 9000)
	
	# Detach
	var detach_res = primary_db.detach_database("secondary")
	assert_true(detach_res, "Detach database should return true")
