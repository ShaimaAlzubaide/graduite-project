import 'package:agent_app/pages/reports.dart';
import 'package:agent_app/pages/selected_client.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CartDetailsPage extends StatefulWidget {
  final String cartId;

  const CartDetailsPage({required this.cartId});

  @override
  State<CartDetailsPage> createState() => _CartDetailsPageState();
}

class _CartDetailsPageState extends State<CartDetailsPage> {
  int _selectedIndex = 0;
  Map<String, dynamic>? cartData;
  String? agentId;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    await loadUserData();
    await fetchCartData();
    setState(() {
      isLoading = false;
    });
  }

  Future<void> loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('agents').doc(user.uid).get();
      if (doc.exists) {
        setState(() {
          agentId = user.uid;
        });
      }
    }
  }

  Future<void> fetchCartData() async {
    final doc = await FirebaseFirestore.instance.collection('carts').doc(widget.cartId).get();
    if (doc.exists) {
      setState(() {
        cartData = doc.data();
      });
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget buildCartInfoTab() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Center(
        child: Container(
          height: 500,
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 154, 223, 255),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(style: BorderStyle.solid, width: 1, color: Colors.black),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 50),
              Text('المتجر: ${cartData!['store_name']}', style: TextStyle(fontSize: 28)),
              Text('تاريخ التسليم: ${DateFormat('yyyy/MM/dd – HH:mm').format(cartData!['delivery_datetime'].toDate())}', style: TextStyle(fontSize: 28)),
              Text('تاريخ الرفع: ${DateFormat('yyyy/MM/dd – HH:mm').format(cartData!['upload_datetime'].toDate())}', style: TextStyle(fontSize: 28)),
              Text('عدد العملاء: ${cartData!['client_count']}', style: TextStyle(fontSize: 28)),
              Text('رقم السلة: ${cartData!['cart_number']}', style: TextStyle(fontSize: 28)),
              const SizedBox(height: 50),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      iconColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditCartPage(cartId: widget.cartId),
                        ),
                      ).then((_) => fetchCartData());
                    },
                    icon: Icon(Icons.edit),
                    label: Text('تعديل', style: TextStyle(color: Colors.white, fontFamily: 'Amiri', fontSize: 20)),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await FirebaseFirestore.instance.collection('carts').doc(widget.cartId).delete();
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.delete),
                    label: Text('حذف', style: TextStyle(color: Colors.white, fontFamily: 'Amiri', fontSize: 20)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      iconColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading || cartData == null || agentId == null) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final tabs = [
      buildCartInfoTab(),
      CartReportPage(cartId: widget.cartId),
      SelectClientsFromCartsPage(agentId: agentId!),
    ];

    return Scaffold(
      body: tabs[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.blue[700],
        selectedItemColor: Colors.black,
        unselectedFontSize: 20,
        selectedFontSize: 25,
        unselectedItemColor: Colors.white,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.info), label: 'المعلومات'),
          BottomNavigationBarItem(icon: Icon(Icons.picture_as_pdf), label: 'تقرير السلة'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'العملاء'),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}

class EditCartPage extends StatefulWidget {
  final String cartId;

  const EditCartPage({required this.cartId});

  @override
  State<EditCartPage> createState() => _EditCartPageState();
}

class _EditCartPageState extends State<EditCartPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController cartNumberController = TextEditingController();
  final TextEditingController storeNameController = TextEditingController();
  DateTime? deliveryDateTime;

  @override
  void initState() {
    super.initState();
    fetchCartData();
  }

  Future<void> fetchCartData() async {
    final doc = await FirebaseFirestore.instance.collection('carts').doc(widget.cartId).get();
    if (doc.exists) {
      final data = doc.data();
      if (data != null) {
        cartNumberController.text = (data['cart_number'] ?? '').toString();
        storeNameController.text = (data['store_name'] ?? '').toString();
        deliveryDateTime = data['delivery_datetime'] != null
            ? (data['delivery_datetime'] as Timestamp).toDate()
            : null;
        setState(() {});
      }
    }
  }

  Future<void> updateCart() async {
    if (_formKey.currentState!.validate()) {
      await FirebaseFirestore.instance.collection('carts').doc(widget.cartId).update({
        'cart_number': int.tryParse(cartNumberController.text) ?? 0,
        'store_name': storeNameController.text,
        'delivery_datetime': deliveryDateTime ?? FieldValue.serverTimestamp(),
      });
      Navigator.pop(context);
    }
  }

  Future<void> pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: deliveryDateTime ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(deliveryDateTime ?? DateTime.now()),
      );
      if (pickedTime != null) {
        setState(() {
          deliveryDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('تعديل السلة', style: TextStyle(fontSize: 20, fontFamily: 'Fustat', color: Colors.white)), backgroundColor: Colors.blue[700]),
      body: cartNumberController.text.isEmpty
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: cartNumberController,
                      decoration: InputDecoration(labelText: 'رقم السلة'),
                      keyboardType: TextInputType.number,
                      validator: (value) => value == null || value.isEmpty ? 'هذا الحقل مطلوب' : null,
                    ),
                    TextFormField(
                      controller: storeNameController,
                      decoration: InputDecoration(labelText: 'اسم المتجر'),
                      validator: (value) => value == null || value.isEmpty ? 'هذا الحقل مطلوب' : null,
                    ),
                    SizedBox(height: 16),
                    ListTile(
                      title: Text(
                        deliveryDateTime == null
                            ? 'اختر تاريخ التسليم'
                            : DateFormat('yyyy/MM/dd – HH:mm').format(deliveryDateTime!),
                      ),
                      trailing: Icon(Icons.calendar_today),
                      onTap: pickDateTime,
                    ),
                    SizedBox(height: 24),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
                      icon: Icon(Icons.save, color: Colors.white),
                      label: Text('حفظ التعديلات', style: TextStyle(fontSize: 20, fontFamily: 'Fustat', fontWeight: FontWeight.w900, color: Colors.white)),
                      onPressed: updateCart,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}