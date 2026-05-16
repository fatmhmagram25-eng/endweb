import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:webfire/login_screen.dart';
import 'package:webfire/prodect_screen.dart';
import 'firebase_options.dart';

// واجهة المنتجات

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Admin Panel',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      // هنا نقوم بفحص حالة المستخدم
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData) {
            // إذا كان مسجل دخول يذهب للمنتجات
            return const ProductsScreen();
          }
          // إذا لم يكن مسجل دخول يذهب لصفحة الدخول
          return const LoginScreen();
        },
      ),
    );
  }
}
