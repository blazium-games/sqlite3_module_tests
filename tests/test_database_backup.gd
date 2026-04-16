extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
	if FileAccess.file_exists("user://save_dump.db"):
		var _err = DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save_dump.db"))
	
	db = SQLiteDatabase.new()

func _after_each() -> void:
	if db:
		db.get_sqlite().close()
		db = null

func test_backup_and_restore() -> void:
	# Populate In-Memory Database
	var col = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	var col2 = SQLiteColumnSchema.create("user_state", TYPE_STRING, null, false, false, false, false)
	db.create_table("states", [col, col2]).execute([])
	db.insert_row("states", {"user_state": "Sleeping"}).execute([])

	# Backup to Disk
	var dump_path = "user://save_dump.db"
	var success = db.backup_to(dump_path)
	assert_true(success, "Should backup database seamlessly to disk")
	assert_true(FileAccess.file_exists(dump_path), "Backed up file should exist")

	# Destroy RAM database internally
	db.drop_table("states").execute([])
	var result = db.select_rows("states", "").execute([])
	assert_ne(result.get_error_code(), 0, "Table should be gone entirely")

	# Restore from Disk natively seamlessly onto RAM
	var r_success = db.restore_from(dump_path)
	assert_true(r_success, "Should perfectly restore mapping without breaking connection")
	
	# Verify
	var rows = db.select_rows("states", "").execute([]).get_result()
	assert_eq(rows.size(), 1)
	assert_eq(rows[0]["user_state"], "Sleeping")

func test_load_from_override() -> void:
	# Initial structural Database
	var dump_path = "user://save_dump.db"
	db.get_sqlite().open(dump_path)
	var col = SQLiteColumnSchema.create("config", TYPE_STRING, null, false, false, false, false)
	db.create_table("settings", [col]).execute([])
	db.insert_row("settings", {"config": "Graphics=High"}).execute([])
	
	# Open fresh memory, then explicitly load override
	var memory_db = SQLiteDatabase.new()
	memory_db.create_table("garbage", [col]).execute([])
	
	memory_db.load_from(dump_path)
	
	var rows = memory_db.select_rows("settings", "").execute([]).get_result()
	assert_eq(rows.size(), 1, "Should correctly map to new disk pipeline")
	assert_eq(rows[0]["config"], "Graphics=High")
