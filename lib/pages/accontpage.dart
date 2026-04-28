
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AgentProfilePage extends StatefulWidget {
  const AgentProfilePage({super.key});

  @override
  State<AgentProfilePage> createState() => _AgentProfilePageState();
}

class _AgentProfilePageState extends State<AgentProfilePage> {
  Map<String, dynamic>? agentData;
  bool isLoading = true;

  Future<void> fetchAgentData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final doc = await FirebaseFirestore.instance.collection('agents').doc(uid).get();
    if (doc.exists) {
      setState(() {
        agentData = doc.data();
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchAgentData();
  }

  Widget buildInfoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(value ?? '-', style: const TextStyle(fontFamily: 'Amiri', fontSize: 16)),
          Text('$label:', style: const TextStyle(fontFamily: 'Amiri', fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الملف الشخصي', style: TextStyle(fontFamily: 'Amiri')),
        backgroundColor: Colors.blue[800],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : agentData == null
              ? const Center(child: Text('لم يتم العثور على بيانات'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5)],
                        ),
                        child: Column(
                          children: [
                            if ((agentData!['image'] ?? '').isNotEmpty)
                              CircleAvatar(
                                radius: 60,
                                backgroundImage: MemoryImage(base64Decode(agentData!['image'])),
                              )
                            else
                              const CircleAvatar(radius: 60, child: Icon(Icons.person, size: 40)),
                            const SizedBox(height: 20),
                            buildInfoRow('الاسم الكامل', agentData!['full_name']),
                            buildInfoRow('البريد الإلكتروني', agentData!['email']),
                            buildInfoRow('الاسم العام', agentData!['public_name']),
                            buildInfoRow('الوصف', agentData!['description']),
                            buildInfoRow('الجنس', agentData!['gender']),
                            const SizedBox(height: 10),
                            const Align(
                              alignment: Alignment.centerRight,
                              child: Text(':المتاجر المختارة', style: TextStyle(fontFamily: 'Amiri', fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(height: 5),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: List<Widget>.from(
                                (agentData!['stores'] as List<dynamic>)
                                    .map((store) => Text('- $store', style: const TextStyle(fontFamily: 'Amiri'))),
                              ),
                            ),
                            if (agentData!['custom_store'] != null)
                              buildInfoRow('اسم المتجر الخاص', agentData!['custom_store']),
                            const Divider(height: 30),
                            const Text('العنوان', style: TextStyle(fontFamily: 'Amiri', fontWeight: FontWeight.bold, fontSize: 18)),
                            buildInfoRow('المحافظة', agentData!['address']?['المحافظة']),
                            buildInfoRow('المديرية', agentData!['address']?['المديرية']),
                            buildInfoRow('الحي', agentData!['address']?['الحي']),
                            const Divider(height: 30),
                            buildInfoRow('شركة الصرافة', agentData!['remittance_company']),
                            buildInfoRow('رقم الحساب', agentData!['remittance_account']),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditAgentProfilePage(agentData: agentData!),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit),
                        label: const Text('تعديل الملف الشخصي', style: TextStyle(fontFamily: 'Amiri',fontSize: 20,fontWeight: FontWeight.bold,color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        ),
                      )
                    ],
                  ),
                ),
    );
  }
}

//edit:
class EditAgentProfilePage extends StatefulWidget {
  final Map<String, dynamic> agentData;

  const EditAgentProfilePage({super.key, required this.agentData});

  @override
  State<EditAgentProfilePage> createState() => _EditAgentProfilePageState();
}

class _EditAgentProfilePageState extends State<EditAgentProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController publicNameController;
  late TextEditingController descriptionController;
  late TextEditingController remittanceCompanyController;
  late TextEditingController remittanceAccountController;

  @override
  void initState() {
    super.initState();
    publicNameController = TextEditingController(text: widget.agentData['public_name']);
    descriptionController = TextEditingController(text: widget.agentData['description']);
    remittanceCompanyController = TextEditingController(text: widget.agentData['remittance_company']);
    remittanceAccountController = TextEditingController(text: widget.agentData['remittance_account']);
  }

  Future<void> saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    await FirebaseFirestore.instance.collection('agents').doc(uid).update({
      'public_name': publicNameController.text,
      'description': descriptionController.text,
      'remittance_company': remittanceCompanyController.text,
      'remittance_account': remittanceAccountController.text,
    });

    Navigator.pop(context); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تعديل الملف الشخصي', style: TextStyle(fontFamily: 'Amiri')),
        backgroundColor: Colors.blue[800],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: publicNameController,
                decoration: const InputDecoration(labelText: 'الاسم العام'),
                validator: (value) => value!.isEmpty ? 'يرجى إدخال الاسم العام' : null,
              ),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'الوصف'),
              ),
              TextFormField(
                controller: remittanceCompanyController,
                decoration: const InputDecoration(labelText: 'شركة الصرافة'),
              ),
              TextFormField(
                controller: remittanceAccountController,
                decoration: const InputDecoration(labelText: 'رقم الحساب'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: saveChanges,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700]),
                child: const Text('حفظ التعديلات', style: TextStyle(fontFamily: 'Amiri',fontSize: 20,fontWeight: FontWeight.bold,color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
