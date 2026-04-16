extends AutoworkTest

var db: SQLiteDatabase
var wal_triggered_pages: int = 0

func _before_each() -> void:
    db = SQLiteDatabase.new()
    wal_triggered_pages = 0
    # Enable WAL dynamically using a physical file avoiding in-memory skipping WALs
    db.set_resource("user://test_wal_db.sqlite")
    var pragma_res = db.select_rows("pragma_journal_mode", "").execute([]).get_result()
    db.create_query("PRAGMA journal_mode=WAL;").execute([])

    var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
    var col2 = SQLiteColumnSchema.create("balance", TYPE_FLOAT, null, false, false, false, false)
    db.create_table("accounts", [col1, col2]).execute([])

func _after_each() -> void:
    if db:
        db.close()
        db = null
    var dir = DirAccess.open("user://")
    if dir and dir.file_exists("test_wal_db.sqlite"):
        dir.remove("test_wal_db.sqlite")
        dir.remove("test_wal_db.sqlite-wal")
        dir.remove("test_wal_db.sqlite-shm")

func _on_wal_updated(db_name: String, pages: int) -> void:
    wal_triggered_pages += pages

func test_nested_savepoints() -> void:
    db.insert_row("accounts", {"balance": 100.0}).execute([])
    
    db.begin_transaction().execute([])
    db.insert_row("accounts", {"balance": 200.0}).execute([])
    
    db.create_savepoint("deep_insert").execute([])
    db.insert_row("accounts", {"balance": 300.0}).execute([])
    
    var res_inside = db.select_rows("accounts", "").execute([]).get_result()
    assert_eq(res_inside.size(), 3, "All insertions evaluated structurally inside Savepoint bounds")
    
    db.rollback_to_savepoint("deep_insert").execute([])
    db.release_savepoint("deep_insert").execute([])
    
    var res_rolled = db.select_rows("accounts", "").execute([]).get_result()
    assert_eq(res_rolled.size(), 2, "Savepoint organically purged nested insertions completely cleanly without breaking parent bounds")
    
    db.commit_transaction().execute([])
    
    var res_final = db.select_rows("accounts", "").execute([]).get_result()
    assert_eq(res_final.size(), 2, "Transaction finalized successfully maintaining partial rollbacks organically")


func test_wal_hook_triggers() -> void:
    db.connect("wal_updated", _on_wal_updated)
    
    db.insert_row("accounts", {"balance": 999.0}).execute([])
    var wal_res = db.create_query("PRAGMA journal_mode;").execute([]).get_result()
    print("CURRENT JOURNAL MODE: ", wal_res)
    db.insert_row("accounts", {"balance": 555.0}).execute([])
    db.wal_checkpoint()
    
    # We expect native WAL evaluations seamlessly natively over SQLite configurations!
    assert_eq(wal_triggered_pages > 0, true, "WAL dynamically mapped evaluations natively")
    
    db.disconnect("wal_updated", _on_wal_updated)
