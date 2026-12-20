# Sqlite3 Module Tests

<p align="center"><img src=".github/readme/card.png" width="100%" alt="SQLite module tests for Blazium Engine"></p>

**SQLite:** SQLite databases with queries, blobs, backups and schema inspection.

Main classes: `SQLite`, `SQLiteDatabase`, `SQLiteQuery`, `SQLiteBackup`.

## Watch it run

<a href="https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-sqlite3-walkthrough.mp4"><img src=".github/readme/results.png" width="100%" alt="The SQLite tests running on Blazium 0.9.83"></a>

Recorded on 2026-12-19 with the released Blazium 0.9.83 editor for Windows (Godot 4.8 line): **56 tests, 179 checks, none failing.** [Watch the walkthrough](https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-sqlite3-walkthrough.mp4) (30 s). It shows the test files, the code of one test and the real run, with nothing typed by hand.

Run the same tests yourself from this folder. The [Blazium CLI](https://blazium.app/download/cli) downloads the exact editor version and gives you its path, so you test on the same build as the recording:

```bash
blazium-cli install 0.9.83
"$(blazium-cli editors path 0.9.83)" --headless --path . -s run_tests.gd
```

In PowerShell:

```powershell
blazium-cli install 0.9.83
& (blazium-cli editors path 0.9.83) --headless --path . -s run_tests.gd
```

To try another build, install it by version number (`blazium-cli install <version>`) and pass that number to `editors path`. `blazium-cli editors` lists what you have installed.

Read more: [SQLite on the Blazium blog](https://blazium.app/news/sqlite3-module).
