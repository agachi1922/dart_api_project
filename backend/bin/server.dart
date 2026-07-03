import 'dart:convert';
import 'dart:io';

import 'package:dart_api_backend/database.dart';
import 'package:dart_api_backend/response_helper.dart';
import 'package:dart_api_backend/weather_service.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_router/shelf_router.dart';

final AppDatabase database = AppDatabase();
final WeatherService weatherService = WeatherService();

Future<void> main() async {
  final router = Router();

  router.get('/', (Request request) {
    return jsonResponse({
      'success': true,
      'message': 'Backend Dart REST API berjalan',
      'endpoints': [
        'GET /products',
        'GET /products/<id>',
        'POST /products',
        'PUT /products/<id>',
        'DELETE /products/<id>',
        'GET /weather',
        'GET /chats',
        'POST /chats',
      ],
    });
  });

  router.get('/products', (Request request) {
    final products = database.getProducts();

    return jsonResponse({
      'success': true,
      'message': 'Data produk berhasil diambil',
      'data': products,
    });
  });

  router.get('/products/<id>', (Request request, String id) {
    final productId = int.tryParse(id);

    if (productId == null) {
      return jsonResponse({
        'success': false,
        'message': 'ID produk tidak valid',
      }, statusCode: 400);
    }

    final product = database.getProductById(productId);

    if (product == null) {
      return jsonResponse({
        'success': false,
        'message': 'Produk tidak ditemukan',
      }, statusCode: 404);
    }

    return jsonResponse({
      'success': true,
      'message': 'Detail produk berhasil diambil',
      'data': product,
    });
  });

  router.post('/products', (Request request) async {
    try {
      final body = await request.readAsString();

      if (body.trim().isEmpty) {
        return jsonResponse({
          'success': false,
          'message': 'Body request tidak boleh kosong',
        }, statusCode: 400);
      }

      final data = jsonDecode(body);

      final name = data['name'];
      final price = data['price'];
      final description = data['description'];

      if (name == null || name.toString().trim().isEmpty) {
        return jsonResponse({
          'success': false,
          'message': 'Nama produk wajib diisi',
        }, statusCode: 400);
      }

      if (price == null || price.toString().trim().isEmpty) {
        return jsonResponse({
          'success': false,
          'message': 'Harga produk wajib diisi',
        }, statusCode: 400);
      }

      if (description == null || description.toString().trim().isEmpty) {
        return jsonResponse({
          'success': false,
          'message': 'Deskripsi produk wajib diisi',
        }, statusCode: 400);
      }

      final product = database.insertProduct(
        name: name.toString(),
        price: double.parse(price.toString()),
        description: description.toString(),
      );

      return jsonResponse({
        'success': true,
        'message': 'Produk berhasil ditambahkan',
        'data': product,
      }, statusCode: 201);
    } catch (e) {
      return jsonResponse({
        'success': false,
        'message': 'Terjadi kesalahan saat menambah produk',
        'error': e.toString(),
      }, statusCode: 500);
    }
  });

  router.put('/products/<id>', (Request request, String id) async {
    try {
      final productId = int.tryParse(id);

      if (productId == null) {
        return jsonResponse({
          'success': false,
          'message': 'ID produk tidak valid',
        }, statusCode: 400);
      }

      final body = await request.readAsString();

      if (body.trim().isEmpty) {
        return jsonResponse({
          'success': false,
          'message': 'Body request tidak boleh kosong',
        }, statusCode: 400);
      }

      final data = jsonDecode(body);

      final name = data['name'];
      final price = data['price'];
      final description = data['description'];

      if (name == null || name.toString().trim().isEmpty) {
        return jsonResponse({
          'success': false,
          'message': 'Nama produk wajib diisi',
        }, statusCode: 400);
      }

      if (price == null || price.toString().trim().isEmpty) {
        return jsonResponse({
          'success': false,
          'message': 'Harga produk wajib diisi',
        }, statusCode: 400);
      }

      if (description == null || description.toString().trim().isEmpty) {
        return jsonResponse({
          'success': false,
          'message': 'Deskripsi produk wajib diisi',
        }, statusCode: 400);
      }

      final product = database.updateProduct(
        id: productId,
        name: name.toString(),
        price: double.parse(price.toString()),
        description: description.toString(),
      );

      if (product == null) {
        return jsonResponse({
          'success': false,
          'message': 'Produk tidak ditemukan',
        }, statusCode: 404);
      }

      return jsonResponse({
        'success': true,
        'message': 'Produk berhasil diupdate',
        'data': product,
      });
    } catch (e) {
      return jsonResponse({
        'success': false,
        'message': 'Terjadi kesalahan saat mengupdate produk',
        'error': e.toString(),
      }, statusCode: 500);
    }
  });

  router.delete('/products/<id>', (Request request, String id) {
    final productId = int.tryParse(id);

    if (productId == null) {
      return jsonResponse({
        'success': false,
        'message': 'ID produk tidak valid',
      }, statusCode: 400);
    }

    final deleted = database.deleteProduct(productId);

    if (!deleted) {
      return jsonResponse({
        'success': false,
        'message': 'Produk tidak ditemukan',
      }, statusCode: 404);
    }

    return jsonResponse({
      'success': true,
      'message': 'Produk berhasil dihapus',
    });
  });

  router.get('/weather', (Request request) async {
    try {
      final weather = await weatherService.getWeather();

      return jsonResponse({
        'success': true,
        'message': 'Data cuaca berhasil diambil dari API luar',
        'data': weather,
      });
    } catch (e) {
      return jsonResponse({
        'success': false,
        'message': 'Gagal mengambil data cuaca',
        'error': e.toString(),
      }, statusCode: 500);
    }
  });

  router.get('/chats', (Request request) {
    final chats = database.getChats();

    return jsonResponse({
      'success': true,
      'message': 'Riwayat chat berhasil diambil',
      'data': chats,
    });
  });

  router.post('/chats', (Request request) async {
    try {
      final body = await request.readAsString();

      if (body.trim().isEmpty) {
        return jsonResponse({
          'success': false,
          'message': 'Body request tidak boleh kosong',
        }, statusCode: 400);
      }

      final data = jsonDecode(body);

      final sender = data['sender'];
      final message = data['message'];

      if (sender == null || sender.toString().trim().isEmpty) {
        return jsonResponse({
          'success': false,
          'message': 'Sender wajib diisi',
        }, statusCode: 400);
      }

      if (message == null || message.toString().trim().isEmpty) {
        return jsonResponse({
          'success': false,
          'message': 'Message wajib diisi',
        }, statusCode: 400);
      }

      final userChat = database.insertChat(
        sender: sender.toString(),
        message: message.toString(),
      );

      final botReply = database.insertChat(
        sender: 'Bot Dart',
        message: generateBotReply(message.toString()),
      );

      return jsonResponse({
        'success': true,
        'message': 'Chat berhasil disimpan',
        'data': {
          'user_chat': userChat,
          'bot_reply': botReply,
        },
      }, statusCode: 201);
    } catch (e) {
      return jsonResponse({
        'success': false,
        'message': 'Terjadi kesalahan saat menyimpan chat',
        'error': e.toString(),
      }, statusCode: 500);
    }
  });

  router.options('/<ignored|.*>', (Request request) {
    return Response.ok('', headers: {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Headers': 'Origin, Content-Type, Authorization',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    });
  });

  final handler = Pipeline()
      .addMiddleware(logRequests())
      .addHandler(router.call);

  final server = await serve(
    handler,
    InternetAddress.anyIPv4,
    8080,
  );

  print('==============================================');
  print('Backend Dart REST API berjalan');
  print('Local: http://localhost:8080');
  print('Port: ${server.port}');
  print('Endpoint produk: http://localhost:8080/products');
  print('Endpoint cuaca: http://localhost:8080/weather');
  print('Endpoint chat: http://localhost:8080/chats');
  print('==============================================');
}

String generateBotReply(String message) {
  final lowerMessage = message.toLowerCase();

  if (lowerMessage.contains('halo') || lowerMessage.contains('hai')) {
    return 'Halo juga, saya Bot Dart. Ada yang bisa saya bantu?';
  }

  if (lowerMessage.contains('cuaca')) {
    return 'Untuk melihat cuaca, silakan cek bagian API Cuaca di dashboard.';
  }

  if (lowerMessage.contains('produk')) {
    return 'Data produk dapat ditambah, dilihat, diubah, dan dihapus melalui endpoint CRUD.';
  }

  if (lowerMessage.contains('dart')) {
    return 'Dart adalah bahasa pemrograman yang digunakan untuk backend dan Flutter pada project ini.';
  }

  if (lowerMessage.contains('tugas')) {
    return 'Tugas ini berisi REST API Dart, CRUD, API luar, dashboard Flutter, dan chat sederhana.';
  }

  return 'Pesan kamu sudah saya terima dan berhasil disimpan ke database.';
}