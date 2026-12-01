import 'package:clock_analog/model/alarm_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbHelper {
  Database? _db;
  Future<Database?> get db async {
    if (_db != null) {
      return _db;
    }
    // External storage only exists on Android; fall back to app documents.
    final directory = await getExternalStorageDirectory() ??
        await getApplicationDocumentsDirectory();
    String path = join(directory.path, 'db');
    final db = _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        db.execute(
            "CREATE TABLE alarm(key TEXT PRIMARY KEY,hour TEXT,min TEXT,title TEXT,period TEXT,day TEXT,isEnabled TEXT,alarmId TEXT)");
      },
    );
    return db;
  }

  Future<AlarmModel> insert(AlarmModel model) async {
    final dbclient = await db;
    await dbclient!.insert('alarm', model.toMap());
    return model;
  }

  Future<int> delete(String id) async {
    var dbClient = await db;
    return await dbClient!.delete('alarm', where: 'key = ?', whereArgs: [id]);
  }

  Future<List<AlarmModel>> getData() async {
    var dbClient = await db;
    final List<Map<String, Object?>> queryResult =
        await dbClient!.query('alarm');
    return queryResult.map((e) => AlarmModel.fromMap(e)).toList();
  }
}
