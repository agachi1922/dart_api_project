import 'package:sqlite3/sqlite3.dart';

class AppDatabase {
  late Database db;

  AppDatabase() {
    db = sqlite3.open('dart_api_database.db');
    createTables();
  }

  void createTables() {
    db.execute('''
      CREATE TABLE IF NOT EXISTS products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        description TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    db.execute('''
      CREATE TABLE IF NOT EXISTS chats (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sender TEXT NOT NULL,
        message TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  List<Map<String, dynamic>> getProducts() {
    final result = db.select('SELECT * FROM products ORDER BY id DESC');

    return result.map((row) {
      return {
        'id': row['id'],
        'name': row['name'],
        'price': row['price'],
        'description': row['description'],
        'created_at': row['created_at'],
      };
    }).toList();
  }

  Map<String, dynamic>? getProductById(int id) {
    final result = db.select(
      'SELECT * FROM products WHERE id = ?',
      [id],
    );

    if (result.isEmpty) {
      return null;
    }

    final row = result.first;

    return {
      'id': row['id'],
      'name': row['name'],
      'price': row['price'],
      'description': row['description'],
      'created_at': row['created_at'],
    };
  }

  Map<String, dynamic> insertProduct({
    required String name,
    required double price,
    required String description,
  }) {
    final createdAt = DateTime.now().toIso8601String();

    final statement = db.prepare('''
      INSERT INTO products (name, price, description, created_at)
      VALUES (?, ?, ?, ?)
    ''');

    statement.execute([
      name,
      price,
      description,
      createdAt,
    ]);

    statement.dispose();

    final id = db.lastInsertRowId;

    return {
      'id': id,
      'name': name,
      'price': price,
      'description': description,
      'created_at': createdAt,
    };
  }

  Map<String, dynamic>? updateProduct({
    required int id,
    required String name,
    required double price,
    required String description,
  }) {
    final existingProduct = getProductById(id);

    if (existingProduct == null) {
      return null;
    }

    final statement = db.prepare('''
      UPDATE products
      SET name = ?, price = ?, description = ?
      WHERE id = ?
    ''');

    statement.execute([
      name,
      price,
      description,
      id,
    ]);

    statement.dispose();

    return getProductById(id);
  }

  bool deleteProduct(int id) {
    final existingProduct = getProductById(id);

    if (existingProduct == null) {
      return false;
    }

    final statement = db.prepare('DELETE FROM products WHERE id = ?');
    statement.execute([id]);
    statement.dispose();

    return true;
  }

  List<Map<String, dynamic>> getChats() {
    final result = db.select('SELECT * FROM chats ORDER BY id ASC');

    return result.map((row) {
      return {
        'id': row['id'],
        'sender': row['sender'],
        'message': row['message'],
        'created_at': row['created_at'],
      };
    }).toList();
  }

  Map<String, dynamic> insertChat({
    required String sender,
    required String message,
  }) {
    final createdAt = DateTime.now().toIso8601String();

    final statement = db.prepare('''
      INSERT INTO chats (sender, message, created_at)
      VALUES (?, ?, ?)
    ''');

    statement.execute([
      sender,
      message,
      createdAt,
    ]);

    statement.dispose();

    final id = db.lastInsertRowId;

    return {
      'id': id,
      'sender': sender,
      'message': message,
      'created_at': createdAt,
    };
  }
}