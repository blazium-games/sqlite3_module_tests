extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
	db = SQLiteDatabase.new()
	var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	var col2 = SQLiteColumnSchema.create("nil_col", TYPE_NIL, null, false, false, false, false)
	db.create_table("nils", [col1, col2]).execute([])

func _after_each() -> void:
	if db:
		db.get_sqlite().close()
		db = null

func test_variant_nil_casting() -> void:
	db.insert_row("nils", {"nil_col": null}).execute([])
	
	var r = db.select_rows("nils", "").execute([]).get_result()
	assert_eq(r.size(), 1)
	assert_true(typeof(r[0].nil_col) == TYPE_NIL)
	
	# Try updating to null using parameter bindings
	var query = db.create_query("UPDATE nils SET nil_col = ? WHERE id = ?", [null, r[0].id])
	var update_res = query.execute([])
	assert_eq(update_res.get_error_code(), 0)
