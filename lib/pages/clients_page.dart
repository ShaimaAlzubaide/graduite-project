import 'dart:convert';
import 'package:agent_app/constants.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrderClientsPage extends StatefulWidget {
  const OrderClientsPage({super.key});

  @override
  State<OrderClientsPage> createState() => _OrderClientsPageState();
}

class _OrderClientsPageState extends State<OrderClientsPage> {
  String selectedStore = 'الكل';
  String searchQuery = '';
  List<String> allStores = ['الكل'];
  String? currentAgentId;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      currentAgentId = user.uid;
      await _loadStoresFromAgent();
    }
  }

  Future<void> _loadStoresFromAgent() async {
    if (currentAgentId == null) return;

    final doc = await FirebaseFirestore.instance.collection('agents').doc(currentAgentId).get();
    final List<dynamic> stores = doc.data()?['stores'] ?? [];

    setState(() {
      allStores = ['الكل', ...stores.map((e) => e.toString()).toList()];
    });
  }

  void _showOrderDetailsDialog(DocumentSnapshot clientData) {
    final data = clientData.data() as Map<String, dynamic>;
    final clientName = data['client_name'] ?? '';
    final storeName = data['store_name'] ?? '';
    final clientPhone = data['client_phone'] ?? '';
    final clientEmail = data['client_email'] ?? '';
    final totalPrice = data.containsKey('total_price_yer')
        ? (data['total_price_yer'] ?? 0).toDouble()
        : 0.0;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            '$clientName - $storeName',
            style: const TextStyle(fontFamily:  'Readexpro', fontWeight: FontWeight.bold,fontSize: 20),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('رقم الهاتف: $clientPhone', style: const TextStyle(fontFamily: 'Readexpro')),
                Text('البريد الإلكتروني: $clientEmail', style: const TextStyle(fontFamily: 'Readexpro')),
                Text('الإجمالي: ${totalPrice.toStringAsFixed(0)} ريال يمني', style: const TextStyle(fontFamily: 'Readexpro')),
                const SizedBox(height: 12),
                const Text('تفاصيل الطلبات:', style: TextStyle(fontFamily: 'Readexpro', fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                FutureBuilder<QuerySnapshot>(
                  future: clientData.reference.collection('orders').get(),
                  builder: (context, orderSnapshot) {
                    if (orderSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (orderSnapshot.hasError) {
                      return const Text('حدث خطأ أثناء تحميل تفاصيل الطلبات', style: TextStyle(fontFamily: 'Readexpro'));
                    }

                    final orders = orderSnapshot.data!.docs;

                    if (orders.isEmpty) {
                      return const Text('لا توجد تفاصيل للطلبات', style: TextStyle(fontFamily: 'Readexpro'));
                    }

                    return Column(
                      children: orders.map((order) {
                        final product = order['product'] as Map<String, dynamic>;
                        final productName = product['name'] ?? 'منتج';
                        final price = (product['price_yer'] ?? 0).toDouble();
                        final quantity = order['quantity'] ?? 1;
                        final total = order['price_yer_total'] ?? price * quantity;
                        final imageBase64 = product['image'] ?? '';

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: imageBase64.isNotEmpty
                              ? Image.memory(
                                  base64Decode(imageBase64),
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                )
                              : const Icon(Icons.image_not_supported),
                          title: Text(productName, style: const TextStyle(fontFamily: 'Readexpro')),
                          subtitle: Text(
                            'الكمية: $quantity\nالسعر الإجمالي: ${total.toStringAsFixed(0)} ريال',
                            style: const TextStyle(fontFamily: 'Readexpro'),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('إغلاق', style: TextStyle(fontFamily: 'Readexpro')),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // شريط التصفية حسب المتجر
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: allStores.length,
              itemBuilder: (context, index) {
                final store = allStores[index];
                final isSelected = store == selectedStore;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ChoiceChip(backgroundColor: lightcolor,
                    label: Text(store, style: const TextStyle(fontFamily: 'Readexpro',fontSize: 15,color: Colors.black)),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() {
                        selectedStore = store;
                      });
                    },
                  ),
                );
              },
            ),
          ),

          // شريط البحث
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                labelStyle: TextStyle(fontSize: 15,fontFamily: 'Readexpro'),
                labelText: 'ابحث عن اسم العميل',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value.trim();
                });
              },
            ),
          ),

          const SizedBox(height: 8),

          // قائمة الطلبات
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('order_clients')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('حدث خطأ أثناء تحميل البيانات'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allOrders = snapshot.data!.docs;

                // تطبيق الفلترة والبحث
                final filteredOrders = allOrders.where((doc) {
                  final name = (doc['client_name'] ?? '').toString();
                  final store = (doc['store_name'] ?? '').toString();
                  final matchesStore = selectedStore == 'الكل' || store == selectedStore;
                  final matchesSearch = name.contains(searchQuery);
                  return matchesStore && matchesSearch;
                }).toList();

                if (filteredOrders.isEmpty) {
                  return const Center(child: Text('لا توجد طلبات تطابق البحث'));
                }

                return ListView.builder(
                  itemCount: filteredOrders.length,
                  itemBuilder: (context, index) {
                    final clientData = filteredOrders[index];
                    final clientName = clientData['client_name'] ?? '';
                    final storeName = clientData['store_name'] ?? '';

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: ListTile(
                        title: Text(
                          '$clientName - $storeName',
                          style: const TextStyle(fontFamily: 'Readexpro', fontWeight: FontWeight.bold,fontSize: 20),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () => _showOrderDetailsDialog(clientData),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
