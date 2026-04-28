import 'dart:convert';
import 'dart:io';
import 'package:agent_app/pages/add_offer.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';


class OffersPage extends StatelessWidget {
  final String agentId;

  const OffersPage({super.key, required this.agentId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('aggentoffers')
            .where('agent_id', isEqualTo: agentId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('حدث خطأ'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final offers = snapshot.data!.docs;

          return GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 0.8,
            ),
            itemCount: offers.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddOfferPage(agentId: agentId),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.blue[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Icon(Icons.add, size: 50, color: Colors.blue),
                    ),
                  ),
                );
              }

              final offer = offers[index - 1];
              final imageBytes = base64Decode(offer['image']);
              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                        child: Image.memory(imageBytes, width: double.infinity, fit: BoxFit.cover),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          Text('النوع: ${offer['type']}'),
                          Text('المتجر: ${offer['store']}'),
                          Text('السعر: ${offer['price']}'),
                          Text('نسبة الخصم: ${offer['discount_percent']}%'),
                          Text('متوفر: ${offer['available_qty']}'),
                          Text('المتبقي: ${offer['remaining_qty']}'),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.orange),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => EditOfferPage(
                                        offerId: offer.id,
                                        offerData: offer.data() as Map<String, dynamic>,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  FirebaseFirestore.instance
                                      .collection('aggentoffers')
                                      .doc(offer.id)
                                      .delete();
                                },
                              ),
                            ],
                          )
                        ],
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
}

//edit


class EditOfferPage extends StatefulWidget {
  final String offerId;
  final Map<String, dynamic> offerData;

  const EditOfferPage({super.key, required this.offerId, required this.offerData});

  @override
  State<EditOfferPage> createState() => _EditOfferPageState();
}

class _EditOfferPageState extends State<EditOfferPage> {
  late TextEditingController typeController;
  late TextEditingController storeController;
  late TextEditingController priceController;
  late TextEditingController discountController;
  late TextEditingController availableQtyController;
  late TextEditingController remainingQtyController;

  File? imageFile;
  String? base64Image;

  @override
  void initState() {
    super.initState();
    typeController = TextEditingController(text: widget.offerData['type']);
    storeController = TextEditingController(text: widget.offerData['store']);
    priceController = TextEditingController(text: widget.offerData['price'].toString());
    discountController = TextEditingController(text: widget.offerData['discount_percent'].toString());
    availableQtyController = TextEditingController(text: widget.offerData['available_qty'].toString());
    remainingQtyController = TextEditingController(text: widget.offerData['remaining_qty'].toString());
    base64Image = widget.offerData['image'];
  }

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        imageFile = File(picked.path);
      });
      base64Image = base64Encode(await picked.readAsBytes());
    }
  }

  Future<void> saveChanges() async {
    try {
      await FirebaseFirestore.instance
          .collection('aggentoffers')
          .doc(widget.offerId)
          .update({
        'type': typeController.text.trim(),
        'store': storeController.text.trim(),
        'price': priceController.text.trim(),
        'discount_percent': discountController.text.trim(),
        'available_qty': availableQtyController.text.trim(),
        'remaining_qty': remainingQtyController.text.trim(),
        'image': base64Image ?? '',
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تحديث العرض بنجاح')),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في التحديث: $e')),
      );
    }
  }

  Widget buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageWidget = base64Image != null
        ? Image.memory(base64Decode(base64Image!), height: 150, fit: BoxFit.cover)
        : const Placeholder(fallbackHeight: 150);

    return Scaffold(
      appBar: AppBar(title: const Text('تعديل العرض')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            imageWidget,
            TextButton.icon(
              onPressed: pickImage,
              icon: const Icon(Icons.image),
              label: const Text('تغيير الصورة'),
            ),
            buildTextField('النوع', typeController),
            buildTextField('المتجر', storeController),
            buildTextField('السعر', priceController),
            buildTextField('نسبة الخصم', discountController),
            buildTextField('الكمية المتوفرة', availableQtyController),
            buildTextField('الكمية المتبقية', remainingQtyController),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveChanges,
              child: const Text('حفظ التعديلات'),
            ),
          ],
        ),
      ),
    );
  }
}