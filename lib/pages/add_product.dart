import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:http/http.dart' as http;

class AddProductPage extends StatefulWidget {
  final Map<String, dynamic>? previousData;
  const AddProductPage({this.previousData});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final ImagePicker _picker = ImagePicker();
  File? imageFile;
  String? base64Image;
  double priceUSD = 0;
  double priceSR = 0;
  double priceYER = 0;

  double srRate = 0;
  double yerRate = 0;

  String selectedType = 'ملابس';
  String selectedStore = '';
  String productDescription = '';

  List<String> productTypes = [
    'ملابس', 'أدوات منزلية', 'أجهزة إلكترونية', 'مستحضرات تجميل', 'أحذية', 'إكسسوارات'
  ];
  List<String> stores = [];

  @override
  void initState() {
    super.initState();
    loadStores();
    fetchExchangeRates();
    if (widget.previousData != null) {
      selectedType = widget.previousData!['selectedType'] ?? selectedType;
      selectedStore = widget.previousData!['selectedStore'] ?? selectedStore;
    }
  }

  Future<void> fetchExchangeRates() async {
    final response = await http.get(Uri.parse('https://api.exchangerate.host/live?access_key=099c61b5876276f50c8e6a715de8f723'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success']) {
        setState(() {
          srRate = data['quotes']['USDSAR'] ?? 3.75;
          yerRate = data['quotes']['USDYER'] ?? 250;
        });
      }
    }
  }

  Future<void> loadStores() async {
    final user = FirebaseAuth.instance.currentUser;
    final doc = await FirebaseFirestore.instance.collection('agents').doc(user!.uid).get();
    if (doc.exists && doc.data()?['stores'] != null) {
      setState(() {
        stores = List<String>.from(doc.data()!['stores']);
      });
    }
  }

  Future<void> pickImageAndExtractPrice() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      imageFile = File(pickedFile.path);
      base64Image = base64Encode(await imageFile!.readAsBytes());

      final inputImage = InputImage.fromFile(imageFile!);
      final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      textRecognizer.close();

      final text = recognizedText.text;
      final dollarRegex = RegExp(r"\d+(\.\d+)?");
      final match = dollarRegex.firstMatch(text);
      if (match != null) {
        priceUSD = double.parse(match.group(0)!);
        priceSR = priceUSD * srRate;
        priceYER = priceUSD * yerRate;
        setState(() {});
      }
    }
  }

  Future<void> saveProduct() async {
    final user = FirebaseAuth.instance.currentUser;

    final product = {
      'type': selectedType,
      'store': selectedStore,
      'agent_id': user?.uid,
      'created_at': Timestamp.now(),
      'description': productDescription,
      'image': base64Image,
      'price_usd': priceUSD,
      'price_sar': priceSR,
      'price_yer': priceYER,
    };

    await FirebaseFirestore.instance.collection('products').add(product);

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم حفظ المنتج بنجاح')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('إضافة منتج جديد',style: TextStyle(color: Colors.white),),backgroundColor: Colors.blue[700],),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              onTap: pickImageAndExtractPrice,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  image: imageFile != null
                      ? DecorationImage(image: FileImage(imageFile!), fit: BoxFit.cover)
                      : null,
                ),
                child: imageFile == null
                    ? Center(child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('اضغط لاختيار صورة المنتج',style: TextStyle( fontFamily:'Readexpro',fontSize: 10)),
                          Icon(Icons.camera_enhance_outlined)
                        ],
                      ),
                    ))
                    : null,
              ),
            ),
            SizedBox(height: 16),
            Text('السعر بالدولار: \$${priceUSD.toStringAsFixed(2)}',style: TextStyle( fontFamily:'Readexpro',fontSize: 15),),
            Text('السعر بالريال السعودي: ${priceSR.toStringAsFixed(2)} ر.س',style: TextStyle( fontFamily:'Readexpro',fontSize: 15)),
            Text('السعر بالريال اليمني: ${priceYER.toStringAsFixed(2)} ريال يمني',style: TextStyle( fontFamily:'Readexpro',fontSize: 15)),
            SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedType,
              items: productTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
              onChanged: (value) => setState(() => selectedType = value!),
              decoration: InputDecoration(labelText: 'نوع المنتج'), 
            ),
            SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedStore.isEmpty ? null : selectedStore,
              items: stores.map((store) => DropdownMenuItem(value: store, child: Text(store))).toList(),
              onChanged: (value) => setState(() => selectedStore = value!),
              decoration: InputDecoration(labelText: 'اسم المتجر'),
            ),
            SizedBox(height: 8),
            TextField(
              decoration: InputDecoration(labelText: 'وصف المنتج'),
              onChanged: (val) {
                productDescription = val;
              },
            ),
            SizedBox(height: 16),
            ElevatedButton( 
              onPressed: saveProduct,
              child: Text('حفظ المنتج',style: TextStyle(color: Colors.white,fontFamily: 'Readexpro'),),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700])
            ),
          ],
        ),
      ),
    );
  }
}
