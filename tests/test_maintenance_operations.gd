extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
	db = SQLiteDatabase.new()

func _after_each() -> void:
	if db:
		db.close()
		db = null

func test_vacuum_execution() -> void:
	var col = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	db.create_table("temp_vac", [col]).execute([])
	
	# Insert arbitrary elements
	for i in range(100):
		db.insert_row("temp_vac", {"id": i}).execute([])
		
	# Wipe them forcing dead pages
	db.delete_rows("temp_vac", "").execute([])
	
	# Execute a manual native VACUUM against SQLite connection
	var success = db.vacuum()
	assert_true(success, "Vacuum should execute safely upon active DB")
	
func test_vacuum_no_connection() -> void:
	var d_db = SQLiteDatabase.new()
	d_db.close() # Explicity destroy native sqlite3 pointer
	
	var success = d_db.vacuum()
	assert_false(success, "Vacuum should proactively yield false gracefully on destroyed/nil buffers")
