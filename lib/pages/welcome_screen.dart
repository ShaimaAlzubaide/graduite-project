import 'dart:convert';
import '../pages/agentdashboard.dart';
import 'package:flutter/material.dart';

class WelcomePage extends StatelessWidget {
  final String publicName;
  final String? base64Image;

  const WelcomePage({
    super.key,
    required this.publicName,
    this.base64Image,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = base64Image != null && base64Image!.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.blue[700],
      body: SafeArea(
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: hasImage
                      ? MemoryImage(base64Decode(base64Image!))
                      : null,
                  child: !hasImage
                      ? const Icon(Icons.person, size: 60, color: Colors.grey)
                      : null,
                ),
                const SizedBox(height: 20),
                Text(
                  'مرحباً $publicName',
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    buildColumnButton(Icons.help_outline, 'التعليمات', () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('سيتم إضافة التعليمات لاحقاً')),
                      );
                    }),
                    buildColumnButton(Icons.store, 'إدارة المبيعات', () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>  DashboardScreen(),
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildColumnButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: Colors.blue[600],
            radius: 30,
            child: Icon(icon, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontFamily: 'Amiri'),
          ),
        ],
      ),
    );
  }
}
