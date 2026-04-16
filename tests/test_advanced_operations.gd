extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
	db = SQLiteDatabase.new()
	var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	var col2 = SQLiteColumnSchema.create("val", TYPE_INT, null, false, false, false, false)
	db.create_table("data", [col1, col2]).execute([])

func _after_each() -> void:
	if db:
		db.get_sqlite().close()
		db = null

func test_update_rows() -> void:
	db.insert_row("data", {"val": 10}).execute([])
	db.insert_row("data", {"val": 20}).execute([])

	var q_update = db.update_rows("data", "val=10", {"val": 15})
	var res_update = q_update.execute([])
	assert_eq(res_update.get_error_code(), 0, "Update must succeed")
	
	var res_select = db.select_rows("data", "val=15").execute([])
	var rows = res_select.get_result()
	assert_eq(rows.size(), 1, "Should find 1 updated row")
	assert_eq(rows[0]["val"], 15)

func test_get_columns() -> void:
	var cols = db.get_columns("data")
	assert_eq(cols.size(), 2)
	assert_eq(cols[0].get_name(), "id")
	assert_eq(cols[1].get_name(), "val")
