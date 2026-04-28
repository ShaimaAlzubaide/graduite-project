import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SelectClientsPage extends StatefulWidget {
  final String agentId;
  const SelectClientsPage({required this.agentId});

  @override
  State<SelectClientsPage> createState() => _SelectClientsPageState();
}

class _SelectClientsPageState extends State<SelectClientsPage> {
  List<Map<String, dynamic>> selected = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('اختيار العملاء')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('order_clients')
            .where('agent_id', isEqualTo: widget.agentId)
            .where('status', isEqualTo: 'في الانتظار')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
          final clients = snapshot.data!.docs;

          return ListView.builder(
            itemCount: clients.length,
            itemBuilder: (context, index) {
              final client = clients[index];
              final isSelected = selected.any((e) => e['doc'].id == client.id);

              return Card(
                margin: EdgeInsets.all(8),
                child: ListTile(
                  title: Text(client['client_name']),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('المتجر: ${client['store_name']}'),
                      Text('السعر الإجمالي: ${client['total_price_yer'].toStringAsFixed(2)} YER'),
                    ],
                  ),
                  trailing: ElevatedButton(
                    child: Text('عرض الطلبات'),
                    onPressed: () async {
                      final ordersSnapshot = await client.reference.collection('orders').get();

                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text('طلبات ${client['client_name']}'),
                          content: SizedBox(
                            width: double.maxFinite,
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: ordersSnapshot.docs.length,
                              itemBuilder: (context, i) {
                                final order = ordersSnapshot.docs[i];
                                final product = order['product'] as Map<String, dynamic>;
                                final imageBase64 = product['image'] ?? '';
                                final imageBytes = base64Decode(imageBase64);

                                return Card(
                                  margin: EdgeInsets.symmetric(vertical: 6),
                                  child: ListTile(
                                    leading: Image.memory(
                                      imageBytes,
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                    ),
                                    title: Text(product['description'] ?? ''),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('السعر: ${product['price_yer']} YER'),
                                        Text('النوع: ${product['type']}'),
                                        Text('المتجر: ${product['store']}'),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text('إغلاق'),
                            )
                          ],
                        ),
                      );
                    },
                  ),
                  leading: Checkbox(
                    value: isSelected,
                    onChanged: (val) async {
                      if (val == true) {
                        final ordersSnapshot = await client.reference.collection('orders').get();
                        final orders = ordersSnapshot.docs.map((doc) => doc.data()).toList();

                        setState(() {
                          selected.add({'doc': client, 'orders': orders});
                        });
                      } else {
                        setState(() {
                          selected.removeWhere((e) => e['doc'].id == client.id);
                        });
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(8),
        child: ElevatedButton(
          child: Text('إضافة إلى السلة (${selected.length})'),
          onPressed: () {
            Navigator.pop(context, selected);
          },
        ),
      ),
    );
  }
}
