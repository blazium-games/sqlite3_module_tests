extends AutoworkTest

var test_db_path = "res://test_save.sqlite"
var test_db_global_path = ProjectSettings.globalize_path(test_db_path)

func _before_each() -> void:
	if FileAccess.file_exists(test_db_path):
		DirAccess.remove_absolute(test_db_global_path)

func _after_each() -> void:
	if FileAccess.file_exists(test_db_path):
		DirAccess.remove_absolute(test_db_global_path)

func test_save_and_load_db() -> void:
	var db = SQLiteDatabase.new()
	var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	db.create_table("persists", [col1]).execute([])
	db.insert_row("persists", {"id": 100}).execute([])
	
	var err = ResourceSaver.save(db, test_db_path)
	assert_eq(err, OK, "Should save cleanly")
	db.get_sqlite().close()
	
	# Load
	var loaded_db = ResourceLoader.load(test_db_path, "SQLiteDatabase")
	assert_not_null(loaded_db)
	
	var rows = loaded_db.select_rows("persists", "").execute([]).get_result()
	assert_eq(rows.size(), 1, "Should retain 1 row")
	assert_eq(rows[0]["id"], 100)
