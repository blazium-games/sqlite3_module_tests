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

func test_transactions_commit() -> void:
	# Begin transaction
	db.begin_transaction().execute([])
	
	db.insert_row("people", {"c_str": "Transaction 1"}).execute([])
	db.insert_row("people", {"c_str": "Transaction 2"}).execute([])
	
	# Commit transaction
	db.commit_transaction().execute([])
	
	var sel_res = db.select_rows("people", "").execute([]).get_result()
	assert_eq(sel_res.size(), 2, "Both rows should persist after commit")

func test_transactions_rollback() -> void:
	# Begin transaction
	db.begin_transaction().execute([])
	
	db.insert_row("people", {"c_str": "Rollback 1"}).execute([])
	db.insert_row("people", {"c_str": "Rollback 2"}).execute([])
	
	# Rollback transaction
	db.rollback_transaction().execute([])
	
	var sel_res = db.select_rows("people", "").execute([]).get_result()
	assert_eq(sel_res.size(), 0, "No rows should exist because of rollback")

func test_query_state() -> void:
	var q = db.create_query("SELECT * FROM people")
	assert_false(q.is_ready(), "Query should not be ready before execution or explicit prepare")
	
	var res = q.execute([])
	assert_eq(res.get_error_code(), 0)
	assert_true(q.is_ready(), "Query should be ready and prepared now")
	
	q.finalize()
	assert_false(q.is_ready(), "Query should no longer be ready after finalize")
