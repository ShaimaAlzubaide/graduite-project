import 'dart:convert';
import 'dart:io';
import 'package:agent_app/pages/welcome_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class CompleteProfilePage extends StatefulWidget {
  final String fullName;
  final String email;
  final String password;

  const CompleteProfilePage({
    super.key,
    required this.fullName,
    required this.email,
    required this.password,
  });

  @override
  State<CompleteProfilePage> createState() => _CompleteProfilePageState();
}

class _CompleteProfilePageState extends State<CompleteProfilePage> {
  File? imageFile;
  String? base64Image;

  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final governorateController = TextEditingController();
  final districtController = TextEditingController();
  final neighborhoodController = TextEditingController();
  final accountNumberController = TextEditingController();
  final customStoreController = TextEditingController();

  String gender = 'ذكر';
  String selectedCompany = 'العمقي';
  bool showCustomStoreField = false;
  List<String> selectedStores = [];

  final storesList = [
    'شيك بوينت', 'بوك تايم', 'نون', 'اكسترا', 'شي ان', 'امازون', 'متجري الخاص'
  ];

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        imageFile = File(picked.path);
      });
      base64Image = base64Encode(await picked.readAsBytes());
    }
  }

Future<void> saveProfile() async {
  final publicName = nameController.text.trim();
  final description = descriptionController.text.trim();
  final address = {
    'المحافظة': governorateController.text.trim(),
    'المديرية': districtController.text.trim(),
    'الحي': neighborhoodController.text.trim(),
  };

  if (publicName.isEmpty || selectedStores.isEmpty || address.values.any((e) => e.isEmpty)) {
    if (!mounted) return; 
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("يرجى ملء الاسم العام، العنوان، واختيار متجر واحد على الأقل")),
    );
    return;
  }

  try {
    final userCredential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: widget.email, password: widget.password);

    if (!mounted) return; 

    final uid = userCredential.user!.uid;

    await FirebaseFirestore.instance.collection('agents').doc(uid).set({
      'uid': uid,
      'full_name': widget.fullName,
      'email': widget.email,
      'image': base64Image ?? '',
      'public_name': publicName,
      'description': description,
      'gender': gender,
      'stores': selectedStores,
      'custom_store': selectedStores.contains('متجري الخاص')
          ? customStoreController.text.trim()
          : null,
      'address': address,
      'remittance_account': accountNumberController.text.trim(),
      'remittance_company': selectedCompany,
      'created_at': FieldValue.serverTimestamp(),
    });

    if (!mounted) return; // 

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("تم حفظ الملف الشخصي بنجاح")),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => WelcomePage(
          publicName: publicName,
          base64Image: base64Image,
        ),
      ),
    );
  } catch (e) {
    if (!mounted) return;  

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("حدث خطأ أثناء الحفظ: $e")),
    );
  }
}


  Widget buildTextField(String hint, TextEditingController controller, Color fillColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: TextField(
        controller: controller,
        textAlign: TextAlign.right,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontFamily: 'Amiri'),
          filled: true,
          fillColor: fillColor,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lightBlue = const Color(0xFFE6F2FA);

    return Scaffold(
      backgroundColor: Colors.blue[700],
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.grey[300],
                        backgroundImage: imageFile != null ? FileImage(imageFile!) : null,
                      ),
                      Positioned(
                        child: InkWell(
                          onTap: pickImage,
                          child: const CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.blue,
                            child: Icon(Icons.add, color: Colors.white, size: 20),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  buildTextField('الاسم العام', nameController, lightBlue),
                  buildTextField('الوصف', descriptionController, lightBlue),
                  const SizedBox(height: 10),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: DropdownButtonFormField<String>(
                      value: gender,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: lightBlue,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      ),
                      items: ['ذكر', 'أنثى', 'أفضل عدم الإجابة']
                          .map((g) => DropdownMenuItem(value: g, child: Text(g, style: const TextStyle(fontFamily: 'Amiri'))))
                          .toList(),
                      onChanged: (val) => setState(() => gender = val!),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Align(alignment: Alignment.centerRight, child: Text(':المتاجر', style: TextStyle(fontFamily: 'Amiri'))),
                  ...storesList.map((store) {
                    return Container(
                      color: lightBlue,
                      child: CheckboxListTile(
                        title: Text(store, textAlign: TextAlign.right, style: const TextStyle(fontFamily: 'Amiri')),
                        value: selectedStores.contains(store),
                        onChanged: (val) {
                          setState(() {
                            val == true ? selectedStores.add(store) : selectedStores.remove(store);
                            showCustomStoreField = selectedStores.contains('متجري الخاص');
                          });
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                    );
                  }),
                  if (showCustomStoreField) buildTextField('اسم المتجر الخاص', customStoreController, lightBlue),
                  buildTextField('المحافظة', governorateController, lightBlue),
                  buildTextField('المديرية', districtController, lightBlue),
                  buildTextField('الحي', neighborhoodController, lightBlue),
                  buildTextField('رقم حساب الصرافة', accountNumberController, lightBlue),
                  const SizedBox(height: 10),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: DropdownButtonFormField<String>(
                      value: selectedCompany,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: lightBlue,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      ),
                      items: ['العمقي', 'القطيبي', 'الكريمي']
                          .map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontFamily: 'Amiri'))))
                          .toList(),
                      onChanged: (val) => setState(() => selectedCompany = val!),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[800],
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('حفظ', style: TextStyle(fontFamily: 'Amiri', color: Colors.white)),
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
