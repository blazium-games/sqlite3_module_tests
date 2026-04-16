extends AutoworkTest

var db: SQLiteDatabase
var updates_caught = 0
var commits_caught = 0
var rollbacks_caught = 0

func _before_each() -> void:
    db = SQLiteDatabase.new()
    db.connect("row_updated", _on_row_updated)
    db.connect("transaction_committed", _on_transaction_committed)
    db.connect("transaction_rolled_back", _on_transaction_rolled_back)
    
    var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
    var col2 = SQLiteColumnSchema.create("value", TYPE_STRING, null, false, false, false, false)
    db.create_table("hooks", [col1, col2]).execute([])
    
    updates_caught = 0
    commits_caught = 0
    rollbacks_caught = 0

func _after_each() -> void:
    if db:
        db.get_sqlite().close()
        db = null

func _on_row_updated(op: int, db_name: String, table_name: String, rowid: int) -> void:
    if table_name == "hooks":
        updates_caught += 1

func _on_transaction_committed() -> void:
    commits_caught += 1

func _on_transaction_rolled_back() -> void:
    rollbacks_caught += 1

func test_reactive_hooks() -> void:
    # 1. Test Updates
    db.insert_row("hooks", {"value": "first"}).execute([])
    assert_eq(updates_caught, 1, "Should catch native SQLite insert hook instantly")
    
    db.insert_row("hooks", {"value": "second"}).execute([])
    assert_eq(updates_caught, 2, "Second row insert caught natively")

    db.update_rows("hooks", "id = 1", {"value": "first_modified"}).execute([])
    assert_eq(updates_caught, 3, "Native update execution triggers Godot signal dynamically")
    
    # 2. Test Transactions
    db.begin_transaction().execute([])
    db.insert_row("hooks", {"value": "transactional"}).execute([])
    db.commit_transaction().execute([])
    
    assert_eq(updates_caught, 4, "Transactional insert caught updates")
    assert_eq(commits_caught, 4, "Commit hook resolved flawlessly (3 implicit autocommits + 1 explicit)")
    
    # 3. Test Rollback
    db.begin_transaction().execute([])
    db.insert_row("hooks", {"value": "rollback"}).execute([])
    db.rollback_transaction().execute([])
    
    assert_eq(updates_caught, 5, "Rollback insert still triggered an update internally during the log evaluation")
    assert_eq(rollbacks_caught, 1, "Native Rollback correctly bubbled up")
