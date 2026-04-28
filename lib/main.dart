import 'package:agent_app/firebase_options.dart';
import 'package:agent_app/pages/firstpages.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.playIntegrity,

  );

  runApp(agent_app());
}

class agent_app extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    

    return MaterialApp(
      title: 'تطبيق المندوب',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
       // fontFamily: 'Amiri',
        
      ),
     
      home: Firstpages()
    );
  }
}
