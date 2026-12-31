

import 'package:sembast_web/sembast_web.dart';

/// Browser-based persistent database for FIELDTRACE.
class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Database? _database;
  Future<Database>? _openingDatabase;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _openingDatabase ??= databaseFactoryWeb.openDatabase(
      'fieldtrace.db',
    );

    try {
      _database = await _openingDatabase!;
      return _database!;
    } catch (_) {
      _openingDatabase = null;
      rethrow;
    }
  }
}
