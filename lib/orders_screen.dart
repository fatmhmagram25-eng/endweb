import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 163, 225, 163),
      appBar: AppBar(
        title: const Text(
          "إدارة طلبات العملاء",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "لا توجد طلبات حالياً",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          var orders = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              var order = orders[index];
              var orderData = order.data() as Map<String, dynamic>;
              String status = orderData['status'] ?? 'pending';

              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.all(15),
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "عميل: ${orderData['userName'] ?? 'بدون اسم'}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          _buildStatusBadge(status),
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "إجمالي المبلغ: ${orderData['totalPrice']} ريال",
                              style: const TextStyle(
                                color: Colors.indigo,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              "تاريخ الطلب: ${_formatDate(orderData['createdAt'])}",
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _actionButton(
                              context,
                              order.id,
                              "تجهيز",
                              "processing",
                              Colors.orange,
                              Icons.sync,
                            ),
                            const SizedBox(width: 8),
                            _actionButton(
                              context,
                              order.id,
                              "شحن",
                              "shipped",
                              Colors.blue,
                              Icons.local_shipping,
                            ),
                            const SizedBox(width: 8),
                            _actionButton(
                              context,
                              order.id,
                              "تم التوصيل",
                              "delivered",
                              Colors.green,
                              Icons.check_circle,
                            ),
                            const SizedBox(width: 8),
                            _actionButton(
                              context,
                              order.id,
                              "إلغاء",
                              "cancelled",
                              Colors.red,
                              Icons.cancel,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;

    switch (status) {
      case 'pending':
        color = Colors.grey;
        text = "قيد الانتظار";
        break;
      case 'processing':
        color = Colors.orange;
        text = "قيد التجهيز";
        break;
      case 'shipped':
        color = Colors.blue;
        text = "تم الشحن";
        break;
      case 'delivered':
        color = Colors.green;
        text = "تم التوصيل";
        break;
      case 'cancelled':
        color = Colors.red;
        text = "ملغي";
        break;
      default:
        color = Colors.black;
        text = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _actionButton(
    BuildContext context,
    String orderId,
    String label,
    String status,
    Color color,
    IconData icon,
  ) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      onPressed: () => _updateStatus(context, orderId, status),
      icon: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  void _updateStatus(BuildContext context, String orderId, String newStatus) {
    FirebaseFirestore.instance
        .collection('orders')
        .doc(orderId)
        .update({'status': newStatus})
        .then((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("تم تحديث حالة الطلب إلى $newStatus"),
              backgroundColor: Colors.indigo,
              duration: const Duration(seconds: 1),
            ),
          );
        });
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return "غير معروف";
    DateTime date = (timestamp as Timestamp).toDate();
    return "${date.day}/${date.month}/${date.year} - ${date.hour}:${date.minute}";
  }
}
