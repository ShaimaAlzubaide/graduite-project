import 'package:agent_app/pages/cartdetailes.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'add_cart_page.dart';

class CartsPage extends StatefulWidget {
  @override
  State<CartsPage> createState() => _CartsPageState();
}

class _CartsPageState extends State<CartsPage> {
  final User? currentUser = FirebaseAuth.instance.currentUser;
  List<String> agentStores = [];
  String filter = 'الكل';

  @override
  void initState() {
    super.initState();
    fetchAgentStores();
  }

  Future<void> fetchAgentStores() async {
    if (currentUser == null) return;
    final doc = await FirebaseFirestore.instance.collection('agents').doc(currentUser!.uid).get();
    if (doc.exists) {
      final data = doc.data();
      if (data != null && data['stores'] is List) {
        setState(() {
          agentStores = List<String>.from(data['stores']);
        });
      }
    }
  }

  Color getColorFromStore(String storeName) {
    final index = agentStores.indexOf(storeName);
    final colors = [
      Colors.blue.shade100,
      Colors.green.shade100,
      Colors.orange.shade100,
      Colors.purple.shade100,
      Colors.yellow.shade100,
    ];
    return index >= 0 && index < colors.length ? colors[index] : Colors.grey.shade300;
  }

  bool isCartCompleted(Timestamp uploadTime) {
    return uploadTime.toDate().isBefore(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return Scaffold(
        body: Center(child: Text('الرجاء تسجيل الدخول')),
      );
    }

    return Scaffold(
     appBar: AppBar(
  backgroundColor: Colors.white,
  elevation: 0,
  automaticallyImplyLeading: false, // إخفاء سهم العودة
  titleSpacing: 0,
  title: Row(
    children: [
      Tooltip(
        message: 'إضافة سلة',
        child: Container(
          margin: EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            color: Colors.blue[700],
            borderRadius: BorderRadius.circular(100),
          ),
          child: IconButton(
            icon: Icon(Icons.add_shopping_cart, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddCartPage(agentId: currentUser!.uid),
                ),
              );
            },
          ),
        ),
      ),
      SizedBox(width: 50,),
      PopupMenuButton<String>(
        onSelected: (val) => setState(() => filter = val),
        itemBuilder: (context) => [
          PopupMenuItem(value: 'الكل', child: Text('الكل',style: TextStyle(fontFamily: 'Readexpro',fontSize: 15),)),
          PopupMenuItem(value: 'مكتمل', child: Text('مكتمل',style: TextStyle(fontFamily: 'Readexpro',fontSize: 15))),
          PopupMenuItem(value: 'غير مكتمل', child: Text('غير مكتمل',style: TextStyle(fontFamily: 'Readexpro',fontSize: 15))),
        ],
        child: Row(
          children: [
            Icon(Icons.filter_list, color: Colors.black),
            SizedBox(width: 8),
            Text(filter, style: TextStyle(color: Colors.black)),
          ],
        ),
      ),
      Spacer(),
    ],
  ),
),

      body: agentStores.isEmpty
          ? Center(child: CircularProgressIndicator())
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('carts')
                  .where('agent_id', isEqualTo: currentUser!.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                final allCarts = snapshot.data!.docs;

                final filteredCarts = allCarts.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final uploadTime = data['upload_datetime'] as Timestamp;

                  if (filter == 'الكل') return true;
                  if (filter == 'مكتمل') return isCartCompleted(uploadTime);
                  if (filter == 'غير مكتمل') return !isCartCompleted(uploadTime);
                  return true;
                }).toList();

                return ListView.builder(
                  padding: EdgeInsets.only(bottom: 80),
                  itemCount: filteredCarts.length,
                  itemBuilder: (context, index) {
                    final cart = filteredCarts[index].data() as Map<String, dynamic>;
                    final docId = filteredCarts[index].id;
                    final storeName = cart['store_name'];
                    final uploadDate = DateFormat('yyyy/MM/dd – HH:mm').format(cart['upload_datetime'].toDate());

                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CartDetailsPage(cartId: docId),
                          ),
                        );
                      },
                      child: Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        color: getColorFromStore(storeName),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('المتجر: $storeName', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold,fontFamily:'Readexpro' )),
                              SizedBox(height: 8),
                              Text('تاريخ الرفع: $uploadDate', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500,fontFamily:'Readexpro')),
                              Text('عدد العملاء: ${cart['client_count']}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500,fontFamily:'Readexpro')),
                            ],
                          ),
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




//تعديل:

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
        'cart_number': int.tryParse(cartNumberController.text) ?? 0,  // تخزينها كـ int
        'store_name': storeNameController.text,
        'delivery_datetime': deliveryDateTime ?? FieldValue.serverTimestamp(),
      });
      Navigator.pop(context); // العودة بعد الحفظ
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
      appBar: AppBar(title: Text('تعديل السلة')),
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
                      validator: (value) =>
                          value == null || value.isEmpty ? 'هذا الحقل مطلوب' : null,
                    ),
                    TextFormField(
                      controller: storeNameController,
                      decoration: InputDecoration(labelText: 'اسم المتجر'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'هذا الحقل مطلوب' : null,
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
                      icon: Icon(Icons.save),
                      label: Text('حفظ التعديلات'),
                      onPressed: updateCart,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}