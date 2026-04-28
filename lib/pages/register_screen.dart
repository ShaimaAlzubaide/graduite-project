import 'package:agent_app/pages/login_screen.dart';
import 'package:flutter/material.dart';
import '../pages/completeprofile.dart';

class RegisterPage extends StatefulWidget {
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final lightBlue = const Color(0xFFE6F2FA);

  void goToCompleteProfile() {
    if (nameController.text.isEmpty ||
        emailController.text.isEmpty ||
        phoneController.text.isEmpty ||
        passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("جميع الحقول مطلوبة")),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CompleteProfilePage(
          fullName: nameController.text,
          email: emailController.text,
          password: passwordController.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[700],
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                Image.asset('assets/images/agentreg.webp', height: 250),
                const SizedBox(height: 10),
                const Text(
                  'انشاء حساب مندوب',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: const Color.fromARGB(255, 6, 35, 78), fontFamily: 'Readexpro'),
                ),
                const SizedBox(height: 20),
                buildTextField(Icons.person, 'الاسم الكامل', nameController),
                const SizedBox(height: 5),
                buildTextField(Icons.email, 'البريد الإلكتروني', emailController),
                const SizedBox(height: 5),
                buildTextField(Icons.phone, 'رقم الهاتف', phoneController),
                const SizedBox(height: 5),
                buildTextField(Icons.lock, 'كلمة المرور', passwordController, isPassword: true),
                const SizedBox(height: 5),
                buildTextField(Icons.lock_outline, 'تأكيد كلمة المرور', confirmPasswordController, isPassword: true),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: goToCompleteProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[800],
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('إكمال الملف الشخصي', style: TextStyle(fontSize: 20, color: Colors.white,fontFamily: 'Readexpro'),)
                ),
               
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                       
                        TextButton(onPressed: (){
                    Navigator.push(
                              context,
                            MaterialPageRoute(builder: (context) =>  LoginPage()),
                            );},
                       child: 
                        Text('تسجيل',style: TextStyle(color: Colors.blue[700],fontSize: 20,fontFamily: 'Readexpro')), ),
                         Text('لدي حساب ',style: TextStyle(fontSize: 20,fontFamily: 'Readexpro'),),
                      ],
                    ),
                
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTextField(IconData icon, String hint, TextEditingController controller, {bool isPassword = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        hintText: hint,
        filled: true,
        fillColor: lightBlue,
        hintStyle: const TextStyle(fontFamily: 'Readexpro',fontSize: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
    );
  }
}
