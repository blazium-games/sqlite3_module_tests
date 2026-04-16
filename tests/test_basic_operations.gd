extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
	db = SQLiteDatabase.new()

func _after_each() -> void:
	if db:
		db.get_sqlite().close()
		db = null

func test_create_and_insert() -> void:
	assert_not_null(db)
	
	var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	var col2 = SQLiteColumnSchema.create("name", TYPE_STRING, null, false, false, true, false)
	
	var q_create = db.create_table("users", [col1, col2])
	var res_create = q_create.execute([])
	assert_eq(res_create.get_error_code(), 0, "No error creating table")

	var q_insert = db.insert_row("users", {"name": "Test User"})
	var res_insert = q_insert.execute([])
	assert_eq(res_insert.get_error_code(), 0, "No error inserting row")
	assert_eq(db.get_last_insert_rowid(), 1, "Should explicitly populate native rowid after insertion")
	
func test_select_rows() -> void:
	var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	var col2 = SQLiteColumnSchema.create("name", TYPE_STRING, null, false, false, true, false)
	db.create_table("users", [col1, col2]).execute([])
	db.insert_row("users", {"name": "Test User 1"}).execute([])
	db.insert_row("users", {"name": "Test User 2"}).execute([])
	
	var q_select = db.select_rows("users", "")
	var res_select = q_select.execute([])
	assert_eq(res_select.get_error_code(), 0)
	var rows = res_select.get_result()
	assert_eq(rows.size(), 2, "Should have 2 users")
	assert_eq(rows[0]["name"], "Test User 1")
