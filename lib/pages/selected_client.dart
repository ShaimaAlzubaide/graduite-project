import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SelectClientsFromCartsPage extends StatefulWidget {
  final String agentId;
  const SelectClientsFromCartsPage({required this.agentId});

  @override
  State<SelectClientsFromCartsPage> createState() => _SelectClientsFromCartsPageState();
}

class _SelectClientsFromCartsPageState extends State<SelectClientsFromCartsPage> {
  List<DocumentSnapshot> selected = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('carts')
            .where('agent_id', isEqualTo: widget.agentId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
          final carts = snapshot.data!.docs;

          return ListView.builder(
            itemCount: carts.length,
            itemBuilder: (context, index) {
              final cart = carts[index];
              return FutureBuilder<QuerySnapshot>(
                future: cart.reference.collection('clients').get(),
                builder: (context, clientsSnapshot) {
                  if (!clientsSnapshot.hasData) return SizedBox();

                  final clients = clientsSnapshot.data!.docs;

                  return Column(
                    children: clients.map((client) {
                      final isSelected = selected.contains(client);
                      return Card(
                        margin: EdgeInsets.all(8),
                        child: ListTile(
                          title: Text(client['client_name'] ?? 'بدون اسم',style: TextStyle(fontSize: 20,fontFamily: 'Amiri',color: Colors.black),),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('المتجر: ${cart['store_name'] ?? ''}',style: TextStyle(fontSize: 20,fontFamily: 'Amiri',color: Colors.black),),
                              Text('السعر الإجمالي: ${client['total_price_yer']?.toStringAsFixed(2) ?? '0.00'} YER',style: TextStyle(fontSize: 20,fontFamily: 'Amiri',color: Colors.black),),
                            ],
                          ),
                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
                            child: Text('عرض الطلبات',style: TextStyle(fontSize: 20,fontFamily: 'Amiri',color: Colors.white),),
                            onPressed: () async {
                              final ordersSnapshot = await client.reference.collection('orders').get();

                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: Text('طلبات ${client['client_name'] ?? ''}'),
                                  content: SizedBox(
                                    width: double.maxFinite,
                                    child: ListView.builder(
                                      shrinkWrap: true,
                                      itemCount: ordersSnapshot.docs.length,
                                      itemBuilder: (context, i) {
                                        final order = ordersSnapshot.docs[i];
                                        final product = order['product'] as Map<String, dynamic>;
                                        final imageBase64 = product['image'] ?? '';

                                        late Widget imageWidget;
                                        try {
                                          final imageBytes = base64Decode(imageBase64);
                                          imageWidget = Image.memory(
                                            imageBytes,
                                            width: 50,
                                            height: 50,
                                            fit: BoxFit.cover,
                                          );
                                        } catch (_) {
                                          imageWidget = Icon(Icons.broken_image, size: 50);
                                        }

                                        return Card(
                                          margin: EdgeInsets.symmetric(vertical: 6),
                                          child: ListTile(
                                            leading: imageWidget,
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
                            onChanged: (val) {
                              setState(() {
                                if (val == true) {
                                  selected.add(client);
                                } else {
                                  selected.remove(client);
                                }
                              });
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              );
            },
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(8),
        
      ),
    );
  }
}
