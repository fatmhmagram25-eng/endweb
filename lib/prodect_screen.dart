import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'login_screen.dart';
import 'orders_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  bool _isUploading = false;

  // اختيار ورفع ملف Excel
  Future<void> _pickAndUploadExcel() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
      withData: true,
    );

    if (result != null) {
      setState(() => _isUploading = true);

      try {
        var bytes = result.files.first.bytes;

        if (bytes == null) {
          throw Exception("لم يتم العثور على الملف");
        }

        var excel = Excel.decodeBytes(bytes);

        for (var table in excel.tables.keys) {
          var rows = excel.tables[table]!.rows;

          // تخطي أول صف لأنه العناوين
          for (int i = 1; i < rows.length; i++) {
            var row = rows[i];

            await FirebaseFirestore.instance.collection('products').add({
              'name': row[0]?.value.toString() ?? '',
              'price': double.tryParse(row[1]?.value.toString() ?? '0') ?? 0,
              'description': row[2]?.value.toString() ?? '',
              'image': row[3]?.value.toString() ?? '',
              'createdAt': FieldValue.serverTimestamp(),
            });
          }
        }

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("تم رفع المنتجات بنجاح")));
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("حدث خطأ: $e")));
      }

      setState(() => _isUploading = false);
    }
  }

  // نافذة تعديل المنتج
  void _showEditDialog(String docId, Map<String, dynamic> data) {
    final nameController = TextEditingController(text: data['name']);

    final priceController = TextEditingController(
      text: data['price'].toString(),
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("تعديل المنتج"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "اسم المنتج"),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "السعر"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("إلغاء"),
            ),

            ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('products')
                    .doc(docId)
                    .update({
                      'name': nameController.text,
                      'price': double.tryParse(priceController.text) ?? 0,
                    });

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("تم تحديث المنتج")),
                );
              },
              child: const Text("حفظ"),
            ),
          ],
        );
      },
    );
  }

  // تسجيل الخروج
  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 178, 228, 204),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              child: Center(
                child: Text(
                  "لوحة التحكم",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.shopping_bag),
              title: const Text("المنتجات"),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const ProductsScreen()),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.receipt_long),
              title: const Text("الطلبات"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OrdersScreen()),
                );
              },
            ),
          ],
        ),
      ),

      appBar: AppBar(
        title: const Text("إدارة المنتجات"),

        actions: [
          // زر تسجيل الخروج
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: "تسجيل الخروج",
          ),

          // زر رفع الاكسل
          _isUploading
              ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                )
              : ElevatedButton.icon(
                  onPressed: _pickAndUploadExcel,
                  icon: const Icon(Icons.upload_file),
                  label: const Text("رفع Excel"),
                ),

          const SizedBox(width: 10),
        ],
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('products')
            .orderBy('createdAt', descending: true)
            .snapshots(),

        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("لا توجد منتجات"));
          }

          return ListView.builder(
            itemCount: docs.length,

            itemBuilder: (context, index) {
              var product = docs[index].data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),

                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      product['image'] ?? '',
                      width: 55,
                      height: 55,
                      fit: BoxFit.cover,

                      errorBuilder: (_, __, ___) => Container(
                        width: 55,
                        height: 55,
                        color: Colors.grey.shade300,
                        child: const Icon(Icons.image),
                      ),
                    ),
                  ),

                  title: Text(
                    product['name'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  subtitle: Text("${product['price']} ريال"),

                  trailing: IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),

                    onPressed: () {
                      _showEditDialog(docs[index].id, product);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
