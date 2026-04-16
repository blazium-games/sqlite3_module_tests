extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
	db = SQLiteDatabase.new()
	var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	var col_int = SQLiteColumnSchema.create("c_int", TYPE_INT, null, false, false, false, false)
	var col_float = SQLiteColumnSchema.create("c_float", TYPE_FLOAT, null, false, false, false, false)
	var col_str = SQLiteColumnSchema.create("c_string", TYPE_STRING, null, false, false, false, false)
	var col_blob = SQLiteColumnSchema.create("c_blob", TYPE_PACKED_BYTE_ARRAY, null, false, false, false, false)
	var col_nil = SQLiteColumnSchema.create("c_nil", TYPE_NIL, null, false, false, false, false)
	db.create_table("types", [col1, col_int, col_float, col_str, col_blob, col_nil]).execute([])

func _after_each() -> void:
	if db:
		db.get_sqlite().close()
		db = null

func test_all_types() -> void:
	var data = {
		"c_int": 42,
		"c_float": 3.1415,
		"c_string": "Hello SQLite",
		"c_blob": PackedByteArray([10, 20, 30]),
		"c_nil": null
	}
	var i_res = db.insert_row("types", data).execute([])
	assert_eq(i_res.get_error_code(), 0, "Insert should succeed")

	var s_res = db.select_rows("types", "").execute([])
	assert_eq(s_res.get_error_code(), 0, "Select should succeed")
	var rows = s_res.get_result()
	assert_eq(rows.size(), 1, "Should retrieve 1 row")
	
	var row = rows[0]
	assert_eq(row["c_int"], 42)
	assert_eq(row["c_float"], 3.1415)
	assert_eq(row["c_string"], "Hello SQLite")
	assert_eq(row["c_blob"], PackedByteArray([10, 20, 30]))
	assert_true(row["c_nil"] == null)
