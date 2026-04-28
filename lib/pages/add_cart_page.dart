import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'select_clients_page.dart';
import 'package:intl/intl.dart';

class AddCartPage extends StatefulWidget {
  final String agentId;
  const AddCartPage({required this.agentId});

  @override
  State<AddCartPage> createState() => _AddCartPageState();
}

class _AddCartPageState extends State<AddCartPage> {
  String? selectedStore;
  DateTime? deliveryDateTime;
  DateTime? uploadDateTime;
  int clientCount = 0;
  List<Map<String, dynamic>> selectedClients = [];

  Future<void> pickDateTime(Function(DateTime) onPicked) async {
    DateTime? date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      initialDate: DateTime.now(),
    );
    if (date != null) {
      TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (time != null) {
        onPicked(DateTime(date.year, date.month, date.day, time.hour, time.minute));
      }
    }
  }

  Future<void> saveCart() async {
    if (selectedStore == null ||
        deliveryDateTime == null ||
        uploadDateTime == null ||
        uploadDateTime!.isAfter(deliveryDateTime!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('يرجى التحقق من إدخال جميع البيانات بشكل صحيح')),
      );
      return;
    }

    final cartRef = FirebaseFirestore.instance.collection('carts').doc();
    await cartRef.set({
      'agent_id': widget.agentId,
      'store_name': selectedStore,
      'delivery_datetime': deliveryDateTime,
      'upload_datetime': uploadDateTime,
      'client_count': selectedClients.length,
      'cart_number': DateTime.now().millisecondsSinceEpoch,
    });

    for (var item in selectedClients) {
      final clientDoc = item['doc'] as DocumentSnapshot;
      final orders = item['orders'] as List;

      final clientRef = await cartRef.collection('clients').add(clientDoc.data() as Map<String, dynamic>);

      for (var order in orders) {
        await clientRef.collection('orders').add(order as Map<String, dynamic>);
      }
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: Text('إضافة سلة', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Card(
            color: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance.collection('agents').doc(widget.agentId).get(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                      final data = snapshot.data!.data() as Map<String, dynamic>;
                      final stores = List<String>.from(data['stores'] ?? []);
                      return DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: 'اسم المتجر',
                          border: OutlineInputBorder(),
                          labelStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        value: selectedStore,
                        items: stores.map((store) => DropdownMenuItem(
                          value: store,
                          child: Text(store, style: TextStyle(fontSize: 18)),
                        )).toList(),
                        onChanged: (val) => setState(() => selectedStore = val),
                      );
                    },
                  ),
                  SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: Icon(Icons.delivery_dining, color: Colors.white),
                    label: Text(
                      deliveryDateTime == null
                          ? 'اختر تاريخ ووقت التسليم'
                          : 'تسليم: ${DateFormat.yMd().add_Hm().format(deliveryDateTime!)}',
                      style: TextStyle(color: Colors.white, fontSize: 20, fontFamily: 'Amiri'),
                    ),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
                    onPressed: () => pickDateTime((dt) => setState(() => deliveryDateTime = dt)),
                  ),
                  SizedBox(height: 10),
                  ElevatedButton.icon(
                    icon: Icon(Icons.cloud_upload, color: Colors.white),
                    label: Text(
                      uploadDateTime == null
                          ? 'اختر تاريخ ووقت الرفع'
                          : 'رفع: ${DateFormat.yMd().add_Hm().format(uploadDateTime!)}',
                      style: TextStyle(color: Colors.white, fontSize: 20, fontFamily: 'Amiri'),
                    ),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
                    onPressed: () => pickDateTime((dt) => setState(() => uploadDateTime = dt)),
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.people, color: Colors.blue[800], size: 28),
                      SizedBox(width: 8),
                      Text(
                        'عدد العملاء المحددين: $clientCount',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.black),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  ElevatedButton.icon(
                    icon: Icon(Icons.person_search, color: Colors.white),
                    label: Text('اختيار العملاء', style: TextStyle(color: Colors.white, fontSize: 20, fontFamily: 'Amiri')),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[600]),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SelectClientsPage(agentId: widget.agentId),
                        ),
                      );
                      if (result != null) {
                        setState(() {
                          selectedClients = List<Map<String, dynamic>>.from(result);
                          clientCount = selectedClients.length;
                        });
                      }
                    },
                  ),
                  SizedBox(height: 24),
                  ElevatedButton.icon(
                    icon: Icon(Icons.add_box, color: Colors.white),
                    label: Text('إضافة إلى السلات', style: TextStyle(color: Colors.white, fontSize: 20, fontFamily: 'Amiri')),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[900]),
                    onPressed: saveCart,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
