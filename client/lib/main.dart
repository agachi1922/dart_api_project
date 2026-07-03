import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const DartApiClientApp());
}

class DartApiClientApp extends StatelessWidget {
  const DartApiClientApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dart API Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final String baseUrl = 'http://localhost:8080';

  List<dynamic> products = [];
  Map<String, dynamic>? weather;

  bool isLoadingProducts = false;
  bool isLoadingWeather = false;

  String productErrorMessage = '';
  String weatherErrorMessage = '';

  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchProducts();
    fetchWeather();
  }

  Future<void> refreshAllData() async {
    await fetchProducts();
    await fetchWeather();
  }

  Future<void> fetchProducts() async {
    setState(() {
      isLoadingProducts = true;
      productErrorMessage = '';
    });

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products'),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        setState(() {
          products = data['data'] ?? [];
        });
      } else {
        setState(() {
          productErrorMessage =
              data['message'] ?? 'Gagal mengambil data produk';
        });
      }
    } catch (e) {
      setState(() {
        productErrorMessage =
            'Gagal terhubung ke backend. Pastikan backend Dart berjalan di http://localhost:8080';
      });
    } finally {
      setState(() {
        isLoadingProducts = false;
      });
    }
  }

  Future<void> fetchWeather() async {
    setState(() {
      isLoadingWeather = true;
      weatherErrorMessage = '';
    });

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/weather'),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        setState(() {
          weather = Map<String, dynamic>.from(data['data']);
        });
      } else {
        setState(() {
          weatherErrorMessage =
              data['message'] ?? 'Gagal mengambil data cuaca';
        });
      }
    } catch (e) {
      setState(() {
        weatherErrorMessage =
            'Gagal mengambil cuaca. Pastikan backend dan koneksi internet aktif.';
      });
    } finally {
      setState(() {
        isLoadingWeather = false;
      });
    }
  }

  Future<void> addProduct() async {
    final name = nameController.text.trim();
    final price = priceController.text.trim();
    final description = descriptionController.text.trim();

    if (name.isEmpty || price.isEmpty || description.isEmpty) {
      showMessage('Nama, harga, dan deskripsi wajib diisi');
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/products'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': name,
          'price': double.tryParse(price) ?? 0,
          'description': description,
        }),
      );

      final data = jsonDecode(response.body);

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          data['success'] == true) {
        nameController.clear();
        priceController.clear();
        descriptionController.clear();

        await fetchProducts();

        showMessage('Produk berhasil ditambahkan');
      } else {
        showMessage(data['message'] ?? 'Gagal menambah produk');
      }
    } catch (e) {
      showMessage('Gagal menambah produk. Backend harus tetap berjalan.');
    }
  }

  Future<void> updateProductDialog(Map<String, dynamic> product) async {
    final TextEditingController editNameController = TextEditingController(
      text: product['name'].toString(),
    );
    final TextEditingController editPriceController = TextEditingController(
      text: product['price'].toString(),
    );
    final TextEditingController editDescriptionController =
        TextEditingController(
      text: product['description'].toString(),
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Produk'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: editNameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Produk',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: editPriceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: editDescriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                await updateProduct(
                  id: product['id'],
                  name: editNameController.text.trim(),
                  price: editPriceController.text.trim(),
                  description: editDescriptionController.text.trim(),
                );

                if (mounted) {
                  Navigator.pop(context);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  Future<void> updateProduct({
    required int id,
    required String name,
    required String price,
    required String description,
  }) async {
    if (name.isEmpty || price.isEmpty || description.isEmpty) {
      showMessage('Nama, harga, dan deskripsi wajib diisi');
      return;
    }

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/products/$id'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': name,
          'price': double.tryParse(price) ?? 0,
          'description': description,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        await fetchProducts();
        showMessage('Produk berhasil diupdate');
      } else {
        showMessage(data['message'] ?? 'Gagal update produk');
      }
    } catch (e) {
      showMessage('Gagal update produk');
    }
  }

  Future<void> deleteProduct(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/products/$id'),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        await fetchProducts();
        showMessage('Produk berhasil dihapus');
      } else {
        showMessage(data['message'] ?? 'Gagal menghapus produk');
      }
    } catch (e) {
      showMessage('Gagal menghapus produk');
    }
  }

  void showMessage(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.blue.shade700,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dart API Dashboard',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Dashboard Flutter untuk menampilkan CRUD API dan API cuaca',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildApiInfo() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Informasi API',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),
            Text('Backend URL: http://localhost:8080'),
            Text('GET: /products'),
            Text('POST: /products'),
            Text('PUT: /products/id'),
            Text('DELETE: /products/id'),
            Text('GET API Luar: /weather'),
          ],
        ),
      ),
    );
  }

  Widget buildWeatherCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hasil API Cuaca dari Open-Meteo',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            if (isLoadingWeather)
              const Center(
                child: CircularProgressIndicator(),
              )
            else if (weatherErrorMessage.isNotEmpty)
              Text(
                weatherErrorMessage,
                style: const TextStyle(
                  color: Colors.red,
                ),
              )
            else if (weather == null)
              const Text('Data cuaca belum tersedia')
            else
              Column(
                children: [
                  infoRow('Kota', weather!['city'].toString()),
                  infoRow('Negara', weather!['country'].toString()),
                  infoRow('Suhu', '${weather!['temperature']} °C'),
                  infoRow(
                    'Kecepatan Angin',
                    '${weather!['windspeed']} km/jam',
                  ),
                  infoRow(
                    'Arah Angin',
                    weather!['winddirection'].toString(),
                  ),
                  infoRow(
                    'Kode Cuaca',
                    weather!['weathercode'].toString(),
                  ),
                  infoRow(
                    'Waktu Update',
                    weather!['time'].toString(),
                  ),
                  infoRow(
                    'Sumber',
                    weather!['source'].toString(),
                  ),
                ],
              ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: fetchWeather,
              icon: const Icon(Icons.cloud),
              label: const Text('Refresh Cuaca'),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildForm() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tambah Produk',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Produk',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: addProduct,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Produk'),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildProductList() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Data Produk dari API',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            if (isLoadingProducts)
              const Center(
                child: CircularProgressIndicator(),
              )
            else if (productErrorMessage.isNotEmpty)
              Text(
                productErrorMessage,
                style: const TextStyle(
                  color: Colors.red,
                ),
              )
            else if (products.isEmpty)
              const Text('Belum ada data produk')
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: products.length,
                separatorBuilder: (context, index) {
                  return const Divider();
                },
                itemBuilder: (context, index) {
                  final product = products[index];

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      child: Text(
                        product['id'].toString(),
                      ),
                    ),
                    title: Text(
                      product['name'].toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      'Harga: Rp ${product['price']}\n'
                      'Deskripsi: ${product['description']}',
                    ),
                    trailing: Wrap(
                      spacing: 8,
                      children: [
                        IconButton(
                          onPressed: () {
                            updateProductDialog(
                              Map<String, dynamic>.from(product),
                            );
                          },
                          icon: const Icon(Icons.edit),
                        ),
                        IconButton(
                          onPressed: () {
                            deleteProduct(product['id']);
                          },
                          icon: const Icon(Icons.delete),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 160,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(': $value'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff3f6fb),
      appBar: AppBar(
        title: const Text('Dart API Dashboard'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: refreshAllData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: refreshAllData,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            buildHeader(),
            const SizedBox(height: 18),
            buildApiInfo(),
            const SizedBox(height: 18),
            buildWeatherCard(),
            const SizedBox(height: 18),
            buildForm(),
            const SizedBox(height: 18),
            buildProductList(),
          ],
        ),
      ),
    );
  }
}