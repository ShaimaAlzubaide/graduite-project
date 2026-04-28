import 'dart:convert';
import 'package:agent_app/pages/accontpage.dart';
import 'package:agent_app/pages/carts.dart';
import 'package:agent_app/pages/clients_page.dart';
import 'package:agent_app/pages/offers.dart';
import 'package:agent_app/pages/product_page.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class DashboardScreen extends StatefulWidget {
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;
  String? base64Image;
  Map<String, dynamic>? userData;
  String? agentId;

  final List<Map<String, dynamic>> bottomMenu = [
    {'image': 'assets/images/store.jpg', 'label': 'منتجاتي'},
    {'image': 'assets/images/client.jpg', 'label': 'العملاء'},
    {'image': 'assets/images/sla.png', 'label': 'السلات'},
    {'image': 'assets/images/vi.png', 'label': 'التخفيضات'},
   
  ];

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('agents').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          base64Image = data['image'];
          userData = data;
          agentId = user.uid;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.blue[700],
          elevation: 0,
          toolbarHeight: 80,
          actions: [
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 8),
              child: GestureDetector(
                onTap: () {
                  if (userData != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AgentProfilePage(),
                      ),
                    );
                  }
                },
                child: CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.white,
                  child: base64Image != null
                      ? ClipOval(
                          child: Image.memory(
                            base64Decode(base64Image!),
                            width: 45,
                            height: 45,
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Icon(Icons.person, size: 30, color: Colors.grey),
                ),
              ),
            ),
          ],
        ),
        body: agentId == null
            ? Center(child: CircularProgressIndicator())
            : _getPage(selectedIndex),
        bottomNavigationBar: Container(
          color: Colors.blue[700],
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(bottomMenu.length, (index) {
              final item = bottomMenu[index];
              final isSelected = selectedIndex == index;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedIndex = index;
                  });
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(color: Colors.black, width: 2)
                            : null,
                      ),
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white,
                        child: ClipOval(
                          child: Image.asset(
                            item['image'],
                            width: 30,
                            height: 30,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item['label'],
                      style: TextStyle(
                        color: isSelected ? Colors.black : Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        fontFamily:  'Readexpro'
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _getPage(int index) {
    switch (index) {
      case 0:
        return MyStoresPage();
      case 1:
        return OrderClientsPage(); 
      case 2:
        return CartsPage();
      case 3:
        return OffersPage(agentId: agentId!);
     
      default:
        return const Center(child: Text('غير معروف'));
    }
  }
}
