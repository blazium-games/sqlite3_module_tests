extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
	db = SQLiteDatabase.new()
	var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	var col2 = SQLiteColumnSchema.create("c_str", TYPE_STRING, null, false, false, false, false)
	db.create_table("people", [col1, col2]).execute([])

func _after_each() -> void:
	if db:
		db.get_sqlite().close()
		db = null

func test_insert_rows() -> void:
	var rows = [
		{"c_str": "Alice"},
		{"c_str": "Bob"},
		{"c_str": "Charlie"}
	]
	# insert_rows expects an Array of Dictionaries
	var q = db.insert_rows("people", rows)
	var res = q.execute([])
	assert_eq(res.get_error_code(), 0, "Batch insert_rows should succeed")
	
	var res_select = db.select_rows("people", "").execute([])
	assert_eq(res_select.get_result().size(), 3, "Should have 3 people")

func test_delete_rows() -> void:
	db.insert_row("people", {"c_str": "Alice"}).execute([])
	db.insert_row("people", {"c_str": "Bob"}).execute([])
	
	var q = db.delete_rows("people", "c_str='Alice'")
	var res = q.execute([])
	assert_eq(res.get_error_code(), 0, "Delete must succeed")
	
	var res_select = db.select_rows("people", "").execute([])
	assert_eq(res_select.get_result().size(), 1, "Only Bob should remain")
	assert_eq(res_select.get_result()[0]["c_str"], "Bob")

func test_drop_table() -> void:
	assert_true(db.get_tables().has("people"), "Table should exist")
	
	var q = db.drop_table("people")
	var res = q.execute([])
	assert_eq(res.get_error_code(), 0, "Drop table must succeed")
	
	assert_false(db.get_tables().has("people"), "Table should be removed")

func test_sqlite_query_batch() -> void:
	db.insert_row("people", {"c_str": "Dan"}).execute([])
	
	# Create a parameterized query
	var q = db.create_query("INSERT INTO people (c_str) VALUES (?)")
	var batch_args = [
		["Eve"],
		["Frank"]
	]
	var res_array = q.batch_execute(batch_args)
	assert_eq(res_array.size(), 2, "Should return results for each batch")
	for r in res_array:
		assert_eq(r.get_error_code(), 0, "Batch execute must succeed")
		
	var sel_res = db.select_rows("people", "").execute([]).get_result()
	assert_eq(sel_res.size(), 3, "Dan, Eve, and Frank should exist")

func test_sqlite_access_manual() -> void:
	var access = db.get_sqlite()
	var msg = access.get_last_error_message()
	assert_eq(msg, "not an error") # SQLite returns "not an error" initially
	
	var code = access.get_last_error_code()
	assert_eq(code, 0)

func test_index_operations() -> void:
	# Insert data
	db.insert_row("people", {"c_str": "IndexPerson"}).execute([])
	
	# Create index
	var q_idx = db.create_index("idx_people_str", "people", ["c_str"], true)
	var r_idx = q_idx.execute([])
	assert_eq(r_idx.get_error_code(), 0, "Unique index creation should succeed")
	
	# Test unique constraint failure
	var q_fail = db.insert_row("people", {"c_str": "IndexPerson"}).execute([])
	assert_ne(q_fail.get_error_code(), 0, "Should fail because of unique index violation")
	
	# Drop index
	var q_drop = db.drop_index("idx_people_str").execute([])
	assert_eq(q_drop.get_error_code(), 0, "Index drop should succeed")
	
	# Now the same insert should work since the constraint is dropped
	var q_success = db.insert_row("people", {"c_str": "IndexPerson"}).execute([])
	assert_eq(q_success.get_error_code(), 0, "Should pass since index was dropped")

