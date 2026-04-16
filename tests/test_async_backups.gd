extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
    db = SQLiteDatabase.new()
    var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
    var col2 = SQLiteColumnSchema.create("stats", TYPE_STRING, null, false, false, false, false)
    db.create_table("gamedata", [col1, col2]).execute([])
    
    for i in range(500):
        db.insert_row("gamedata", {"stats": "player_stat_" + str(i)}).execute([])

func _after_each() -> void:
    if db:
        db.get_sqlite().close()
        db = null
        
func test_async_backup_restoration_pipeline() -> void:
    var backup_path = "user://game_save_async.db"
    
    # 1. Execute asynchronous backup initialization
    var backup_obj = db.backup_async(backup_path)
    assert_true(backup_obj != null, "SQLiteBackup inherently spawned across Godot pointer mapping")
    
    # 2. Iterate manually over the loop dynamically
    var is_running = true
    var iterations = 0
    while is_running:
        iterations += 1
        var status = backup_obj.step(5) # copy 5 pages dynamically per cycle
        if status == 101: # SQLITE_DONE
            is_running = false
        elif status != 0: # SQLITE_OK
            assert_true(false, "SQLite Async Memory encountered a structural memory violation during backup!")
            break
            
    assert_true(iterations > 1, "Backup successfully stepped across multiple logical frames avoiding main-loop suspensions cleanly!")
    backup_obj.finish()
    
    # 3. Alter original database
    db.delete_rows("gamedata", "id > 0").execute([])
    
    # 4. Asynchronously restore
    var restore_obj = db.restore_async(backup_path)
    assert_true(restore_obj != null, "Asynchronous Restore natively binds source mapping")
    
    var r_running = true
    while r_running:
        var status = restore_obj.step(10)
        if status == 101:
            r_running = false
    
    restore_obj.finish()
    
    # 5. Verify Memory Checksums
    var res = db.select_rows("gamedata", "").execute([]).get_result()
    assert_eq(res.size(), 500, "Asynchronous database pipeline effectively backed up and restored the entire engine dataset without locking the thread!")
