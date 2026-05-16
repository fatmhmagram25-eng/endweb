import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:webfire/orders_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  bool _isUploading = false;

  // دالة اختيار ورفع ملف الاكسل
  Future<void> _pickAndUploadExcel() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
      withData: true, // مهم جداً للويب للحصول على البيانات
    );

    if (result != null) {
      setState(() => _isUploading = true);
      try {
        var bytes = result.files.first.bytes;
        var excel = Excel.decodeBytes(bytes!);

        // نفترض أن البيانات في الصفحة الأولى (Sheet1)
        for (var table in excel.tables.keys) {
          var rows = excel.tables[table]!.rows;

          // نبدأ من 1 لتخطي صف العناوين
          for (int i = 1; i < rows.length; i++) {
            var row = rows[i];

            // رفع البيانات لـ Firestore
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
        ).showSnackBar(const SnackBar(content: Text("تم رفع المنتجات بنجاح!")));
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("خطأ في الرفع: $e")));
      }
      setState(() => _isUploading = false);
    }
  }

  void _showEditDialog(String docId, Map<String, dynamic> data) {
    final nameController = TextEditingController(text: data['name']);
    final priceController = TextEditingController(
      text: data['price'].toString(),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("تعديل المنتج"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "الاسم"),
            ),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: "السعر"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('products')
                  .doc(docId)
                  .update({
                    'name': nameController.text,
                    'price': double.tryParse(priceController.text) ?? 0.0,
                  });
              Navigator.pop(context);
            },
            child: const Text("حفظ"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              child: Text("لوحة التحكم", style: TextStyle(fontSize: 20)),
            ),
            ListTile(
              title: const Text("المنتجات"),
              onTap: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ProductsScreen()),
              ),
            ),
            ListTile(
              title: const Text("الطلبات"),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrdersScreen()),
              ),
            ),
          ],
        ),
      ),

      appBar: AppBar(
        title: const Text("إدارة المنتجات"),
        actions: [
          _isUploading
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(color: Colors.white),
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
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          var docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var product = docs[index].data() as Map<String, dynamic>;
              return ListTile(
                leading: Image.network(
                  product['image'] ?? '',
                  width: 50,
                  errorBuilder: (_, __, ___) => const Icon(Icons.image),
                ),
                title: Text(product['name'] ?? ''),
                subtitle: Text("${product['price']} ريال"),
                trailing: IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () {
                    _showEditDialog(docs[index].id, product);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
