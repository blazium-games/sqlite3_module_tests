extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
	db = SQLiteDatabase.new()

func _after_each() -> void:
	if db:
		db.close()
		db = null

func test_diagnostics_changes_and_timeout() -> void:
	# Test Busy Timeout Native Setup
	var timeout_success = db.set_busy_timeout(1000)
	assert_true(timeout_success, "Should successfully inject SQLite busy timeout seamlessly")
	
	var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	var col2 = SQLiteColumnSchema.create("count", TYPE_INT, null, false, false, true, false)
	
	db.create_table("tracker", [col1, col2]).execute([])
	
	# Initial insert
	db.insert_row("tracker", {"count": 100}).execute([])
	
	# Changes should log 1 for that insert
	var current_changes = db.get_changes()
	assert_eq(current_changes, 1, "Should reflect precisely 1 tracked execute row change natively")
	
	# Execute a multi-delete implicitly tracking rows manually dropped
	db.insert_row("tracker", {"count": 200}).execute([])
	db.insert_row("tracker", {"count": 300}).execute([])
	db.delete_rows("tracker", "count > 150").execute([])
	
	var del_changes = db.get_changes()
	assert_eq(del_changes, 2, "Should successfully reflect multiple distinct row deletions dynamically")
	
	# Assert absolute total memory changes
	var total_changes = db.get_total_changes()
	assert_gt(total_changes, 2, "Cumulative tracker over active SQLite DB must reflect aggregate modification hooks")
