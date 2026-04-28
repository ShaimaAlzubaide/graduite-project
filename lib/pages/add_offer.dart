import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddOfferPage extends StatefulWidget {
  final String agentId;
  final bool isEdit;
  final DocumentSnapshot? offerData;

  const AddOfferPage({
    required this.agentId,
    this.isEdit = false,
    this.offerData,
    Key? key,
  }) : super(key: key);

  @override
  State<AddOfferPage> createState() => _AddOfferPageState();
}

class _AddOfferPageState extends State<AddOfferPage> {
  final _formKey = GlobalKey<FormState>();

  File? imageFile;
  String? base64Image;

  String? type;
  String? store;
  double? price;
  double? discountPercent;
  int? availableQty;
  int? remainingQty;

  List<String> agentStores = [];

  @override
  void initState() {
    super.initState();
    fetchStoresFromAgentDoc();
    if (widget.isEdit) fillFormFromOffer();
  }

  void fillFormFromOffer() {
    final data = widget.offerData!.data() as Map<String, dynamic>;
    type = data['type'];
    store = data['store'];
    price = (data['price'] as num).toDouble();
    discountPercent = (data['discount_percent'] as num).toDouble();
    availableQty = data['available_qty'];
    remainingQty = data['remaining_qty'];
    base64Image = data['image'];
  }

  Future<void> fetchStoresFromAgentDoc() async {
    final doc = await FirebaseFirestore.instance
        .collection('agents')
        .doc(widget.agentId)
        .get();

    if (doc.exists) {
      final data = doc.data()!;
      if (data['stores'] != null && data['stores'] is List) {
        setState(() {
          agentStores = List<String>.from(data['stores']);
        });
      }
    }
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        imageFile = File(picked.path);
      });
    }
  }

  Future<void> saveOffer() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    String finalImage = base64Image ?? "";
    if (imageFile != null) {
      final bytes = await imageFile!.readAsBytes();
      finalImage = base64Encode(bytes);
    }

    final data = {
      'agent_id': widget.agentId,
      'image': finalImage,
      'type': type,
      'store': store,
      'price': price,
      'discount_percent': discountPercent,
      'available_qty': availableQty,
      'remaining_qty': remainingQty,
      'timestamp': FieldValue.serverTimestamp(),
    };

    final offersRef = FirebaseFirestore.instance.collection('aggentoffers');

    if (widget.isEdit && widget.offerData != null) {
      await offersRef.doc(widget.offerData!.id).update(data);
    } else {
      await offersRef.add(data);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.isEdit;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'تعديل التخفيض' : 'إضافة تخفيض',style: TextStyle(color: Colors.white),),backgroundColor: Colors.blue[700],),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              GestureDetector(
                onTap: pickImage,
                child: Container(
                  height: 160,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    color: Colors.grey[200],
                  ),
                  child: imageFile != null
                      ? Image.file(imageFile!, fit: BoxFit.cover)
                      : (base64Image != null
                          ? Image.memory(base64Decode(base64Image!), fit: BoxFit.cover)
                          : const Center(child: Text('اضغط لإضافة صورة'))),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'نوع التخفيض'),
                value: type,
                items: ['ملابس', 'إلكترونيات', 'أحذية', 'أخرى']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) => setState(() => type = val),
                validator: (val) => val == null ? 'اختر نوع التخفيض' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'المتجر'),
                value: store,
                items: agentStores
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (val) => setState(() => store = val),
                validator: (val) => val == null ? 'اختر المتجر' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: price?.toString(),
                decoration: const InputDecoration(labelText: 'السعر'),
                keyboardType: TextInputType.number,
                onChanged: (val) => price = double.tryParse(val),
                validator: (val) => val!.isEmpty ? 'أدخل السعر' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: discountPercent?.toString(),
                decoration: const InputDecoration(labelText: 'نسبة الخصم (%)'),
                keyboardType: TextInputType.number,
                onChanged: (val) => discountPercent = double.tryParse(val),
                validator: (val) => val!.isEmpty ? 'أدخل نسبة الخصم' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: availableQty?.toString(),
                decoration: const InputDecoration(labelText: 'العدد المتاح'),
                keyboardType: TextInputType.number,
                onSaved: (val) => availableQty = int.tryParse(val!),
                validator: (val) => val!.isEmpty ? 'أدخل العدد المتاح' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: remainingQty?.toString(),
                decoration: const InputDecoration(labelText: 'العدد المتبقي'),
                keyboardType: TextInputType.number,
                onSaved: (val) => remainingQty = int.tryParse(val!),
                validator: (val) => val!.isEmpty ? 'أدخل العدد المتبقي' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
                onPressed: saveOffer,
                icon: Icon(isEditing ? Icons.save : Icons.add),
                label: Text(isEditing ? 'حفظ التعديلات' : 'إضافة التخفيض',style: TextStyle(color: Colors.white,fontFamily: 'Fustat',fontWeight: FontWeight.bold,fontSize: 20,),),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
