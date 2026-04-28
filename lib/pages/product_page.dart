// my_stores_page.dart
import 'dart:convert';
import 'package:agent_app/constants.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_product.dart';


class MyStoresPage extends StatefulWidget {
  @override
  _MyStoresPageState createState() => _MyStoresPageState();
}

class _MyStoresPageState extends State<MyStoresPage> {
  List<String> storeCategories = ['الكل'];
  String selectedCategory = 'الكل';
  List<DocumentSnapshot> products = [];
  User? currentUser;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkAuthentication();
  }

  void _checkAuthentication() async {
    currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      await loadStoreCategories();
      await loadProducts();
    }
  }

  Future<void> loadStoreCategories() async {
    final doc = await FirebaseFirestore.instance.collection('agents').doc(currentUser!.uid).get();
    if (doc.exists && doc.data()?['stores'] != null) {
      setState(() {
        storeCategories.addAll(List<String>.from(doc.data()!['stores']));
      });
    }
  }

  Future<void> loadProducts() async {
    setState(() => isLoading = true);
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('products')
        .where('agent_id', isEqualTo: currentUser!.uid)
        .get();

    setState(() {
      products = snapshot.docs;
      isLoading = false;
    });
  }

  List<DocumentSnapshot> get filteredProducts {
    if (selectedCategory == 'الكل') return products;
    return products.where((doc) => doc['store'] == selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.all(8),
            child: Row(
              children: storeCategories.map((store) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ChoiceChip(
                    backgroundColor: lightcolor,
                    label: Text(store,style: TextStyle(fontFamily: 'Readexpro',fontSize: 15,color: Colors.black),),
                    selected: selectedCategory == store,
                    onSelected: (_) {
                      setState(() {
                        selectedCategory = store;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : GridView.builder(
                    padding: EdgeInsets.all(8),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: filteredProducts.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => AddProductPage()))
                                .then((_) => loadProducts());
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add, size: 80, color: Colors.blue),
                                SizedBox(height: 8),
                                Text('إضافة منتج',style:TextStyle(fontSize: 15,fontFamily: 'Readexpro'),),
                              ],
                            ),
                          ),
                        );
                      }

                      final product = filteredProducts[index - 1];
                      final imageBytes = base64Decode(product['image']);
                      final priceYER = product['price_yer'].toDouble();

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailsPage(product: product),
                            ),
                          ).then((_) => loadProducts());
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                                  child: Image.memory(imageBytes, fit: BoxFit.cover),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  '$priceYER  ريال يمني',
                                  style: TextStyle(fontWeight: FontWeight.bold,fontSize: 15,fontFamily: 'Readexpro'),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
// detailes

class ProductDetailsPage extends StatelessWidget {
  final DocumentSnapshot product;

  const ProductDetailsPage({required this.product});

  @override
  Widget build(BuildContext context) {
    final imageBytes = base64Decode(product['image']);
    final priceYER = product['price_yer'];

    return Scaffold(
      appBar: AppBar(title: Text('تفاصيل المنتج',style: TextStyle(color: Colors.white,fontFamily: 'Fustat',fontSize: 20,fontWeight: FontWeight.bold),),backgroundColor: Colors.blue[700],),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Image.memory(imageBytes, height: 200),
            SizedBox(height: 16),
            Text('السعر: $priceYER ﷼ يمني', style: TextStyle(fontSize: 20)),
            SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: Icon(Icons.delete,color: Colors.red,),
                  label: Text('حذف',style: TextStyle(fontSize: 25 ,fontFamily: 'Amiri',color: Colors.white),),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
                  onPressed: () async {
                    await FirebaseFirestore.instance.collection('products').doc(product.id).delete();
                    Navigator.pop(context); // العودة بعد الحذف
                  },
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
                  icon: Icon(Icons.edit,color: Colors.white,),
                  label: Text('تعديل',style: TextStyle(fontSize: 25 ,fontFamily: 'Amiri',color: Colors.white)),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditProductPage(product: product),
                      ),
                    );
                  },
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

// edit_product

class EditProductPage extends StatefulWidget {
  final DocumentSnapshot product;
  const EditProductPage({required this.product});

  @override
  _EditProductPageState createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  late TextEditingController storeController;
  late TextEditingController typeController;
  late TextEditingController priceYERController;

  @override
  void initState() {
    super.initState();
    storeController = TextEditingController(text: widget.product['store']);
    typeController = TextEditingController(text: widget.product['type']);
    priceYERController = TextEditingController(text: widget.product['price_yer'].toString());
  }

  @override
  void dispose() {
    storeController.dispose();
    typeController.dispose();
    priceYERController.dispose();
    super.dispose();
  }

  Future<void> updateProduct() async {
    await FirebaseFirestore.instance.collection('products').doc(widget.product.id).update({
      'store': storeController.text,
      'type': typeController.text,
      'price_yer': double.tryParse(priceYERController.text) ?? 0,
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم تحديث المنتج')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('تعديل المنتج')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: storeController, decoration: InputDecoration(labelText: 'المتجر')),
            TextField(controller: typeController, decoration: InputDecoration(labelText: 'النوع')),
            TextField(
              controller: priceYERController,
              decoration: InputDecoration(labelText: 'السعر بالريال'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: updateProduct,
              child: Text('حفظ التعديلات'),
            ),
          ],
        ),
      ),
    );
  }
}

