extends AutoworkTest

func _run_db_thread() -> void:
	var db = SQLiteDatabase.new()
	var col = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	var col2 = SQLiteColumnSchema.create("data", TYPE_STRING, null, false, false, false, false)
	db.create_table("data_table", [col, col2]).execute([])
	
	# Thresh writes
	for i in range(100):
		db.insert_row("data_table", {"data": "Item " + str(i)}).execute([])
		
	# Thresh reads
	var read_res = db.select_rows("data_table", "id > 50").execute([]).get_result()
	assert_eq(read_res.size(), 50)
	
	db.get_sqlite().close()

func test_multithread_6_dbs() -> void:
	var tasks = []
	tasks.append(WorkerThreadPool.add_task(_run_db_thread))
	tasks.append(WorkerThreadPool.add_task(_run_db_thread))
	tasks.append(WorkerThreadPool.add_task(_run_db_thread))
	tasks.append(WorkerThreadPool.add_task(_run_db_thread))
	tasks.append(WorkerThreadPool.add_task(_run_db_thread))
	tasks.append(WorkerThreadPool.add_task(_run_db_thread))
	
	for task in tasks:
		WorkerThreadPool.wait_for_task_completion(task)
